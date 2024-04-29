//
//  TeachTextView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit
import JXSegmentedView

class TeachTextView: UIView {
    private lazy var webView = makeWebView()
    
    var action: LevelAction! {
        didSet {
            webView.load(action.help_html)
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
    
    private func makeWebView() -> WebView {
        let webView = WebView()
        return webView
    }
}

// MARK: - JXSegmentedListContainerViewListDelegate

extension TeachTextView: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return self
    }
}
