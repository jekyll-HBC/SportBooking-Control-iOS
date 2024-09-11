//
//  OrderManager.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/22.
//

import Foundation
import Alamofire

extension Notification.Name {
    static let CheckOrderResult = Notification.Name("SportBooking-CheckOrderResultNotification")
    static let AdminOpenOrder = Notification.Name("SportBooking-AdminOpenOrderNotification")
    static let SiteTimeUpdated = Notification.Name("SportBooking-SiteTimeUpdatedNotification")
    static let SiteLeftTimeUpdated = Notification.Name("SportBooking-SiteLeftTimeUpdatedNotification")
}

enum OrderResult {
    case success(siteTime: SiteTime) // 成功
    case noOrder // 没有订单
    case wrongSite(siteTimes: [SiteTime]) // 场地错误
    case unarrivedTime(siteTime: SiteTime) // 未到开始时间
    case expiredTime(siteTime: SiteTime) // 已过期
}

class OrderManager {
    static let shared = OrderManager()
    
    static let startDelta: TimeInterval = 10 * 60
    static let endDelta: TimeInterval = 0 * 60
    static let finishTipDelta: TimeInterval = 5 * 60 // 结束前语音提醒
    static let stopTipDelta: TimeInterval = 1 * 60 // 结束停止前弹窗提醒
    
    private let timerDuration: TimeInterval = 1
    private var timer: DispatchSourceTimer?
    private var playTime: TimeInterval? // 开始打球时间，如果晚到了，后面没被订场，是否顺延？
    
    var place: Place!
    var selectedSite: Site! {
        didSet {
            if let selectedSite = selectedSite {
                NotificationCenter.default.post(name: .SiteChanged, object: nil, userInfo: ["site": selectedSite])
                if let deviceToken = deviceToken, deviceToken != selectedSite.device_token {
                    Endpoint.updateSiteDeviceToken(siteId: selectedSite._id, deviceToken: deviceToken) { error in
                        if error != nil {
                            HUD.show(status: .error, subtitle: error)
                        }
                    }
                }
                
//                let serviceId = BluetoothManager.getUUIDString(selectedSite.place_id)
//                let characteristicId = BluetoothManager.getUUIDString(selectedSite._id)
//                BluetoothManager.shared.addService(serviceId: serviceId, characteristicId: characteristicId)
            }
        }
    }
    var currentSiteTime: SiteTime?
    var siteTime: SiteTime? {
        didSet {
            NotificationCenter.default.post(name: .SiteTimeUpdated, object: nil)
            
            if siteTime != nil {
                playTime = Date().timeIntervalSince1970
                
                startTimer()
                
                let encoder = JSONEncoder()
                if let encoded = try? encoder.encode(siteTime!) {
                    UserDefaults.standard.set(encoded, forKey: "SportBooking-SiteTime")
                }
            } else {
                stopTimer()
                
                UserDefaults.standard.set(nil, forKey: "SportBooking-SiteTime")
                
                BluetoothManager.shared.send(message: Control.stop())
            }
        }
    }
    var deviceToken: String?
    
