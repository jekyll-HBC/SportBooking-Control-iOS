//
//  TeachTextView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit
import JXSegmentedView
import WebKit

class TeachTextView: UIView {
    private lazy var webView = makeWebView()
    
    var action: LevelAction! {
        didSet {
            if action.help_html.hasPrefix("cloud://") {
                Endpoint.getTempFileURL(fileList: [action.help_html]) { files, error in
                    if error == nil {
                        if let url = URL(string: files!.first!.tempFileURL) {
                            self.webView.load(URLRequest(url: url))
                        }
                    } else {
                        HUD.show(status: .error, subtitle: error!, direction: .horizontal)
                    }
                }
            } else {
                if let url = URL(string: action.help_html) {
                    webView.load(URLRequest(url: url))
                }
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func createUI() {
        addSubview(webView)
        
        webView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func makeWebView() -> WKWebView {
        let webViewConfiguration = WKWebViewConfiguration()
        let webView = WKWebView(frame: frame, configuration: webViewConfiguration)
        return webView
    }
}

// MARK: - JXSegmentedListContainerViewListDelegate

extension TeachTextView: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return self
    }
}
