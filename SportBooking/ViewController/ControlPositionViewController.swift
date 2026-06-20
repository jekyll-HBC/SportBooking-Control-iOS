//
//  ControlPositionViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/22.
//

import UIKit
import SnapKit
import JXSegmentedView

extension Notification.Name {
    static let SiteChanged = Notification.Name("SportBooking-SiteChangedNotification")
}

class ControlPositionViewController: UIViewController {
    private lazy var scrollView = makeScrollView()
    private lazy var courseTipView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemOrange
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        
        view.addSubview(courseTipLabel)
        view.addSubview(courseTipButton)
        
        courseTipLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        courseTipButton.snp.makeConstraints { make in
            make.trailing.equalTo(-12)
            make.height.equalTo(40)
        }
        
        return view
    }()
    private lazy var courseTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .medium)
        return label
    }()
    private lazy var courseTipButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle("立即加购", for: .normal)
        button.addTarget(self, action: #selector(actionViewCourseOffer), for: .touchUpInside)
        return button
    }()
    private lazy var courtView: CourtView = {
        let view = CourtView()
        view.positionsUpdatedBlock = { [weak self] positions in
            self?.positions = positions
        }
        view.clearPositionBlock = { [weak self] position in
            self?.removePosition(position)
        }
        return view
    }()
    private lazy var selectedBallsView: SelectedBallsView = {
        let view = SelectedBallsView()
        view.clearPositionAction = { [weak self] index in
            self?.removePosition(atIndex: index)
        }
        view.clearAction = { [weak self] in
            self?.removeLastPosition()
        }
        view.clearAllAction = { [weak self] in
            self?.removeAllPositions()
        }
        return view
    }()
    private lazy var positionsView: PositionsView = {
        let view = PositionsView()
        view.selectedItemAction = { [weak self] item in
            self?.positions = item.positions
            let topRound = item.top_round
            let bottomRound = item.bottom_round
            let shortAngle = item.short_angle
            let frequency = item.frequency
            self?.controlView.update(topRound: topRound, bottomRound: bottomRound, frequency: frequency, shortAngle: shortAngle)
        }
        return view
    }()
    private lazy var controlView = ControlView()
    
    private var positions = [Int]() {
        didSet {
            courtView.positions = positions
            selectedBallsView.positions = positions
            
            Control.positions = positions
            BluetoothManager.shared.send(message: Control.ballOrder())
        }
    }
    
    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
    }
    
    deinit {
        print("\(classForCoder) deinit")
        
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "按落点"
        
        view.backgroundColor = .systemBackground
        
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteChanged), name: .SiteChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onCourseOfferUpdated), name: .CourseOfferUpdated, object: nil)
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
        
        containerView.addSubview(courseTipView)
        containerView.addSubview(courtView)
        containerView.addSubview(selectedBallsView)
        containerView.addSubview(positionsView)
        containerView.addSubview(controlView)
        
        courseTipView.snp.makeConstraints { make in
            make.top.equalTo(0)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.height.equalTo(0)
        }
        
        let width = UIScreen.main.bounds.width - 16
        let height = round(width * 0.4)
        courtView.snp.makeConstraints { make in
            make.top.equalTo(courseTipView.snp.bottom).offset(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.height.equalTo(height)
        }
        
        selectedBallsView.snp.makeConstraints { make in
            make.top.equalTo(courtView.snp.bottom).offset(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
        }
        
        positionsView.snp.makeConstraints { make in
            make.top.equalTo(selectedBallsView.snp.bottom).offset(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
        }
        
        controlView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(positionsView.snp.bottom).offset(8)
            make.bottom.equalTo(-16)
        }
        
        return scrollView
    }
    
    // MARK: - Actions
    
    @objc private func actionViewCourseOffer() {
        CourseManager.shared.showCourseOfferView()
    }
        
    // MARK: - Notifications
    
    @objc private func onSiteChanged(_ notification: Notification) {
        if let site = notification.userInfo?["site"] as? Site {
            positionsView.positionSections = site.position_sections ?? []
        }
    }
    
    @objc private func onCourseOfferUpdated(_ notification: Notification) {
        if CourseManager.shared.courseOffer != nil {
            courseTipView.snp.updateConstraints { make in
                make.top.equalTo(8)
                make.height.equalTo(40)
            }
            courseTipLabel.text = CourseManager.shared.courseOffer?.course_title
            courseTipButton.setTitle(CourseManager.shared.courseOffer!.state == 1 ? "已购买" : "立即加购", for: .normal)
            
            courtView.snp.updateConstraints { make in
                make.top.equalTo(courseTipView.snp.bottom).offset(8)
            }
        } else {
            courseTipView.snp.updateConstraints { make in
                make.top.equalTo(0)
                make.height.equalTo(0)
            }
            courseTipLabel.text = nil
            
            courtView.snp.updateConstraints { make in
                make.top.equalTo(courseTipView.snp.bottom).offset(0)
            }
        }
    }
    
    // MARK: - Private methods
    
    private func removePosition(_ position: Int) {
        if positions.isEmpty {
            return
        }
        positions.removeAll { $0 == position }
    }
    
    private func removePosition(atIndex index: Int) {
        if positions.isEmpty {
            return
        }
        positions.remove(at: index)
    }
    
    private func removeLastPosition() {
        if positions.isEmpty {
            return
        }
        positions.removeLast()
    }
    
    private func removeAllPositions() {
        if positions.isEmpty {
            return
        }
        positions.removeAll()
    }
}

// MARK: - JXSegmentedListContainerViewListDelegate

extension ControlPositionViewController: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return view
    }
}