    static func checkOrderData(_ data: Data) {
        let decoder = JSONDecoder()
        if let orderList = try? decoder.decode(BookingOrderList.self, from: data), !orderList.list.isEmpty {
            var timeRanges = [TimeRange]()
            var otherTimeRanges = [TimeRange]()
            for order in orderList.list {
                if order.state == .payed {
                    for var timeRange in order.reservation.time_ranges {
                        timeRange.site_name = shared.getSite(byId: timeRange.site_id).name
                        timeRange.date = order.reservation.date
                        if timeRange.site_id == shared.selectedSite?._id {
                            timeRanges.append(timeRange)
                        } else {
                            otherTimeRanges.append(timeRange)
                        }
                    }
                }
            }
            
            DateFormatter.default().dateFormat = "yyyy-MM-dd HH:mm"
            
            if timeRanges.isEmpty {
                if !otherTimeRanges.isEmpty {
                    var times = [SiteTime]()
                    
                    let now = Date().timeIntervalSince1970
                    
                    for timeRange in otherTimeRanges {
                        let startTimeString = timeRange.date! + " " + timeRange.start_time
                        let endTimeString = timeRange.date! + " " + timeRange.end_time
                        if let startTime = DateFormatter.default().date(from: startTimeString)?.timeIntervalSince1970, let endTime = DateFormatter.default().date(from: endTimeString)?.timeIntervalSince1970 {
                            if now - endTime <= endDelta {
                                var time = SiteTime()
                                time.site = Site(name: timeRange.site_name!, _id: timeRange.site_id)
                                time.start = startTime
                                time.end = endTime
                                times.append(time)
                            }
                        }
                    }
                    
                    if times.isEmpty {
                        postCheckOrderResult(.noOrder)
                    } else {
                        postCheckOrderResult(.wrongSite(siteTimes: times))
                    }
                } else {
                    postCheckOrderResult(.noOrder)
                }
            } else {
                var times = [SiteTime]()
                
                for timeRange in timeRanges {
                    let startTimeString = timeRange.date! + " " + timeRange.start_time
                    let endTimeString = timeRange.date! + " " + timeRange.end_time
                    if let startTime = DateFormatter.default().date(from: startTimeString)?.timeIntervalSince1970, let endTime = DateFormatter.default().date(from: endTimeString)?.timeIntervalSince1970 {
                        var time = SiteTime()
                        time.site = Site(name: timeRange.site_name!, _id: timeRange.site_id)
                        time.start = startTime
                        time.end = endTime
                        times.append(time)
                    }
                }
                
                checkTimes(times)
            }
        } else {
            postCheckOrderResult(.noOrder)
        }
    }
    
    static func checkUserOpenOrderData(_ data: Data, time: Int) {
        let decoder = JSONDecoder()
        if let userResult = try? decoder.decode(UserResult.self, from: data), let user = userResult.user {
            let isAdmin = user.is_admin ?? false
            let isMentor = (user.roleList?.filter{ $0.type == "mentor" })?.count ?? 0 > 0
            if isAdmin {
                addOrder(time)
            } else if isMentor {
                HUD.showLoading(progress: -1, subtitle: "查询中...", direction: .horizontal)
                Endpoint.getUserCouponList(userId: user._id) { couponListData, error in
                    if error == nil {
                        let decoder = JSONDecoder()
                        if let couponList = try? decoder.decode(CouponRecordList.self, from: couponListData!), !couponList.list.isEmpty {
                            var mentorList = couponList.list.filter({ $0.type == "mentor" })
                            if mentorList.isEmpty {
                                HUD.show(status: .error, subtitle: "没有导师卡")
                            } else {
                                mentorList.sort {
                                    if ($0.state > $1.state) {
                                        return true
                                    } else {
                                        return $0.end_time > $1.end_time
                                    }
                                }
                                let now = Date().timeIntervalSince1970 * 1000
                                if mentorList[0].state == 1 && mentorList[0].end_time > now {
                                    addOrder(time)
                                } else {
                                    HUD.show(status: .error, subtitle: "\(mentorList[0].coupon.title)已失效")
                                }
                            }
                        } else {
                            HUD.show(status: .error, subtitle: "没有导师卡")
                        }
                    } else {
                        HUD.show(status: .error, subtitle: error)
                    }
                }
            } else {
                HUD.show(status: .error, subtitle: "用户没有权限")
            }
        } else {
            HUD.show(status: .error, subtitle: "用户信息有误")
        }
    }
    
