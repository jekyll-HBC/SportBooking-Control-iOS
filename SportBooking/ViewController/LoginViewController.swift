//
//  LoginViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/22.
//

import UIKit
import SnapKit
import Alamofire

class LoginViewController: UIViewController {
    private lazy var refreshBarButtonItem = makeBarButtonItem(image: "SBIconRefresh", action: #selector(actionRefresh))
    private lazy var siteButton = makeSiteButton()
    private lazy var qrCodeImageView = makeQrCodeImageView()
    private lazy var titleLabel = makeTitleLabel()
    private lazy var tipLabel = makeTipLabel()
    private lazy var scanButton = makeScanButton(image: "SBIconQRCode", action: #selector(actionScan))
    private lazy var scanTipLabel = makeScanTipLabel()
    
    private var sites = [Site]()
    private var selectedSite: Site? {
        didSet {
            if let selectedSite = selectedSite {
                titleLabel.text = selectedSite.name
                qrCodeImageView.cloudSetImage(withURLString: selectedSite.wxacode, mode: .scaleAspectFill)
                OrderManager.shared.selectedSite = selectedSite
                scanButton.isEnabled = true
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        
        if let data = UserDefaults.standard.object(forKey: "SportBooking-Sites") as? Data {
            let decoder = JSONDecoder()
            if let sites = try? decoder.decode([Site].self, from: data) {
                self.sites = sites
                OrderManager.shared.sites = sites
                if let data = UserDefaults.standard.object(forKey: "SportBooking-Site") as? Data {
                    if let site = try? decoder.decode(Site.self, from: data) {
                        selectedSite = site
                    }
                }
            }
        } else {
            getSites(refresh: false)
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setup() {
        title = "扫码开机"
        
        view.backgroundColor = .systemBackground
        
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPressGesture.numberOfTouchesRequired = 3
        view.addGestureRecognizer(longPressGesture)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
//        tapGesture.numberOfTouchesRequired = 3
//        tapGesture.numberOfTapsRequired = 3
        view.addGestureRecognizer(tapGesture)
        
        NotificationCenter.default.addObserver(self, selector: #selector(onCheckOrderResult), name: .CheckOrderResult, object: nil)
    }
    
    private func createUI() {
        navigationItem.rightBarButtonItem = refreshBarButtonItem
        
        siteButton.isHidden = true
        view.addSubview(siteButton)
        
        let contentView = UIView()
        view.addSubview(contentView)
        
        contentView.addSubview(qrCodeImageView)
        contentView.addSubview(tipLabel)
        contentView.addSubview(titleLabel)
        
        scanButton.isEnabled = false
        view.addSubview(scanButton)
        
        view.addSubview(scanTipLabel)
        
        siteButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.trailing.equalTo(-16)
            make.width.equalTo(72)
            make.height.equalTo(36)
        }
        
        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        qrCodeImageView.snp.makeConstraints { make in
            make.top.equalTo(0)
            make.centerX.equalToSuperview()
            make.width.equalTo(180)
            make.height.equalTo(180)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(qrCodeImageView.snp.bottom).offset(8)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.bottom.equalTo(0)
        }
        
        scanButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
        
        scanTipLabel.snp.makeConstraints { make in
            make.top.equalTo(scanButton.snp.bottom).offset(4)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-16)
            make.centerX.equalToSuperview()
        }
    }
    
    private func makeBarButtonItem(image: String, action: Selector) -> UIBarButtonItem {
        let barButtonItem = UIBarButtonItem(image: UIImage(named: image), style: .plain, target: self, action: action)
        barButtonItem.tintColor = .systemGreen
        return barButtonItem
    }
    
    private func makeSiteButton() -> UIButton {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 8
        button.layer.borderColor = UIColor.systemGreen.cgColor
        button.layer.borderWidth = 1
        button.tintColor = .systemGreen
        button.setTitle("选择场地", for: .normal)
        button.addTarget(self, action: #selector(actionSite), for: .touchUpInside)
        return button
    }
    
    private func makeQrCodeImageView() -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }
    
    private func makeTitleLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        return label
    }
    
    private func makeTipLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = "请使用微信扫码开机"
        return label
    }
    
    private func makeScanButton(image: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: image), for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        button.tintColor = .systemGreen
        return button
    }
    
    private func makeScanTipLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = "团建用户请出示订单二维码，点击上方扫一扫开机"
        return label
    }
    
    @objc private func actionScan() {
        if OrderManager.shared.selectedSite == nil {
            HUD.show(status: .error, subtitle: "请先设置本机场地信息")
            return
        }
        let vc = ScanQrcodeViewController()
        vc.modalPresentationStyle = .fullScreen
        vc.modalTransitionStyle = .coverVertical
        present(vc, animated: true)
        
//        let string = "{\"list\":[{\"reservation\":{\"_id\":\"09e7876865b896080935b0e702fc5d99\",\"contact_phone\":\"18565664150\",\"remark\":\"\",\"total_price\":10000,\"place_id\":\"b6cb41766551f5e700101ff7062c950c\",\"time_ranges\":[{\"price\":5000,\"site_id\":\"388530bf6551f7f00067cf030501f08b\",\"start_time\":\"18:00\",\"end_time\":\"18:30\"},{\"site_id\":\"388530bf6551f7f00067cf030501f08b\",\"start_time\":\"22:00\",\"end_time\":\"23:00\",\"price\":5000}],\"user_id\":\"a72823ff6576d0b002f5437741cc7e3b\",\"_openid\":\"oPYa068Dyz1gxZLPPD9kkkQyxVFA\",\"contact_nickname\":\"Aimee\",\"create_time\":1706595848280,\"date\":\"2024-02-03\"},\"state\":1}]}"
//        let data = string.data(using: .utf8)
//        OrderManager.checkOrderData(data!)
    }
    
    @objc private func actionRefresh() {
        getSites(refresh: true)
    }
    
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            siteButton.isHidden = false
        }
    }
    
    @objc func handleTap(_ gesture: UITapGestureRecognizer) {
        dismiss(animated: true)
        
        var siteTime = SiteTime()
        siteTime.end = Date().timeIntervalSince1970 + 6 * 60
        OrderManager.shared.checkSiteTime(siteTime)
    }
    
    @objc private func actionSite() {
        let alertController = UIAlertController(title: "选择场地", message: nil, preferredStyle: .actionSheet)
        
        for site in sites {
            alertController.addAction(UIAlertAction(title: site.name, style: .default) { [weak self] _ in
                self?.siteButton.isHidden = true
                self?.selectedSite = site
                let encoder = JSONEncoder()
                if let encoded = try? encoder.encode(site) {
                    UserDefaults.standard.set(encoded, forKey: "SportBooking-Site")
                }
            })
        }
        
        alertController.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        // 在iPad上设置弹窗的位置
        if let popoverController = alertController.popoverPresentationController {
            popoverController.sourceView = siteButton
            popoverController.sourceRect = siteButton.bounds
        }
        
        alertController.view.tintColor = UIColor(named: "AccentColor")
        present(alertController, animated: true, completion: nil)
    }
    
    @objc private func onCheckOrderResult(_ notification: Notification) {
        presentedViewController?.dismiss(animated: false)
        
        let vc = ScanResultViewController()
        vc.modalPresentationStyle = .fullScreen
        vc.modalTransitionStyle = .coverVertical
        vc.result = notification.object as? OrderResult
        vc.closeAction = { [weak vc] in
            vc?.dismiss(animated: true)
        }
        vc.startAction = { [weak self, weak vc] in
            vc?.dismiss(animated: false)
            self?.dismiss(animated: true)
        }
        present(vc, animated: true)
    }
    
    private func getSites(refresh: Bool) {
        if refresh {
            refreshBarButtonItem.isEnabled = false
        }
        Endpoint.getSites(refresh: refresh) { sites, site, error in
            self.refreshBarButtonItem.isEnabled = true
            
            if error == nil {
                HUD.show(status: .success, subtitle: "获取场地信息成功", direction: .horizontal)
                self.siteButton.isHidden = !refresh
                
                self.sites = sites!
                self.selectedSite = site!
                OrderManager.shared.sites = sites!
            } else {
                HUD.show(status: .success, subtitle: error!, direction: .horizontal)
            }
        }
    }
}
