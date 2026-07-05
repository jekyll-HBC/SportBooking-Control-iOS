//
//  AppDelegate.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/21.
//

import UIKit
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif
import UserNotifications
import Alamofire

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var tabBarController: UITabBarController!
    private var tipView: TipView?
    private var orderFinishFlowScheduled = false
    private var showOrderFinishedWorkItem: DispatchWorkItem?
    private var showLoginWorkItem: DispatchWorkItem?
    
    var showingLogin = false
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        setupANPS(application)
        
        UINavigationBar.appearance().titleTextAttributes = [.font: UIFont.font(ofSize: 17, weight: .bold)]
        
        tabBarController = UITabBarController()
        tabBarController.tabBar.isTranslucent = false
        tabBarController.tabBar.tintColor = UIColor.systemGreen
        
        let navi1 = NavigationController(rootViewController: ControlViewController())
        navi1.tabBarItem.title = "发球机"
        navi1.tabBarItem.image = UIImage(named: "SBIconTennisMachine")
        
        let navi2 = NavigationController(rootViewController: VideosViewController())
        navi2.tabBarItem.title = "录像"
        navi2.tabBarItem.image = UIImage(named: "SBIconTabVideo")
        
        let navi3 = NavigationController(rootViewController: HelpViewController())
        navi3.tabBarItem.title = "求助"
        navi3.tabBarItem.image = UIImage(named: "SBIconTabHelp")
        
        let viewControllers = [navi1, navi2, navi3]
        tabBarController.viewControllers = viewControllers
        
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.backgroundColor = .systemBackground
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
        
        BluetoothManager.shared.setup()

#if !targetEnvironment(simulator)
        EZOpenSDK.initLib(withAppKey: "3fdc754586e64e9793f2dc81973bb4c8")
        EZOpenSDK.setAccessToken("at.8o6e2javcoulpt066nxfh7wu85f58dfx-1aor7heuw1-0tcc138-l5lszx8l0")
