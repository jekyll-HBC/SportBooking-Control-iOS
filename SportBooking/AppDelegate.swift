//
//  AppDelegate.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/21.
//

import UIKit
import EZOpenSDKFramework

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var tabBarController: UITabBarController!
    
    var showingLogin = false
    
    private var time: TimeInterval = 60 * 60
    private var timer: DispatchSourceTimer?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        tabBarController = UITabBarController()
        tabBarController.tabBar.isTranslucent = false
        tabBarController.tabBar.tintColor = UIColor.systemGreen

        let navi1 = NavigationController(rootViewController: ControlViewController())
        navi1.tabBarItem.title = "发球机"
        navi1.tabBarItem.image = UIImage(systemName: "platter.bottom.applewatch.case")
        navi1.tabBarItem.selectedImage = UIImage(systemName: "platter.filled.bottom.applewatch.case")
        
        let navi2 = NavigationController(rootViewController: VideosViewController())
        navi2.tabBarItem.title = "录像"
        navi2.tabBarItem.image = UIImage(systemName: "play.square.stack")
        navi2.tabBarItem.selectedImage = UIImage(systemName: "play.square.stack.fill")
        
        let navi3 = NavigationController(rootViewController: HelpViewController())
        navi3.tabBarItem.title = "求助"
        navi3.tabBarItem.image = UIImage(systemName: "light.beacon.max")
        navi3.tabBarItem.selectedImage = UIImage(systemName: "light.beacon.max.fill")
        
        let viewControllers = [navi1, navi2, navi3]
        tabBarController.viewControllers = viewControllers
        
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.backgroundColor = .systemBackground
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
        
        BluetoothManager.shared.setup()
        
//        EZOpenSDK.initLib(withAppKey: "3fdc754586e64e9793f2dc81973bb4c8")
//        EZOpenSDK.setAccessToken("at.8o6e2javcoulpt066nxfh7wu85f58dfx-1aor7heuw1-0tcc138-l5lszx8l0")
        
//        NotificationCenter.default.addObserver(self, selector: #selector(onSiteTimeUpdated), name: .SiteTimeUpdated, object: nil)
//        
//        timer = DispatchSource.makeTimerSource(queue: .main)
//        timer?.schedule(deadline: .now(), repeating: 1)
//        timer?.setEventHandler { [weak self] in
//            guard let self else { return }
//            time -= 1
//            NotificationCenter.default.post(name: .SiteLeftTimeUpdated, object: nil, userInfo: ["leftTime": time])
//        }
//        timer?.resume()
        
        return true
    }
    
    func showLogin() {
        if showingLogin {
            return
        }
        
        showingLogin = true
        
        if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController {
            if top is LoginViewController {
                return
            }
        }
        
        let vc = LoginViewController()
        let navi = NavigationController(rootViewController: vc)
        navi.modalPresentationStyle = .fullScreen
        navi.modalTransitionStyle = .coverVertical
        tabBarController.present(navi, animated: true)
        
        showingLogin = false
    }
    
    @objc private func onSiteTimeUpdated() {
        if OrderManager.shared.siteTime == nil {
            showLogin()
        } else {
            
        }
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        print("applicationDidBecomeActive")
        
        if let data = UserDefaults.standard.object(forKey: "SportBooking-SiteTime") as? Data {
            let decoder = JSONDecoder()
            if let siteTime = try? decoder.decode(SiteTime.self, from: data) {
                OrderManager.shared.checkSiteTime(siteTime)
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
    }
    
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        if shortcutItem.type == "SearchAction" {
            // 搜索快捷事件
        }
    }
}

