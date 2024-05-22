//
//  ControlLevelViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit
import SnapKit
import JXSegmentedView

class ControlLevelViewController: UIViewController {
    private lazy var scrollView = makeScrollView()
    private lazy var courtView: CourtView = {
        let view = CourtView()
        return view
    }()
    private lazy var actionTextButton = makeButton(image: "lightbulb.max.fill", title: "动作要领", action: #selector(actionTeachText))
    private lazy var actionVideoButton = makeButton(image: "play.rectangle.fill", title: "示例视频", action: #selector(actionTeachVideo))
    private lazy var actionsView: ActionsView = {
        let view = ActionsView()
        view.selectedActionBlock = { [weak self] action in
            self?.selectdAction = action
        }
        return view
    }()
    private lazy var controlView = ControlView()
    
    private var selectdAction: LevelAction! {
        didSet {
            courtView.positions = selectdAction.positions.map { Int($0) }
        }
    }
    
    var level: Level!
    
    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        
        updateUI()
    }
    
    deinit {
        print("\(classForCoder) deinit")
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "按水平"
        
        view.backgroundColor = .systemBackground
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    private func makeScrollView() -> UIScrollView {
        let scrollView = UIScrollView.defaultScrollView()
        scrollView.alwaysBounceVertical = true
        
        let containerView = UIView()
        containerView.backgroundColor = .clear
        scrollView.addSubview(containerView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        containerView.addSubview(courtView)
        
        let actionsContainerView = UIView()
        actionsContainerView.backgroundColor = .secondarySystemBackground
        actionsContainerView.layer.cornerRadius = 4
        containerView.addSubview(actionsContainerView)
        
        actionsContainerView.addSubview(actionTextButton)
        actionsContainerView.addSubview(actionVideoButton)
        actionsContainerView.addSubview(actionsView)
        containerView.addSubview(controlView)
        
        let size = floor((UIScreen.main.bounds.width - 16) / 5)
        let height = 2 * size
        courtView.snp.makeConstraints { make in
            make.top.equalTo(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.height.equalTo(height)
        }
        
        actionsContainerView.snp.makeConstraints { make in
            make.top.equalTo(courtView.snp.bottom).offset(16)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
        }
        
        actionTextButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-88)
            make.top.equalTo(4)
            make.height.equalTo(40)
        }
        
        actionVideoButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(88)
            make.top.equalTo(4)
            make.height.equalTo(40)
        }
        
        actionsView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(40)
            make.bottom.equalTo(0)
        }
        
        controlView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(actionsContainerView.snp.bottom).offset(16)
            make.bottom.equalTo(-16)
        }
        
        return scrollView
    }
    
    private func makeButton(image: String, title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setImage(UIImage(systemName: image, withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .regular, scale: .default)), for: .normal)
        button.setTitle(title, for: .normal)
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -2, bottom: 0, right: 2)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 2, bottom: 0, right: -2)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    // MARK: - Actions
    
    @objc private func actionTeachText() {
        showTeachView(index: 0)
    }
    
    @objc private func actionTeachVideo() {
        showTeachView(index: 1)
    }
    
    // MARK: - Notifications
    
    
    // MARK: - Private methods
    
    private func updateUI() {
        actionsView.actions = level.actions
        actionsView.selectAction(atIndex: 0)
        selectdAction = level.actions[0]
    }
    
    private func showTeachView(index: Int) {
        let view = TeachView.show(withAction: selectdAction, defaultIndex: index)
        view.helpAction = { [weak self] in
            self?.showLevelIntro()
        }
    }
    
    private func showLevelIntro() {
        if let url = URL(string: "https://zhuanlan.zhihu.com/p/431140423") {
            let vc = WebViewController()
            vc.title = "网球水平分级"
            vc.url = url
            vc.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(vc, animated: true)
        }
    }
}

// MARK: - JXSegmentedListContainerViewListDelegate

extension ControlLevelViewController: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return view
    }
}
