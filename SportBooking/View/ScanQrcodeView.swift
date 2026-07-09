//
//  ScanQrcodeView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/26.
//

import UIKit
import AVFoundation
import Alamofire

class ScanQrcodeView: UIView {
    private lazy var previewLayer: AVCaptureVideoPreviewLayer = {
        let layer = AVCaptureVideoPreviewLayer(session: captureSession)
        layer.frame = bounds
        layer.videoGravity = .resizeAspectFill
        return layer
    }()
    private lazy var overlayView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0, alpha: 0.5)
        view.isHidden = true
        return view
    }()
    private lazy var scanFrameImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.isUserInteractionEnabled = true
        imageView.layer.backgroundColor = UIColor.systemGray6.cgColor
        imageView.layer.cornerRadius = 10
        imageView.layer.masksToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(named: "SBImgScanFrame")
        imageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(actionScan)))
        
        imageView.addSubview(scanLineView)
        imageView.addSubview(preparedTipLabel)
        imageView.addSubview(preparedTipImageView)
        
        scanLineView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(0)
            make.height.equalTo(2)
        }
        
        preparedTipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-32)
        }
        
        preparedTipImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(32)
        }
        
        return imageView
    }()
    private lazy var scanLineView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGreen
        view.isHidden = true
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
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .white
        button.setImage(UIImage(named: "SBIconClose"), for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        button.isHidden = true
        return button
    }()
    
    private var captureSession: AVCaptureSession!
    private var resultShowing = false
    
    var scanActionBlock: ((Bool) -> Void)?
    
    // MARK: - Life cycle
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        #if !targetEnvironment(simulator)
        previewLayer.frame = bounds
        #endif

        let size = bounds.size
        let frame = CGRect(x: (size.width - 280) / 2, y: (size.height - 280) / 2, width: 280, height: 280)
        let maskLayer = CAShapeLayer()
        let path = UIBezierPath(roundedRect: frame, cornerRadius: 10)
        path.append(UIBezierPath(rect: overlayView.bounds))
        maskLayer.path = path.cgPath
        maskLayer.fillRule = CAShapeLayerFillRule.evenOdd
        overlayView.layer.mask = maskLayer
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup

    private func setup() {
        backgroundColor = .clear

        #if targetEnvironment(simulator)
        // 模拟器无摄像头，跳过 AVCaptureSession 初始化
        return
        #else
        captureSession = AVCaptureSession()

        if let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) {
            do {
                let videoInput = try AVCaptureDeviceInput(device: videoDevice)
                if captureSession.canAddInput(videoInput) {
                    captureSession.addInput(videoInput)
                } else {
                    failed()
                    return
                }
            } catch {
                failed()
                return
            }
        } else {
            failed()
            return
        }

        let metadataOutput = AVCaptureMetadataOutput()

        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)

            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            failed()
            return
        }

        layer.insertSublayer(previewLayer, at: 0)

        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        #endif
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        addSubview(overlayView)
        addSubview(scanFrameImageView)
        addSubview(tipLabel)
        addSubview(closeButton)
        
        overlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        scanFrameImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(280)
            make.height.equalTo(280)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(scanFrameImageView.snp.bottom).offset(16)
        }
        
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide.snp.top).offset(0)
            make.leading.equalTo(8)
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
    }
    
    // MARK: - Actions
    
    @objc private func actionScan() {
        if OrderManager.shared.placeList == nil {
            HUD.show(status: .error, subtitle: "请先设置本机场地信息")
            return
        }
        
        if isScanning() {
            stopScan()
        } else {
            startScan()
        }
    }
    
    @objc private func actionClose() {
        stopScan()
    }
    
    // MARK: - Notifications
    
    @objc private func applicationDidBecomeActive() {
        if isScanning() {
            startScanLine()
        }
    }
    
    func isScanning() -> Bool {
        return captureSession?.isRunning ?? false
    }
    
    func startScan() {
        scanActionBlock?(true)
        
        overlayView.isHidden = false
        scanFrameImageView.layer.backgroundColor = UIColor.clear.cgColor
        preparedTipLabel.isHidden = true
        preparedTipImageView.isHidden = true
        tipLabel.isHidden = true
        closeButton.isHidden = false
        
        startScanLine()
        
        if (captureSession?.isRunning == false) {
            previewLayer.isHidden = false
            DispatchQueue.global().async {
                self.captureSession.startRunning()
            }
        }
    }
    
    func stopScan() {
        scanActionBlock?(false)
        
        overlayView.isHidden = true
        scanFrameImageView.layer.backgroundColor = UIColor.systemGray6.cgColor
        preparedTipLabel.isHidden = false
        preparedTipImageView.isHidden = false
        tipLabel.isHidden = false
        closeButton.isHidden = true
        
        stopScanLine()
        
        if (captureSession?.isRunning == true) {
            previewLayer.isHidden = true
            previewLayer.contents = nil
            DispatchQueue.global().async {
                self.captureSession.stopRunning()
            }
        }
    }
    
    @objc func startScanLine() {
        scanLineView.isHidden = false
        UIView.animate(withDuration: 3, delay: 0, options: [.beginFromCurrentState, .curveLinear, .autoreverse, .repeat]) {
            self.scanLineView.snp.updateConstraints { make in
                make.top.equalTo(278)
            }
            
            self.scanFrameImageView.layoutIfNeeded()
        }
    }
    
    @objc func stopScanLine() {
        scanLineView.isHidden = true
        scanLineView.layer.removeAllAnimations()
        scanLineView.snp.updateConstraints { make in
            make.top.equalTo(0)
        }
    }
    
    // MARK: - Private methods
    
    private func failed() {
        let alertController = UIAlertController(title: "扫描失败", message: "您的设备不支持摄像头", preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "确定", style: .default))
        alertController.view.tintColor = UIColor(named: "AccentColor")
        findViewController()?.present(alertController, animated: true)
        captureSession = nil
    }
    
    private func checkScanResult(_ string: String) {
        resultShowing = true
        HUD.showLoading(progress: -1, subtitle: "查询中...", direction: .horizontal)
        
        Endpoint.aes(mode: "decrypt", data: string) { data, error in
            if error == nil {
                let decoder = JSONDecoder()
                if let result = try? decoder.decode(AESResult.self, from: data!), !result.data.isEmpty {
                    if let com = URLComponents(string: result.data), let items = com.queryItems, !items.isEmpty {
                        if result.data.hasPrefix("sb://order") {
                            if let orderId = items.first(where: { $0.name == "id" })?.value {
                                Endpoint.getOrderDetail(orderId: orderId) { data, error in
                                    if error == nil {
                                        HUD.show(status: .success, subtitle: "查询成功", direction: .horizontal)
                                        OrderManager.checkOrderData(data!)
                                    } else {
                                        self.showError(message: error!)
                                    }
                                }
                            }
                        } else if result.data.hasPrefix("sb://user") {
                            if let userId = items.first(where: { $0.name == "id" })?.value, let time = items.first(where: { $0.name == "open_time" })?.value {
                                Endpoint.getUserRolePlaceInfo(userId: userId, placeId: OrderManager.shared.placeList?.selectedPlace?._id) { data, error in
                                    if error == nil {
                                        HUD.show(status: .success, subtitle: "查询成功", direction: .horizontal)
                                        OrderManager.checkUserOpenOrderData(data!, time: Int(time)!)
                                    } else {
                                        self.showError(message: error!)
                                    }
                                }
                            }
                        }
                    } else {
                        self.showError(message: "订单二维码不正确")
                    }
                } else {
                    self.showError(message: "解析订单信息失败")
                }
            } else {
                self.showError(message: error!)
            }
        }
    }
    
    private func showError(message: String) {
        resultShowing = false
        HUD.show(status: .error, subtitle: message, direction: .horizontal)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.startScan()
        }
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate

extension ScanQrcodeView: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            if !resultShowing {
                stopScan()
                checkScanResult(stringValue)
            }
        }
    }
}
