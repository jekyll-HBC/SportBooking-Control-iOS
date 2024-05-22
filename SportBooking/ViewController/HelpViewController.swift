//
//  HelpViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/3.
//

import UIKit

class HelpViewController: UIViewController {
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.text = "求助功能开发中，预计6月上线"
        return label
    }()
    private lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 14)
        label.text = "（卡球求助、求导师指导、求一对一私教...）"
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
    }
    
    deinit {
        print("\(classForCoder) deinit")
    }
    
    private func setup() {
        title = "求助"
        view.backgroundColor = .systemBackground
    }
    
    private func createUI() {
        view.addSubview(titleLabel)
        view.addSubview(contentLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-24)
        }
        
        contentLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(24)
        }
    }
}