#endif
        
        TXPlayerManager.shared.setup()
        
        NotificationCenter.default.addObserver(self, selector: #selector(onCheckOrderResult), name: .CheckOrderResult, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onAdminOpenOrder), name: .AdminOpenOrder, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteTimeUpdated), name: .SiteTimeUpdated, object: nil)
        
        return true
    }
    
    func showLogin() {
        if showingLogin {
            return
        }
        
        showingLogin = true
        
        hideTipView()
        
        if let _ = tabBarController.presentedViewController as? LoginViewController {
            showingLogin = false
            return
        }
        
        OrderManager.shared.siteTime = nil
        
        tabBarController.presentedViewController?.dismiss(animated: false)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let vc = LoginViewController()
            vc.modalPresentationStyle = .fullScreen
            vc.modalTransitionStyle = .coverVertical
            self.tabBarController.present(vc, animated: true)
            
            self.showingLogin = false
        }
    }
    
    func hideLogin() {
        showingLogin = false
        
        if let top = tabBarController.presentedViewController as? LoginViewController {
            top.dismiss(animated: true)
        }
    }
    
    private func showScanResult(_ result: OrderResult) {
        var order: SiteTime?
        switch result {
        case .success(let siteTime):
            order = siteTime
        default:
            hideTipView()
        }
        
        if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController as? ScanResultViewController {
            top.result = result
            top.closeAction = { [weak top, weak self] in
                top?.dismiss(animated: false)
                self?.showLogin()
            }
            top.startAction = { [weak top, weak self] in
                top?.dismiss(animated: true)
                if order != nil {
                    self?.startOrder(reservationId: order!.reservation_id!, siteId: order!.site._id)
                }
            }
            return
        }
        
        tabBarController.presentedViewController?.dismiss(animated: false)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let vc = ScanResultViewController()
            vc.result = result
            vc.closeAction = { [weak vc, weak self] in
                vc?.dismiss(animated: true)
                self?.showLogin()
            }
            vc.startAction = { [weak vc, weak self] in
                vc?.dismiss(animated: false)
                if order != nil {
                    self?.startOrder(reservationId: order!.reservation_id!, siteId: order!.site._id)
                }
            }
            vc.modalPresentationStyle = .fullScreen
            vc.modalTransitionStyle = .coverVertical
            self.tabBarController.present(vc, animated: true)
        }
    }
    
    func showSiteTimeFinished() {
        hideTipView()
        
        if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController {
            if let vc = top as? SiteTimeFinishedViewController {
                if vc.mode != .finish {
                    vc.mode = .finish
                }
                return
            }
        }
        
        tabBarController.presentedViewController?.dismiss(animated: false)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let vc = SiteTimeFinishedViewController()
            vc.mode = .finish
            vc.modalPresentationStyle = .fullScreen
            vc.modalTransitionStyle = .coverVertical
            self.tabBarController.present(vc, animated: true)
        }
    }
    
    func hideSiteTimeFinished() {
        if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController {
            if top is SiteTimeFinishedViewController {
                tabBarController.presentedViewController?.dismiss(animated: false)
            }
        }
    }
    
    func showTipView() {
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
    
    private func hideTipView() {
        tipView?.close()
    }
    
    // MARK: - Notifications
    
    @objc private func onCheckOrderResult(_ notification: Notification) {
        guard let result = notification.userInfo?["result"] as? OrderResult else { return }
        showScanResult(result)
    }
    
    @objc private func onAdminOpenOrder(_ notification: Notification) {
        tabBarController.presentedViewController?.dismiss(animated: true)
    }
    
    @objc private func onSiteTimeUpdated() {
        if showingLogin {
            return
        }
        
        if OrderManager.shared.siteTime == nil {
            scheduleOrderFinishFlowIfNeeded()
        } else {
            cancelOrderFinishFlow()
            hideLogin()
            showTipView()
        }
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        SBAppAlive.shared.stop()
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        SBAppAlive.shared.start()
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        print("applicationDidBecomeActive")

        if OrderManager.shared.placeList == nil, let data = UserDefaults.standard.object(forKey: "SportBooking-PlaceList") as? Data {
            let decoder = JSONDecoder()
            if let placeList = try? decoder.decode(PlaceList.self, from: data) {
                OrderManager.shared.placeList = placeList
            }
        }

        BluetoothManager.shared.autoConnect()

#if targetEnvironment(simulator)
        // 模拟器调试：注入一个 2 小时有效的假订单，跳过登录流程
        if OrderManager.shared.siteTime == nil {
            var fakeSite = Site()
            fakeSite._id = "debug-site-id"
            fakeSite.name = "调试场地"
            fakeSite.position_sections = [
                {
                    var s = PositionSection(); s.title = "基础套餐"
                    s.items = [
                        { var i = PositionItem(); i.name = "全场均匀"; i.positions = [1,2,3,4,5,6,7,8,9,10]; i.top_round = 35; i.bottom_round = 30; i.frequency = 5; i.short_angle = 45; return i }(),
                        { var i = PositionItem(); i.name = "左侧斜线"; i.positions = [1,2,6,7]; i.top_round = 38; i.bottom_round = 30; i.frequency = 4; i.short_angle = 42; return i }(),
                        { var i = PositionItem(); i.name = "右侧斜线"; i.positions = [4,5,9,10]; i.top_round = 38; i.bottom_round = 30; i.frequency = 4; i.short_angle = 42; return i }(),
                    ]
                    return s
                }(),
                {
                    var s = PositionSection(); s.title = "进阶套餐"
                    s.items = [
                        { var i = PositionItem(); i.name = "底线深球"; i.positions = [6,7,8,9,10]; i.top_round = 45; i.bottom_round = 40; i.frequency = 6; i.short_angle = 50; return i }(),
                        { var i = PositionItem(); i.name = "网前短球"; i.positions = [1,2,3,4,5]; i.top_round = 30; i.bottom_round = 28; i.frequency = 3; i.short_angle = 30; return i }(),
                    ]
                    return s
                }(),
            ]
            var fakeSiteTime = SiteTime()
            fakeSiteTime.site = fakeSite
            fakeSiteTime.start = Date().timeIntervalSince1970
            fakeSiteTime.end = Date().timeIntervalSince1970 + 7200
            OrderManager.shared.siteTime = fakeSiteTime
        }
#else
        if let data = UserDefaults.standard.object(forKey: "SportBooking-SiteTime") as? Data {
            let decoder = JSONDecoder()
            if let siteTime = try? decoder.decode(SiteTime.self, from: data) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    OrderManager.shared.checkSiteTime(siteTime)
                }
            } else {
                showLogin()
            }
        } else {
            showLogin()
        }
