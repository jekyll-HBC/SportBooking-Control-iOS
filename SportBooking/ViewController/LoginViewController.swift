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
    private lazy var refreshBarButtonItem: UIBarButtonItem = {
        let barButtonItem = UIBarButtonItem(image: UIImage(named: "SBIconRefresh"), style: .plain, target: self, action: #selector(actionRefresh))
        barButtonItem.tintColor = .systemGreen
        return barButtonItem
    }()
    private lazy var serviceButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.setImage(UIImage(named: "SBImgService"), for: .normal)
        button.addTarget(self, action: #selector(actionService), for: .touchUpInside)
        return button
    }()
    private lazy var siteButton: UIButton = {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 8
        button.layer.borderColor = UIColor.systemGreen.cgColor
        button.layer.borderWidth = 1
        button.tintColor = .systemGreen
        button.setTitle("选择场地", for: .normal)
        button.addTarget(self, action: #selector(actionSite), for: .touchUpInside)
        return button
    }()
    private lazy var scanView: UIView = {
        let view = UIView()
        view.addSubview(scanQrcodeView)
        view.addSubview(preparedTipLabel)
        view.addSubview(preparedTipImageView)
        view.addSubview(tipLabel)
        
        let isLargeScreen = UIDevice.isLargeScreen()
        let scanSize = isLargeScreen ? 320 : 280
        
        scanQrcodeView.isUserInteractionEnabled = false
        scanQrcodeView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(0)
            make.trailing.lessThanOrEqualTo(0)
            make.top.equalTo(0)
            make.width.equalTo(scanSize)
            make.height.equalTo(scanSize)
        }
        
        preparedTipLabel.snp.makeConstraints { make in
            make.centerX.equalTo(scanQrcodeView)
            make.centerY.equalTo(scanQrcodeView).offset(-32)
        }
        
        preparedTipImageView.snp.makeConstraints { make in
            make.centerX.equalTo(scanQrcodeView)
            make.centerY.equalTo(scanQrcodeView).offset(32)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(0)
            make.trailing.lessThanOrEqualTo(0)
            make.top.equalTo(scanQrcodeView.snp.bottom).offset(16)
            make.bottom.equalTo(0)
        }
        
        return view
    }()
    private lazy var scanQrcodeView: ScanQrcodeView = {
        let isLargeScreen = UIScreen.main.bounds.width > 500
        let scanSize = isLargeScreen ? 320 : 280
        
        let view = ScanQrcodeView(frame: CGRect(x: 0, y: 0, width: scanSize, height: scanSize))
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(actionScan)))
        return view
    }()
    private lazy var preparedTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .font(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = "我已打开订单二维码\n\n点击此处扫码开机"
        return label
    }()
    private lazy var preparedTipImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .secondaryLabel
        imageView.image = UIImage(named: "SBIconTapGestureLarge")?.withRenderingMode(.alwaysTemplate)
        return imageView
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .font(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = "出示小程序订单二维码，点击上方扫一扫开机"
        return label
    }()
    private lazy var tipScrollView: UIScrollView = {
        let scrollView = UIScrollView.defaultScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.addSubview(tipView)
        
        tipView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }
        
        return scrollView
    }()
    private lazy var tipView: UIView = {
        let view = UIView()
        view.addSubview(wxaCodeTipImageView)
        view.addSubview(wxaCodeTipLabel)
        view.addSubview(step2ArrowImageView)
        view.addSubview(orderTipImageView)
        view.addSubview(orderTipLabel)
        view.addSubview(step3ArrowImageView)
        view.addSubview(scanTipImageView)
        view.addSubview(scanTipLabel)
        
        let isLargeScreen = UIDevice.isLargeScreen()
        let imageSize = isLargeScreen ? 180 : 120
        let arrowSize = isLargeScreen ? 44 : 24
        let spacing = isLargeScreen ? 24 : 12
        
        wxaCodeTipImageView.snp.makeConstraints { make in
            make.leading.equalTo(32)
            make.top.equalTo(0)
            make.width.equalTo(imageSize)
            make.height.equalTo(imageSize)
        }
        
        wxaCodeTipLabel.snp.makeConstraints { make in
            make.centerX.equalTo(wxaCodeTipImageView)
            make.top.equalTo(wxaCodeTipImageView.snp.bottom).offset(8)
        }
        
        step2ArrowImageView.snp.makeConstraints { make in
            make.leading.equalTo(wxaCodeTipImageView.snp.trailing).offset(spacing)
            make.centerY.equalTo(wxaCodeTipImageView)
            make.width.equalTo(arrowSize)
            make.height.equalTo(arrowSize)
        }
        
        orderTipImageView.snp.makeConstraints { make in
            make.leading.equalTo(step2ArrowImageView.snp.trailing).offset(spacing)
            make.top.equalTo(0)
            make.width.equalTo(imageSize)
            make.height.equalTo(imageSize)
        }
        
        orderTipLabel.snp.makeConstraints { make in
            make.centerX.equalTo(orderTipImageView)
            make.top.equalTo(orderTipImageView.snp.bottom).offset(8)
        }
        
        step3ArrowImageView.snp.makeConstraints { make in
            make.leading.equalTo(orderTipImageView.snp.trailing).offset(spacing)
            make.centerY.equalTo(orderTipImageView)
            make.width.equalTo(arrowSize)
            make.height.equalTo(arrowSize)
        }
        
        scanTipImageView.snp.makeConstraints { make in
            make.leading.equalTo(step3ArrowImageView.snp.trailing).offset(spacing)
            make.trailing.equalTo(-32)
            make.top.equalTo(0)
            make.width.equalTo(imageSize)
            make.height.equalTo(imageSize)
        }
        
        scanTipLabel.snp.makeConstraints { make in
            make.centerX.equalTo(scanTipImageView)
            make.top.equalTo(scanTipImageView.snp.bottom).offset(8)
        }
        
        return view
    }()
    private lazy var wxaCodeTipImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    private lazy var wxaCodeTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .font(ofSize: 14)
        label.text = "扫码登录“TT网球”小程序"
        return label
    }()
    private lazy var step2ArrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(named: "SBIconNextStep")
        return imageView
    }()
    private lazy var orderTipImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(named: "SBImgOrderTip")
        return imageView
    }()
    private lazy var orderTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .font(ofSize: 14)
        label.text = "打开订单详情页"
        return label
    }()
    private lazy var step3ArrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(named: "SBIconNextStep")
        return imageView
    }()
    private lazy var scanTipImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(named: "SBImgScanTip")
        return imageView
    }()
    private lazy var scanTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .font(ofSize: 14)
        label.text = "二维码放入上方取景框扫描"
        return label
    }()
    private lazy var wxaCodeButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setTitle("管理员或导师扫码入口", for: .normal)
        button.addTarget(self, action: #selector(actionWxaCode), for: .touchUpInside)
        return button
    }()
    
    private var place = Place() {
        didSet {
            if let booking = place.pages?.first(where: { $0.key == "tab-my-booking" }) {
                wxaCodeTipImageView.cloudSetImage(withURLString: booking.value, mode: .scaleAspectFill)
            }
        }
    }
    private var selectedSite: Site? {
        didSet {
            if let selectedSite = selectedSite {
                selectedSiteOrder = selectedSite.order
                title = selectedSite.name
                OrderManager.shared.selectedSite = selectedSite
                scanQrcodeView.isUserInteractionEnabled = true
            }
        }
    }
    private var selectedSiteOrder = 1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        
        if let data = UserDefaults.standard.object(forKey: "SportBooking-Place") as? Data {
            let decoder = JSONDecoder()
            if let place = try? decoder.decode(Place.self, from: data) {
                self.place = place
                OrderManager.shared.place = place
                if let data = UserDefaults.standard.object(forKey: "SportBooking-Site") as? Data {
                    if let site = try? decoder.decode(Site.self, from: data) {
                        selectedSite = site
                    }
                }
            }
        } else {
            getPlaceAndSites(refresh: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        scanQrcodeView.stopScan()
        preparedTipLabel.isHidden = false
        preparedTipImageView.isHidden = false
    }
    
    deinit {
        print("\(classForCoder) deinit")
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setup() {
        title = "扫码开机"
        
        view.backgroundColor = .systemBackground
        
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPressGesture.numberOfTouchesRequired = 3
        view.addGestureRecognizer(longPressGesture)
        
//        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(actionTap)))
    }
    
    private func createUI() {
        navigationItem.leftBarButtonItem = refreshBarButtonItem
        
        siteButton.isHidden = true
        view.addSubview(siteButton)
        
        view.addSubview(serviceButton)
        view.addSubview(scanView)
        view.addSubview(tipScrollView)
        view.addSubview(wxaCodeButton)
        
        serviceButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.trailing.equalTo(-16)
            make.width.equalTo(96)
            make.height.equalTo(52)
        }
        
        siteButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.leading.equalTo(16)
            make.width.equalTo(72)
            make.height.equalTo(36)
        }
        
        scanView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-88)
        }
        
        tipScrollView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(scanView.snp.bottom).offset(48)
            make.width.equalTo(UIDevice.isLargeScreen() ? 788 : UIScreen.main.bounds.width)
            make.height.equalTo(UIDevice.isLargeScreen() ? 206 : 144)
        }
        
        wxaCodeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(-24)
            make.height.equalTo(40)
        }
    }
    
    @objc private func actionScan() {
        if OrderManager.shared.selectedSite == nil {
            HUD.show(status: .error, subtitle: "请先设置本机场地信息")
            return
        }
        
        if scanQrcodeView.isScanning() {
            scanQrcodeView.stopScan()
            preparedTipLabel.isHidden = false
            preparedTipImageView.isHidden = false
        } else {
            scanQrcodeView.startScan()
            preparedTipLabel.isHidden = true
            preparedTipImageView.isHidden = true
        }
    }
    
    @objc private func actionRefresh() {
        getPlaceAndSites(refresh: true)
    }
    
    @objc private func actionService() {
        let view = ServiceQRCodeView(frame: CGRect(x: 0, y: 0, width: UIDevice.isLargeScreen() ? 400 : 380, height: UIDevice.isLargeScreen() ? 625 : 615))
        if let naviView = navigationController?.view {
            view.popup(inView: naviView, position: .center, tapBackgroundClose: true)
        }
    }
    
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            siteButton.isHidden = false
        }
    }
    
    @objc private func actionTap() {
        OrderManager.addOrder(3)
    }
    
    @objc private func actionSite() {
        let alertController = UIAlertController(title: "选择场地", message: nil, preferredStyle: .actionSheet)
        
        for site in place.sites {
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
    
    @objc private func actionWxaCode() {
        let view = CheckOrderWxaCodeView(frame: CGRect(x: 0, y: 0, width: 360, height: 432))
        view.site = selectedSite
        if let naviView = navigationController?.view {
            view.popup(inView: naviView, position: .center, tapBackgroundClose: true)
        }
    }
    
    private func getPlaceAndSites(refresh: Bool) {
        if refresh {
            refreshBarButtonItem.isEnabled = false
        }
        Endpoint.getPlaceAndSites(refresh: refresh, index: selectedSiteOrder - 1) { place, site, error in
            self.refreshBarButtonItem.isEnabled = true
            
            if error == nil {
                HUD.show(status: .success, subtitle: "获取场地信息成功", direction: .horizontal)
                self.siteButton.isHidden = !refresh
                
                self.place = place!
                self.selectedSite = site!
                OrderManager.shared.place = place!
            } else {
                HUD.show(status: .error, subtitle: error!, direction: .horizontal)
            }
        }
    }
}
