//
//  ControlLevelsViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/22.
//

import UIKit
import JXSegmentedView

class ControlLevelsViewController: UIViewController {
    private lazy var segmentedView = makeSegmentedView()
    private lazy var listContainerView = makeListContainerView()
    
    private lazy var segmentedDataSource = JXSegmentedTitleDataSource()
    private var levels = [Level]()
    
    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        
        getLevels()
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
        view.addSubview(segmentedView)
        view.addSubview(listContainerView)
        
        segmentedView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.height.equalTo(44)
        }
        
        listContainerView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(segmentedView.snp.bottom)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    private func makeSegmentedView() -> JXSegmentedView {
        let segmentedView = JXSegmentedView()
        segmentedDataSource.titles = levels.map { $0.title }
        segmentedDataSource.titleNormalColor = .label
        segmentedDataSource.titleSelectedColor = .systemGreen
        segmentedDataSource.titleNormalFont = .systemFont(ofSize: 14)
        segmentedDataSource.isTitleStrokeWidthEnabled = true
        segmentedDataSource.isTitleColorGradientEnabled = true
        segmentedView.dataSource = segmentedDataSource
        let indicator = JXSegmentedIndicatorLineView()
        indicator.indicatorWidth = JXSegmentedViewAutomaticDimension
        indicator.indicatorColor = .systemGreen
        segmentedView.indicators = [indicator]
        segmentedView.listContainer = listContainerView
        return segmentedView
    }
    
    private func makeListContainerView() -> JXSegmentedListContainerView {
        let listContainerView = JXSegmentedListContainerView(dataSource: self)
        listContainerView.frame = view.bounds
        return listContainerView
    }
    
    private func getLevels() {
        Endpoint.getLevels { levels, error in
            if error == nil {
                HUD.show(status: .success, subtitle: "获取水平列表成功", direction: .horizontal)
                self.levels = levels!
                self.segmentedDataSource.titles = levels!.map { $0.title }
                self.segmentedView.reloadData()
            } else {
                HUD.show(status: .success, subtitle: error!, direction: .horizontal)
            }
        }
    }
}

// MARK: - JXSegmentedListContainerViewListDelegate

extension ControlLevelsViewController: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return view
    }
}

// MARK: - JXSegmentedListContainerViewDataSource

extension ControlLevelsViewController: JXSegmentedListContainerViewDataSource {
    func numberOfLists(in listContainerView: JXSegmentedListContainerView) -> Int {
        return levels.count
    }
    
    func listContainerView(_ listContainerView: JXSegmentedListContainerView, initListAt index: Int) -> JXSegmentedListContainerViewListDelegate {
        let vc = ControlLevelViewController()
        vc.level = levels[index]
        return vc
    }
}
