//
//  TeachView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit
import SnapKit
import JXSegmentedView

class TeachView: UIView {
    private lazy var segmentedControl = makeSegmentedControl()
    private lazy var closeButton = makeButton(title: "关闭", action: #selector(hide))
    private lazy var levelHelpButton = makeButton(title: "网球水平分级", action: #selector(actionHelp))
    private lazy var listContainerView = makeListContainerView()
    
    private let titles = ["动作要领", "示例视频"]
    
    var defaultIndex = 0
    var helpAction: (() -> Void)?
    var action: LevelAction!
    
    init(action: LevelAction, defaultIndex: Int) {
        self.action = action
        self.defaultIndex = defaultIndex
        
        let screenSize = UIScreen.main.bounds.size
        let width: CGFloat = screenSize.width - 32
        let height: CGFloat = screenSize.height - 128
        let frame = CGRect(x: (screenSize.width - width) * 0.5, y: (screenSize.height - height) * 0.5, width: width, height: height)
        
        super.init(frame: frame)
        
        setup()
        createUI()
        
        selectIndex(defaultIndex)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        backgroundColor = .tertiarySystemBackground
        layer.cornerRadius = 8
        layer.masksToBounds = true
    }
    
    private func createUI() {
        segmentedControl.selectedSegmentIndex = defaultIndex
        addSubview(segmentedControl)
        
        addSubview(closeButton)
        addSubview(levelHelpButton)
        addSubview(listContainerView)
        
        segmentedControl.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(16)
        }
        
        closeButton.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalTo(segmentedControl)
            make.height.equalTo(40)
        }
        
        levelHelpButton.snp.makeConstraints { make in
            make.trailing.equalTo(-16)
            make.centerY.equalTo(segmentedControl)
            make.height.equalTo(40)
        }
        
        listContainerView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(segmentedControl.snp.bottom).offset(16)
            make.bottom.equalTo(0)
        }
    }
    
    @discardableResult
    static func show(withAction action: LevelAction, defaultIndex: Int = 0) -> TeachView {
        let view = TeachView(action: action, defaultIndex: defaultIndex)
        
        if let window = UIWindow.hudkeyWindow {
            view.popup(inView: window, position: .center, tapBackgroundClose: false)
        }
        
        return view
    }
    
    @objc func hide() {
        close()
    }
    
    private func makeSegmentedControl() -> UISegmentedControl {
        let segmentedControl = UISegmentedControl(items: titles)
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.label], for: .normal)
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.systemGreen], for: .selected)
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(actionSelectType), for: .valueChanged)
        return segmentedControl
    }
    
    private func makeListContainerView() -> JXSegmentedListContainerView {
        let listContainerView = JXSegmentedListContainerView(dataSource: self)
        listContainerView.contentScrollView().isScrollEnabled = false
        return listContainerView
    }
    
    private func makeButton(title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle(title, for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    // MARK: - Actions
    
    @objc private func actionSelectType() {
        let index = segmentedControl.selectedSegmentIndex
        selectIndex(index)
    }
    
    @objc private func actionHelp() {
        hide()
        helpAction?()
    }
    
    private func selectIndex(_ index: Int) {
        listContainerView.didClickSelectedItem(at: index)
        let contentScrollView = listContainerView.contentScrollView()
        contentScrollView.setContentOffset(CGPoint(x: CGFloat(index) * contentScrollView.bounds.size.width, y: 0), animated: false)
    }
}

// MARK: - JXSegmentedListContainerViewDataSource

extension TeachView: JXSegmentedListContainerViewDataSource {
    func numberOfLists(in listContainerView: JXSegmentedListContainerView) -> Int {
        return titles.count
    }
    
    func listContainerView(_ listContainerView: JXSegmentedListContainerView, initListAt index: Int) -> JXSegmentedListContainerViewListDelegate {
        if index == 0 {
            let view = TeachTextView()
            view.action = action
            return view
        } else {
            return TeachVideoView()
        }
    }
}
