//
//  AppDelegate.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/21.
//

import UIKit
import EZOpenSDKFramework
import UserNotifications
import Alamofire

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var tabBarController: UITabBarController!
    private var tipView: TipView?
    private var courseOfferView: CourseOfferView?
    private var courseOfferPayView: CourseOfferPayView?
    private var courseOfferPaidView: CourseOfferPaidView?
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
        
        //        EZOpenSDK.initLib(withAppKey: "3fdc754586e64e9793f2dc81973bb4c8")
        //        EZOpenSDK.setAccessToken("at.8o6e2javcoulpt066nxfh7wu85f58dfx-1aor7heuw1-0tcc138-l5lszx8l0")
        
        TXPlayerManager.shared.setup()
        
        NotificationCenter.default.addObserver(self, selector: #selector(onCheckOrderResult), name: .CheckOrderResult, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onAdminOpenOrder), name: .AdminOpenOrder, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteTimeUpdated), name: .SiteTimeUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onCourseOfferUpdated), name: .CourseOfferUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onTennisMachineStopped), name: .TennisMachineStopped, object: nil)
        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
//            OrderManager.shared.receiveCourseOffer(self.testCourseOffer())
//        }
        
        return true
    }
    
    private func testCourseOffer() -> CourseOffer {
        var courseOffer =  CourseOffer()
        courseOffer._id = "695381c26a3005dd0026bbb03224f721"
        courseOffer.course_level = "零基础/握拍与站位"
        courseOffer.course_tip = "适合第一次来或刚开始练球"
        courseOffer.course_title = "【迷你课】新手20分钟快速入门"
        courseOffer.course_count = 1
        courseOffer.course_price = 4990
        courseOffer.remark = "大吉大利大吉大利大件垃圾阿拉斯加的啦睡觉了"
        courseOffer.coach_avatar = "cloud://tt-cloud-3gmp5vxye8a33522.7474-tt-cloud-3gmp5vxye8a33522-1323052652/coach/avatar/2da1518365e5431f00ab275b7577d411/1781420333192.jpg"
        courseOffer.coach_nickname = "张龙"
        courseOffer.coach_intro = "测试教练"
        courseOffer.pay_code_url = "weixin://wxpay/bizpayurl?pr=3QD7ISpz1"
        courseOffer.pay_expire_time = (Int(Date().timeIntervalSince1970) + 1800) * 1000
        courseOffer.state = 0
        return courseOffer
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
            if showPendingCourseOfferIfNeeded() {
                return
            }
            scheduleOrderFinishFlowIfNeeded()
        } else {
            cancelOrderFinishFlow()
            dismissCourseOfferViews()
            hideLogin()
            showTipView()
        }
    }
    
    @objc private func onCourseOfferUpdated(_ notification: Notification) {
        guard let offer = notification.userInfo?["offer"] as? CourseOffer else { return }
        if OrderManager.shared.siteTime == nil {
            if offer.state == 0 {
                _ = showCourseOfferIfNeeded()
            } else if offer.state == 1 {
                _ = showCourseOfferPaidIfNeeded()
            }
        } else {
            HUD.show(status: .success, title: "\(offer.coach_nickname)教练推荐了一节迷你课", subtitle: "订单结束后为您展示")
        }
    }
    
    @objc private func onTennisMachineStopped() {
        _ = showPendingCourseOfferIfNeeded()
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
           let data = try? JSONSerialization.data(withJSONObject: offerDict),
           let courseOffer = try? JSONDecoder().decode(CourseOffer.self, from: data) {
            OrderManager.shared.receiveCourseOffer(courseOffer)
            completionHandler(.newData)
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
            guard let self, self.courseOfferView == nil, self.courseOfferPaidView == nil else { return }
            self.showSiteTimeFinished()
        }
        let showLoginWorkItem = DispatchWorkItem { [weak self] in
            guard let self, self.courseOfferView == nil, self.courseOfferPaidView == nil else { return }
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
    
    private func continueAfterCourseOfferDismissal() {
        if !showPendingCourseOfferIfNeeded() {
            scheduleOrderFinishFlowIfNeeded()
        }
    }
    
    private func dismissCourseOfferViews() {
        if let offerView = courseOfferView {
            courseOfferView = nil
            offerView.close()
        }
        if let payView = courseOfferPayView {
            courseOfferPayView = nil
            payView.stopTimer()
            payView.close()
        }
        if let paidView = courseOfferPaidView {
            courseOfferPaidView = nil
            paidView.close()
        }
        if let offer = OrderManager.shared.pendingCourseOffer {
            OrderManager.shared.consumePendingCourseOffer(id: offer._id, state: offer.state)
        }
    }
    
    @discardableResult
    private func showPendingCourseOfferIfNeeded() -> Bool {
        guard let offer = OrderManager.shared.pendingCourseOffer else {
            return false
        }
        
        switch offer.state {
        case 0:
            return showCourseOfferIfNeeded()
        case 1:
            return showCourseOfferPaidIfNeeded()
        default:
            return false
        }
    }
    
    @discardableResult
    private func showCourseOfferIfNeeded() -> Bool {
        if courseOfferView != nil {
            return true
        }
        
        guard OrderManager.shared.siteTime == nil,
              let offer = OrderManager.shared.pendingCourseOffer,
              offer.state == 0,
              let window = UIWindow.hudkeyWindow else {
            return false
        }
        cancelOrderFinishFlow()
        if let paidView = courseOfferPaidView {
            courseOfferPaidView = nil
            paidView.close()
        }
        
        let view = CourseOfferView(frame: CGRect(x: 0, y: 0, width: min(UIScreen.main.bounds.width - 32, 720), height: 0))
        courseOfferView = view
        view.offer = offer
        view.okAction = { [weak self, weak view] in
            guard let self else { return }
            if self.courseOfferView === view {
                self.courseOfferView = nil
            }
            showCourseOfferPayIfNeeded()
        }
        view.closeAction = { [weak self, weak view] in
            guard let self else { return }
            if self.courseOfferView === view {
                self.courseOfferView = nil
            }
            OrderManager.shared.consumePendingCourseOffer(id: offer._id, state: offer.state)
            self.continueAfterCourseOfferDismissal()
        }
        view.popup(inView: window, position: .center, tapBackgroundClose: false)
        return true
    }
    
    @discardableResult
    private func showCourseOfferPayIfNeeded() -> Bool {
        guard OrderManager.shared.siteTime == nil,
              let offer = OrderManager.shared.pendingCourseOffer,
              offer.state == 0,
              let window = UIWindow.hudkeyWindow else {
            return false
        }
        cancelOrderFinishFlow()
        if let payView = courseOfferPayView {
            courseOfferPayView = nil
            payView.close()
        }
        
        let view = CourseOfferPayView(frame: CGRect(x: 0, y: 0, width: min(UIScreen.main.bounds.width - 32, 720), height: 0))
        courseOfferPayView = view
        view.offer = offer
        view.closeAction = { [weak self, weak view] in
            guard let self else { return }
            if self.courseOfferPayView === view {
                self.courseOfferPayView = nil
            }
            showCourseOfferIfNeeded()
        }
        view.popup(inView: window, position: .center, tapBackgroundClose: false)
        return true
    }
    
    @discardableResult
    private func showCourseOfferPaidIfNeeded() -> Bool {
        if courseOfferPaidView != nil {
            return true
        }
        
        guard OrderManager.shared.siteTime == nil,
              let offer = OrderManager.shared.pendingCourseOffer,
              offer.state == 1,
              let window = UIWindow.hudkeyWindow else {
            return false
        }
        cancelOrderFinishFlow()
        if let offerView = courseOfferView {
            courseOfferView = nil
            offerView.close()
        }
        if let payView = courseOfferPayView {
            courseOfferPayView = nil
            payView.stopTimer()
            payView.close()
        }
        
        let view = CourseOfferPaidView(frame: CGRect(x: 0, y: 0, width: min(UIScreen.main.bounds.width - 32, 720), height: 0))
        courseOfferPaidView = view
        view.offer = offer
        view.closeAction = { [weak self, weak view] in
            guard let self else { return }
            if self.courseOfferPaidView === view {
                self.courseOfferPaidView = nil
            }
            OrderManager.shared.consumePendingCourseOffer(id: offer._id, state: offer.state)
            self.continueAfterCourseOfferDismissal()
        }
        view.popup(inView: window, position: .center, tapBackgroundClose: false)
        return true
    }
}
