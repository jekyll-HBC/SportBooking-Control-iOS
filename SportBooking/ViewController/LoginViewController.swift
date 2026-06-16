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
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .font(ofSize: 17, weight: .bold)
        label.text = "扫码开机"
        return label
    }()
    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.setImage(UIImage(named: "SBIconRefresh"), for: .normal)
        button.addTarget(self, action: #selector(actionRefresh), for: .touchUpInside)
        return button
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
        button.isHidden = true
        return button
    }()
    private lazy var scanQrcodeView: ScanQrcodeView = {
        let view = ScanQrcodeView()
        view.scanActionBlock = { [weak self] isScanning in
            self?.titleLabel.textColor = isScanning ? .white : .label
            self?.refreshButton.isHidden = isScanning
            self?.refreshButton.isHidden = true
            self?.siteButton.isHidden = true
            self?.serviceButton.isHidden = isScanning
            self?.tipView.isHidden = isScanning
//            self?.wxaCodeButton.isHidden = isScanning
        }
        return view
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
        button.isHidden = true
        return button
    }()
    private var checkOrderWxaCodeView: CheckOrderWxaCodeView?
    
    private var placeList: PlaceList? {
        didSet {
            if let booking = placeList?.selectedPlace?.pages?.first(where: { $0.key == "tab-my-booking" }) {
                wxaCodeTipImageView.cloudSetImage(withURLString: booking.value, mode: .scaleAspectFill)
            }
            
            if let place = placeList?.selectedPlace,
               let site = place.selectedSite {
                OrderManager.shared.placeList = placeList
                
                titleLabel.text = place.shortname + "-" + site.name
                scanQrcodeView.isUserInteractionEnabled = true
            }
        }
    }
    
    @objc private func onCopyDeviceToken() {
        let token = OrderManager.shared.deviceToken
        UIPasteboard.general.string = token
        HUD.show(status: .success, subtitle: "复制成功", direction: .horizontal)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        
        if let data = UserDefaults.standard.object(forKey: "SportBooking-PlaceList") as? Data {
            let decoder = JSONDecoder()
            if let placeList = try? decoder.decode(PlaceList.self, from: data) {
                self.placeList = placeList
            }
        } else {
            getConfigAndPlaceList(refresh: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        scanQrcodeView.stopScan()
        checkOrderWxaCodeView?.removeFromSuperview()
        checkOrderWxaCodeView = nil
    }
    
    deinit {
        print("\(classForCoder) deinit")
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setup() {
        titleLabel.text = "扫码开机"
        
        view.backgroundColor = .systemBackground
        
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTouchesRequired = 3
        doubleTap.numberOfTapsRequired = 2
        view.addGestureRecognizer(doubleTap)
    }
    
    private func createUI() {
        view.addSubview(scanQrcodeView)
        view.addSubview(titleLabel)
        
        refreshButton.isHidden = true
        view.addSubview(refreshButton)
        
        siteButton.isHidden = true
        view.addSubview(siteButton)
        
        view.addSubview(serviceButton)
        view.addSubview(tipScrollView)
        view.addSubview(wxaCodeButton)
        
        scanQrcodeView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(0)
            make.height.equalTo(44)
        }
        
        refreshButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(0)
            make.leading.equalTo(8)
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
        
        siteButton.snp.makeConstraints { make in
            make.top.equalTo(refreshButton.snp.bottom).offset(16)
            make.leading.equalTo(16)
            make.width.equalTo(72)
            make.height.equalTo(36)
        }
        
        serviceButton.snp.makeConstraints { make in
            make.top.equalTo(refreshButton.snp.bottom).offset(16)
            make.trailing.equalTo(-16)
            make.width.equalTo(96)
            make.height.equalTo(52)
        }
        
        tipScrollView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(UIScreen.main.bounds.height * 0.5 + 176 + 48)
            make.width.equalTo(UIDevice.isLargeScreen() ? 788 : UIScreen.main.bounds.width)
            make.height.equalTo(UIDevice.isLargeScreen() ? 206 : 144)
        }
        
        wxaCodeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(-24)
            make.height.equalTo(40)
        }
        
        let button = UIButton(type: .system)
        button.setTitle("复制推送Token", for: .normal)
        button.addTarget(self, action: #selector(onCopyDeviceToken), for: .touchUpInside)
        view.addSubview(button)
        button.snp.makeConstraints { make in
            make.top.equalTo(refreshButton.snp.bottom).offset(16)
            make.leading.equalTo(16)
            make.width.equalTo(108)
            make.height.equalTo(36)
        }
    }
    
    @objc private func actionRefresh() {
        getConfigAndPlaceList(refresh: true)
    }
    
    @objc private func actionService() {
        let view = ServiceQRCodeView(frame: CGRect(x: 0, y: 0, width: UIDevice.isLargeScreen() ? 400 : 380, height: UIDevice.isLargeScreen() ? 461 : 451))
        view.qrCodeImageUrl = placeList?.selectedPlace?.service_qrcode_image
        view.popup(inView: self.view, position: .center, tapBackgroundClose: true)
        
        OrderManager.shared.rebootCamera()
    }
    
    @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        refreshButton.isHidden = false
        siteButton.isHidden = false
    }
    
    @objc private func actionSite() {
        guard let list = placeList?.list else {
            HUD.show(status: .error, subtitle: "场地信息为空", direction: .horizontal)
            return
        }
        
        let alertController = UIAlertController(title: "选择分店", message: nil, preferredStyle: .actionSheet)
        
        for place in list {
            alertController.addAction(UIAlertAction(title: place.shortname, style: .default) { [weak self] _ in
                self?.showSelectSiteAlert(sites: place.sites)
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
        if checkOrderWxaCodeView != nil {
            checkOrderWxaCodeView?.removeFromSuperview()
            checkOrderWxaCodeView = nil
        }
        checkOrderWxaCodeView = CheckOrderWxaCodeView(frame: CGRect(x: 0, y: 0, width: 360, height: 432))
        checkOrderWxaCodeView?.site = placeList!.selectedPlace!.selectedSite!
        checkOrderWxaCodeView?.popup(inView: self.view, position: .center, tapBackgroundClose: true)
    }
    
    private func showSelectSiteAlert(sites: [Site]) {
        let alertController = UIAlertController(title: "选择场地", message: nil, preferredStyle: .actionSheet)
        
        for site in sites {
            alertController.addAction(UIAlertAction(title: site.name, style: .default) { [weak self] _ in
                guard let self = self else { return }
                refreshButton.isHidden = true
                siteButton.isHidden = true
                
                var array = [Place]()
                for place in placeList!.list {
                    var tempPlace = place
                    var tempSites = [Site]()
                    var selected = false
                    for var item in tempPlace.sites {
                        item.isSelected = item._id == site._id
                        if item.isSelected! {
                            selected = true
                        }
                        tempSites.append(item)
                    }
                    tempPlace.isSelected = selected
                    tempPlace.sites = tempSites
                    array.append(tempPlace)
                }
                let obj = PlaceList(list: array)
                placeList = obj
                let encoder = JSONEncoder()
                if let encoded = try? encoder.encode(obj) {
                    UserDefaults.standard.set(encoded, forKey: "SportBooking-PlaceList")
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
    
    private func getConfigAndPlaceList(refresh: Bool) {
        if refresh {
            refreshButton.isEnabled = false
        }
        Endpoint.getConfigAndPlaceList(refresh: refresh) { placeList, error in
            self.refreshButton.isEnabled = true
            
            if error == nil {
                HUD.show(status: .success, subtitle: "获取场地信息成功", direction: .horizontal)
                self.refreshButton.isHidden = !refresh
                self.siteButton.isHidden = !refresh
                
                self.placeList = placeList!
            } else {
                HUD.show(status: .error, subtitle: error!, direction: .horizontal)
            }
        }
    }
}
