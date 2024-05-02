//
//  AppDelegate.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/21.
//

import UIKit
import EZOpenSDKFramework
import CoreLocation

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var tabBarController: UITabBarController!
    
    var showingLogin = false
        
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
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
        
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteTimeUpdated), name: .SiteTimeUpdated, object: nil)
        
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
        
        OrderManager.shared.siteTime = nil
        
        tabBarController.presentedViewController?.dismiss(animated: false)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let vc = LoginViewController()
            let navi = NavigationController(rootViewController: vc)
            navi.modalPresentationStyle = .fullScreen
            navi.modalTransitionStyle = .coverVertical
            self.tabBarController.present(navi, animated: true)
            
            self.showingLogin = false
        }
    }
    
    func hideLogin() {
        if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController {
            if top is LoginViewController {
                top.dismiss(animated: true)
            }
        }
    }
    
    func showSiteTimeFinished() {
        if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController {
            if top is SiteTimeFinishedViewController {
                return
            }
        }
        
        let vc = SiteTimeFinishedViewController()
        vc.mode = .finish
        vc.modalPresentationStyle = .fullScreen
        vc.modalTransitionStyle = .coverVertical
        tabBarController.present(vc, animated: true)
    }
    
    @objc private func onSiteTimeUpdated() {
        if showingLogin {
            return
        }
        
        if OrderManager.shared.siteTime == nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.showSiteTimeFinished()
            }
        } else {
            hideLogin()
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
        
        BluetoothManager.shared.autoConnect()
        
        if let data = UserDefaults.standard.object(forKey: "SportBooking-SiteTime") as? Data {
            let decoder = JSONDecoder()
            if let siteTime = try? decoder.decode(SiteTime.self, from: data) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    OrderManager.shared.checkSiteTime(siteTime)
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.showLogin()
                }
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.showLogin()
            }
        }
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        print("applicationWillResignActive")
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        print("applicationWillTerminate")
        
        BluetoothManager.shared.send(message: Control.stop())
    }
}
