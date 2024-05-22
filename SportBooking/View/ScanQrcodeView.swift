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
    private var captureSession: AVCaptureSession!
    private lazy var previewLayer: AVCaptureVideoPreviewLayer = {
        let layer = AVCaptureVideoPreviewLayer(session: captureSession)
        layer.cornerRadius = 10
        layer.masksToBounds = true
        layer.frame = bounds
        layer.videoGravity = .resizeAspectFill
        return layer
    }()
    private lazy var scanLineView: UIView = {
        let view = UIView(frame: CGRect(x: bounds.minX + 8, y: 0, width: bounds.width - 16, height: 2))
        view.backgroundColor = .systemGreen
        return view
    }()
    
    private var resultShowing = false
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setup() {
        backgroundColor = UIColor.systemGray6
        layer.cornerRadius = 10
        layer.masksToBounds = true
        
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
    }
    
    private func createUI() {
        let imageView = UIImageView(image: UIImage(named: "ImgScanFrame"))
        addSubview(imageView)
        imageView.frame = bounds
        
        scanLineView.isHidden = true
        addSubview(scanLineView)
    }
    
    @objc private func applicationDidBecomeActive() {
        if isScanning() {
            startScanLine()
        }
    }
    
    func failed() {
        let alertController = UIAlertController(title: "扫描失败", message: "您的设备不支持摄像头", preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "确定", style: .default))
        alertController.view.tintColor = UIColor(named: "AccentColor")
        findViewController()?.present(alertController, animated: true)
        captureSession = nil
    }
    
    func isScanning() -> Bool {
        return captureSession?.isRunning ?? false
    }
    
    func startScan() {
        startScanLine()
        
        if (captureSession?.isRunning == false) {
            previewLayer.isHidden = false
            DispatchQueue.global().async {
                self.captureSession.startRunning()
            }
        }
    }
    
    func stopScan() {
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
            self.scanLineView.frame = CGRect(x: self.bounds.minX + 8, y: self.bounds.maxY - 2, width: self.bounds.width - 16, height: 2)
        }
    }
    
    @objc func stopScanLine() {
        scanLineView.isHidden = true
        scanLineView.layer.removeAllAnimations()
        scanLineView.frame = CGRect(x: bounds.minX + 8, y: 0, width: bounds.width - 16, height: 2)
    }
    
    private func checkScanResult(_ string: String) {
        resultShowing = true
        HUD.showLoading(progress: -1, subtitle: "查询中...", direction: .horizontal)
        
        if let com = URLComponents(string: string), let items = com.queryItems, !items.isEmpty, let orderId = items.first(where: { $0.name == "order_id" })?.value {
            Endpoint.getOrderDetail(orderId: orderId) { data, error in
                if error == nil {
                    HUD.show(status: .success, subtitle: "查询成功", direction: .horizontal)
                    OrderManager.checkOrderData(data!)
                } else {
                    self.showError(message: error!)
                }
            }
        } else {
            showError(message: "订单二维码不正确")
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