    static func getCurrentTimestampToMinute() -> TimeInterval {
        let now = Date()
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: now)
        let roundedDate = calendar.date(from: components)!
        let timestamp = roundedDate.timeIntervalSince1970
        return timestamp
    }
    
    static func checkTimes(_ times: [SiteTime]) {
        if times.isEmpty {
            HUD.show(status: .error, subtitle: "订单时间信息有误")
            return
        }
        
        let sorted = times.sorted { $0.start < $1.start }
        var fixedTimes = [SiteTime]()
        var current = sorted[0]
        for i in 1..<sorted.count {
            let next = sorted[i]
            if current.end == next.start {
                current.end = next.end
            } else {
                fixedTimes.append(current)
                current = next
            }
        }
        fixedTimes.append(current)
        
        let now = Date().timeIntervalSince1970
        if let first = fixedTimes.first(where: { now - $0.end <= endDelta }) {
            checkTime(first, now: now)
        } else {
            postCheckOrderResult(.noOrder)
        }
    }
    
    static func checkTime(_ time: SiteTime, now: TimeInterval) {
        if time.start - now > startDelta {
            postCheckOrderResult(.unarrivedTime(siteTime: time))
        } else if (now - time.end > endDelta) {
            postCheckOrderResult(.expiredTime(siteTime: time))
        } else {
            postCheckOrderResult(.success(siteTime: time))
            shared.checkSiteTime(time)
        }
    }
    
    static func postCheckOrderResult(_ result: OrderResult) {
        NotificationCenter.default.post(name: .CheckOrderResult, object: nil, userInfo: ["result": result])
    }
    
    static func addOrder(_ time: Int) {
        let start = getCurrentTimestampToMinute()
        let end = start + TimeInterval(time) * 60
        let siteTime = SiteTime(site: shared.selectedSite, start: start, end: end)
        NotificationCenter.default.post(name: .AdminOpenOrder, object: nil, userInfo: ["siteTime": siteTime])
        shared.checkSiteTime(siteTime)
    }
    
    func startTimer() {
        stopTimer()
        
        timer = DispatchSource.makeTimerSource(queue: .main)
        timer?.schedule(deadline: .now(), repeating: timerDuration)
        timer?.setEventHandler { [weak self] in
            guard let self else { return }
            self.checkSiteTime(self.siteTime)
        }
        timer?.resume()
    }
    
    func stopTimer() {
        timer?.cancel()
        timer = nil
    }
    
    func checkSiteTime(_ siteTime: SiteTime?) {
        guard let siteTime else {
            stopTimer()
            return
        }
        let end = siteTime.end
        let now = Date().timeIntervalSince1970
        
        if now - end > OrderManager.endDelta {
            stopTimer()
            self.siteTime = nil
        } else {
            if timer == nil {
                self.siteTime = siteTime
            }
        }
        
        self.currentSiteTime = siteTime
        
        if self.siteTime != nil {            
            NotificationCenter.default.post(name: .SiteLeftTimeUpdated, object: nil, userInfo: ["leftTime": end - now])
        }
    }
    
    func checkUserOrders(_ userId: String) {
        HUD.showLoading(progress: -1, subtitle: "查询中...", direction: .horizontal)
        Endpoint.getUserOrderList(userId: userId) { data, error in
            if error == nil {
                HUD.show(status: .success, subtitle: "查询成功", direction: .horizontal)
                OrderManager.checkOrderData(data!)
            } else {
                HUD.show(status: .error, subtitle: error!, direction: .horizontal)
            }
        }
    }
    
    func checkUserOpenOrder(_ user: PlayUser) {
        HUD.showLoading(progress: -1, subtitle: "查询中...", direction: .horizontal)
        Endpoint.getUserInfoWithRoles(userId: user.userId) { data, error in
            if error == nil {
                HUD.show(status: .success, subtitle: "查询成功", direction: .horizontal)
                OrderManager.checkUserOpenOrderData(data!, time: user.time!)
            } else {
                HUD.show(status: .error, subtitle: error!, direction: .horizontal)
            }
        }
    }
    
    private func getSite(byId siteId: String) -> Site {
        return place.sites.first { $0._id == siteId }!
    }
}

extension DateFormatter {
    private static var defaultFormatter: DateFormatter!
    
    static func `default`() -> DateFormatter {
        if defaultFormatter == nil {
            defaultFormatter = DateFormatter()
            defaultFormatter.locale = Locale(identifier: "en_US_POSIX")
            defaultFormatter.calendar = Calendar(identifier: .iso8601)
            defaultFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        }
        return defaultFormatter
    }
}
