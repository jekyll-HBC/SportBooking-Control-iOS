//
//  ScanQrcodeViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/26.
//

import UIKit
import AVFoundation
import Alamofire

class ScanQrcodeViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var scanLineView: UIView!
    
    private var showing = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        captureSession = AVCaptureSession()
        
        if let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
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
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.backgroundColor = UIColor.systemBackground.cgColor
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        let overlayView = UIView(frame: view.bounds)
        overlayView.backgroundColor = UIColor(white: 0, alpha: 0.5)
        view.addSubview(overlayView)
        overlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        let size = UIScreen.main.bounds.size
        let frame = CGRect(x: (size.width - 280) / 2, y: (size.height - 280) / 2, width: 280, height: 280)
        let maskLayer = CAShapeLayer()
        let path = UIBezierPath(roundedRect: frame, cornerRadius: 10)
        path.append(UIBezierPath(rect: overlayView.bounds))
        maskLayer.path = path.cgPath
        maskLayer.fillRule = CAShapeLayerFillRule.evenOdd
        overlayView.layer.mask = maskLayer
        let imageView = UIImageView(image: UIImage(named: "ImgScanFrame"))
        view.addSubview(imageView)
        imageView.frame = frame
        
        scanLineView = UIView(frame: CGRect(x: frame.minX + 8, y: frame.minY, width: frame.width - 16, height: 2))
        scanLineView.backgroundColor = .systemGreen
        view.addSubview(scanLineView)
        
        let closeButton = UIButton(type: .system)
        closeButton.tintColor = .systemGreen
        closeButton.setImage(UIImage(systemName: "xmark.circle"), for: .normal)
        closeButton.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        view.addSubview(closeButton)
        closeButton.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(2)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer.frame = view.layer.bounds
    }
    
    func failed() {
        let alert = UIAlertController(title: "Scanning not supported", message: "Your device does not support scanning a code from an item. Please use a device with a camera.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
        captureSession = nil
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        startScan()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        let size = UIScreen.main.bounds.size
        let frame = CGRect(x: (size.width - 280) / 2, y: (size.height - 280) / 2, width: 280, height: 280)
        UIView.animate(withDuration: 3, delay: 0, options: [.curveLinear, .autoreverse, .repeat]) {
            self.scanLineView.frame = CGRect(x: frame.minX + 8, y: frame.maxY - 2, width: frame.width - 16, height: 2)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        stopScan()
    }
    
    private func startScan() {
        if (captureSession?.isRunning == false) {
            DispatchQueue.global().async {
                self.captureSession.startRunning()
            }
        }
        
        resumeScanLine()
    }
    
    private func stopScan() {
        if (captureSession?.isRunning == true) {
            DispatchQueue.global().async {
                self.captureSession.stopRunning()
            }
        }
        
        pauseScanLine()
    }
    
    private func pauseScanLine() {
        let pausedTime: CFTimeInterval = scanLineView.layer.convertTime(CACurrentMediaTime(), from: nil)
        scanLineView.layer.speed = 0.0
        scanLineView.layer.timeOffset = pausedTime
    }
    
    private func resumeScanLine() {
        let pausedTime: CFTimeInterval = scanLineView.layer.timeOffset
        scanLineView.layer.speed = 1.0
        scanLineView.layer.timeOffset = 0.0
        scanLineView.layer.beginTime = 0.0
        let timeSincePause: CFTimeInterval = scanLineView.layer.convertTime(CACurrentMediaTime(), from: nil) - pausedTime
        scanLineView.layer.beginTime = timeSincePause
    }
    
    @objc private func actionClose() {
        dismiss(animated: true)
    }
    
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            if !showing {
                stopScan()
                checkScanResult(stringValue)
            }
        }
    }
    
    private func checkScanResult(_ string: String) {
        showing = true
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
        showing = false
        dismiss(animated: true)
        HUD.show(status: .error, subtitle: message, direction: .horizontal)
    }
}
