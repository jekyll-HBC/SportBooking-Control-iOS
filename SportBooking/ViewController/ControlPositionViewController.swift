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
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "按落点"
        
        view.backgroundColor = .systemBackground
        
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteChanged), name: .SiteChanged, object: nil)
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
        containerView.addSubview(selectedBallsView)
        containerView.addSubview(positionsView)
        containerView.addSubview(controlView)
        
        let width = UIScreen.main.bounds.width - 16
        let height = round(width * 0.4)
        courtView.snp.makeConstraints { make in
            make.top.equalTo(8)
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
        
    // MARK: - Notifications
    
    @objc private func onSiteChanged(_ notification: Notification) {
        if let site = notification.userInfo?["site"] as? Site {
            positionsView.positionSections = site.position_sections ?? []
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
