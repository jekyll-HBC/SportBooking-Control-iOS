//
//  ControlViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/21.
//

import UIKit
import SnapKit
import JXSegmentedView

class ControlViewController: UIViewController {
    private lazy var connectBarButtonItem = makeBarButtonItem(image: "SBIconBluetooth", action: #selector(actionConnect))
    private lazy var helpBarButtonItem = makeBarButtonItem(image: "SBIconHelp", action: #selector(actionHelp))
    private lazy var segmentedControl = makeSegmentedControl()
    private lazy var listContainerView = makeListContainerView()
    
//    private let titles = ["按水平", "按落点", "自定义"]
    private let titles = ["按落点"]
    private var tipView: TipView?

    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        tipView?.close()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "发球机"
        
        view.backgroundColor = .systemBackground
        
        NotificationCenter.default.addObserver(self, selector: #selector(onConnectionUpdated), name: .ConnectionUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteTimeUpdated), name: .SiteTimeUpdated, object: nil)
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        navigationItem.leftBarButtonItem = connectBarButtonItem
        navigationItem.rightBarButtonItem = helpBarButtonItem
        
        navigationItem.titleView = segmentedControl
        
        view.addSubview(listContainerView)
        
        listContainerView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    private func makeBarButtonItem(image: String, action: Selector) -> UIBarButtonItem {
        let barButtonItem = UIBarButtonItem(image: UIImage(named: image), style: .plain, target: self, action: action)
        barButtonItem.tintColor = .systemGreen
        return barButtonItem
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
        listContainerView.frame = view.bounds
        listContainerView.contentScrollView().isScrollEnabled = false
        return listContainerView
    }
    
    // MARK: - Actions
    
    @objc private func actionSelectType() {
        let index = segmentedControl.selectedSegmentIndex
        listContainerView.didClickSelectedItem(at: index)
        let contentScrollView = listContainerView.contentScrollView()
        contentScrollView.setContentOffset(CGPoint(x: CGFloat(index) * contentScrollView.bounds.size.width, y: 0), animated: false)
    }
    
    @objc private func actionConnect() {
        if BluetoothManager.shared.isConnected {
            let alertController = UIAlertController(title: "提示", message: "是否断开连接？", preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "取消", style: .cancel))
            alertController.addAction(UIAlertAction(title: "确定", style: .default, handler: { _ in
                BluetoothManager.shared.stop()
            }))
            alertController.view.tintColor = UIColor(named: "AccentColor")
            present(alertController, animated: true)
        } else {
            let view = ScannedDevicesView.show()
            view.connectAction = { [weak self] in
                self?.connectBarButtonItem.isEnabled = false
                self?.updateConnectBarButtonItem("SBIconBluetoothConnected")
                BluetoothManager.shared.startConnect(BluetoothManager.shared.selectedPeripheral)
            }
        }
    }
    
    @objc private func actionHelp() {
        showTipView()
    }
    
    // MARK: - Notifications
    
    @objc private func onConnectionUpdated() {
        connectBarButtonItem.isEnabled = true
        let image = BluetoothManager.shared.isConnected ? "SBIconBluetoothConnected" : "SBIconBluetooth"
        updateConnectBarButtonItem(image)
    }
    
    @objc private func onSiteTimeUpdated() {
        if OrderManager.shared.siteTime != nil {
            showTipView()
        }
    }
    
    // MARK: - Private methods
    
    private func updateConnectBarButtonItem(_ image: String) {
        connectBarButtonItem.image = UIImage(named: image)
    }
    
    private func showTipView() {
        if tipView != nil {
            return
        }
        
        tipView = TipView(tipURLString: "cloud://tt-cloud-3gmp5vxye8a33522.7474-tt-cloud-3gmp5vxye8a33522-1323052652/help/using.html")
        tipView?.hideBlock = { [weak self] in
            self?.tipView = nil
        }
        if let window = UIWindow.hudkeyWindow {
            tipView?.popup(inView: window, position: .center, tapBackgroundClose: false)
        }
    }
}

// MARK: - JXSegmentedListContainerViewDataSource

extension ControlViewController: JXSegmentedListContainerViewDataSource {
    func numberOfLists(in listContainerView: JXSegmentedListContainerView) -> Int {
        return titles.count
    }
    
    func listContainerView(_ listContainerView: JXSegmentedListContainerView, initListAt index: Int) -> JXSegmentedListContainerViewListDelegate {
        return ControlPositionViewController()
//        if index == 0 {
//            return ControlLevelsViewController()
//        } else if index == 1 {
//            return ControlPositionViewController()
//        } else {
//            return ControlCustomViewController()
//        }
    }
}
