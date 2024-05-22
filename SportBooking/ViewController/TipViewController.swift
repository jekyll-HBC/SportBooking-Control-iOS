//
//  TipViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/19.
//

import UIKit
import WebKit

class TipViewController: UIViewController {
    private lazy var webView = makeWebView()
    
    var url: URL!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        
        updateUI()
    }
    
    deinit {
        print("\(classForCoder) deinit")
    }
    
    private func setup() {
        view.backgroundColor = .systemBackground
    }
    
    private func createUI() {
        view.addSubview(webView)
        
        webView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.bottom.equalTo(0)
        }
    }
    
    private func makeWebView() -> WKWebView {
        let webViewConfiguration = WKWebViewConfiguration()
        let webView = WKWebView(frame: view.bounds, configuration: webViewConfiguration)
        webView.scrollView.layoutMargins = .zero
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
        webView.scrollView.scrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: UIWindow.hudbottomInset, right: 0)
        return webView
    }
    
    private func updateUI() {
        webView.load(URLRequest(url: url))
    }
}
