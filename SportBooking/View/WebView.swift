//
//  WebView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/28.
//

import UIKit
import WebKit

class WebView: UIView {
    private lazy var webView : WKWebView = {
        let webViewConfiguration = WKWebViewConfiguration()
        let webView = WKWebView(frame: frame, configuration: webViewConfiguration)
        webView.navigationDelegate = self
        return webView
    }()
    private lazy var indicatorView: UIActivityIndicatorView = {
        let indicatorView = UIActivityIndicatorView(style: .large)
        indicatorView.tintColor = .secondaryLabel
        indicatorView.hidesWhenStopped = true
        return indicatorView
    }()
    
    var URLString: String = "" {
        didSet {
            load(URLString)
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        
    }
    
    private func createUI() {
        addSubview(webView)
        addSubview(indicatorView)
        
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        indicatorView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    func load(_ URLString: String) {
        indicatorView.startAnimating()
        if URLString.hasPrefix("cloud://") {
            Endpoint.getTempFileURL(fileList: [URLString]) { files, error in
                if error == nil {
                    if let url = URL(string: files!.first!.tempFileURL) {
                        self.webView.load(URLRequest(url: url))
                    } else {
                        self.indicatorView.stopAnimating()
                    }
                } else {
                    self.indicatorView.stopAnimating()
                    HUD.show(status: .error, subtitle: error!, direction: .horizontal)
                }
            }
        } else {
            if let url = URL(string: URLString) {
                webView.load(URLRequest(url: url))
            } else {
                indicatorView.stopAnimating()
            }
        }
    }
}

extension WebView: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        indicatorView.startAnimating()
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        indicatorView.stopAnimating()
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        indicatorView.stopAnimating()
    }
}