#endif
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        print("applicationWillResignActive")
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        print("applicationWillTerminate")
        
        BluetoothManager.shared.send(message: Control.stop())
    }
    
    private func setupANPS(_ application: UIApplication) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.badge, .sound, .alert, .provisional]) { _, _ in
            
        }
        
        application.registerForRemoteNotifications()
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.reduce("") { $0 + String(format: "%02x", $1) }
        print("deviceToken: \(token)")
        OrderManager.shared.deviceToken = token
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        print("didFailToRegisterForRemoteNotification: \(error)")
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        print("didReceiveRemoteNotification: \(userInfo)")
        if let type = userInfo["type"] as? String,
           type == "course_offer",
           let offerDict = userInfo["offer"] as? [AnyHashable : Any],
           let data = try? JSONSerialization.data(withJSONObject: offerDict) {
            do {
                let courseOffer = try JSONDecoder().decode(CourseOffer.self, from: data)
                CourseManager.shared.receiveCourseOffer(courseOffer)
                completionHandler(.newData)
            } catch {
                print("decode CourseOffer error: \(error)")
                HUD.show(status: .error, subtitle: "课程信息错误")
                completionHandler(.failed)
            }
            return
        }
        
        if OrderManager.shared.placeList == nil {
            HUD.show(status: .error, title: "收到订单信息", subtitle: "请先设置本机场地信息")
            completionHandler(.noData)
            return
        }
        
        let decoder = JSONDecoder()
        if let data = try? JSONSerialization.data(withJSONObject: userInfo, options: .prettyPrinted),
           let playUser = try? decoder.decode(PlayUser.self, from: data) {
            if playUser.time != nil { // 开机
                OrderManager.shared.checkUserOpenOrder(playUser)
            } else {
                OrderManager.shared.checkUserOrders(playUser.userId)
            }
            completionHandler(.newData)
        } else {
            HUD.show(status: .error, subtitle: "用户信息错误")
            completionHandler(.failed)
        }
    }
    
    private func startOrder(reservationId: String, siteId: String) {
        Endpoint.startOrder(reservationId: reservationId, siteId: siteId) { _ in
            
        }
    }
    
    private func scheduleOrderFinishFlowIfNeeded() {
        guard OrderManager.shared.siteTime == nil, !orderFinishFlowScheduled else {
            return
        }
        
        orderFinishFlowScheduled = true
        let showOrderFinishedWorkItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.showSiteTimeFinished()
        }
        let showLoginWorkItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.hideSiteTimeFinished()
            self.showLogin()
        }
        self.showOrderFinishedWorkItem = showOrderFinishedWorkItem
        self.showLoginWorkItem = showLoginWorkItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: showOrderFinishedWorkItem)
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.3, execute: showLoginWorkItem)
    }
    
    private func cancelOrderFinishFlow() {
        showOrderFinishedWorkItem?.cancel()
        showLoginWorkItem?.cancel()
        showOrderFinishedWorkItem = nil
        showLoginWorkItem = nil
        orderFinishFlowScheduled = false
    }
}
