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
    static let MiniCourseOfferUpdated = Notification.Name("SportBooking-MiniCourseOfferUpdatedNotification")
    static let TennisMachineStopped = Notification.Name("SportBooking-TennisMachineStoppedNotification")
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
    
    var placeList: PlaceList? {
        didSet {
            if let site = placeList?.selectedSite {
                NotificationCenter.default.post(name: .SiteChanged, object: nil, userInfo: ["site": site])
                if let deviceToken = deviceToken,
                   deviceToken != site.device_token || site.device_token_production != apnsProduction {
                    updateSiteDeviceToken(site: site, deviceToken: deviceToken)
                }
                
//                let serviceId = BluetoothManager.getUUIDString(selectedSite.place_id)
//                let characteristicId = BluetoothManager.getUUIDString(selectedSite._id)
//                BluetoothManager.shared.addService(serviceId: serviceId, characteristicId: characteristicId)
            }
        }
    }
    var siteName: String {
        if let place = placeList?.selectedPlace, let site = place.selectedSite {
            return place.shortname + "-" + site.name
        }
        return "未知场地"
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
    var deviceToken: String? {
        didSet {
            if let deviceToken, let site = placeList?.selectedSite,
               deviceToken != site.device_token || site.device_token_production != apnsProduction {
                updateSiteDeviceToken(site: site, deviceToken: deviceToken)
            }
        }
    }
    var pendingMiniCourseOffer: MiniCourseOffer?
    
    static func checkOrderData(_ data: Data) {
        guard let site = shared.placeList?.selectedSite else {
            HUD.show(status: .error, subtitle: "请先设置场地信息")
            return
        }
        
        let decoder = JSONDecoder()
        if let orderList = try? decoder.decode(BookingOrderList.self, from: data), !orderList.list.isEmpty {
            var timeRanges = [TimeRange]()
            var otherTimeRanges = [TimeRange]()
            for order in orderList.list {
                if order.state == .payed {
                    for var timeRange in order.reservation.time_ranges {
                        timeRange.reservation_id = order.reservation._id
                        timeRange.place_id = order.place_id
                        timeRange.site_name = shared.getSite(byId: timeRange.site_id)?.name ?? "未知场地"
                        timeRange.date = order.reservation.date
                        if timeRange.site_id == site._id {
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
                                var place = Place()
                                place._id = timeRange.place_id ?? ""
                                time.reservation_id = timeRange.reservation_id
                                time.place = place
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
                        var place = Place()
                        place._id = timeRange.place_id ?? ""
                        time.reservation_id = timeRange.reservation_id
                        time.place = place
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
            let hasPermissionRobotOpenForPlace = user.hasPermissionRobotOpenForPlace(shared.placeList?.selectedPlace?._id)
            let isMentor = user.isMentor
            if hasPermissionRobotOpenForPlace {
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
        guard let site = shared.placeList?.selectedSite else {
            HUD.show(status: .error, subtitle: "请先设置场地信息", direction: .horizontal)
            return
        }
        
        let start = getCurrentTimestampToMinute()
        let end = start + TimeInterval(time) * 60
        let siteTime = SiteTime(site: site, start: start, end: end)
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

    func receiveMiniCourseOffer(_ offer: MiniCourseOffer) {
        guard pendingMiniCourseOffer?._id != offer._id else { return }
        pendingMiniCourseOffer = offer
        NotificationCenter.default.post(name: .MiniCourseOfferUpdated, object: nil, userInfo: ["offer": offer])
    }

    func consumePendingMiniCourseOffer() {
        pendingMiniCourseOffer = nil
    }

    private func updateSiteDeviceToken(site: Site, deviceToken: String) {
        Endpoint.updateSiteDeviceToken(siteId: site._id, deviceToken: deviceToken, production: apnsProduction) { error in
            if let error {
                HUD.show(status: .error, subtitle: error)
            }
        }
    }

    private var apnsProduction: Bool {
#if DEBUG
        return false
#else
        return true
#endif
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
        Endpoint.getUserRolePlaceInfo(userId: user.userId, placeId: placeList?.selectedPlace?._id) { data, error in
            if error == nil {
                HUD.show(status: .success, subtitle: "查询成功", direction: .horizontal)
                OrderManager.checkUserOpenOrderData(data!, time: user.time!)
            } else {
                HUD.show(status: .error, subtitle: error!, direction: .horizontal)
            }
        }
    }
    
    func getPlace(byId placeId: String?) -> Place? {
        guard let placeList = placeList, !placeList.list.isEmpty else {
            return nil
        }
        if placeId == nil {
            return placeList.list.first { $0.order == 1 }
        }
        for place in placeList.list {
            if place._id == placeId! {
                return place
            }
        }
        return nil
    }
    
    private func getSite(byId siteId: String) -> Site? {
        guard let placeList = placeList, !placeList.list.isEmpty else {
            return nil
        }
        for place in placeList.list {
            for site in place.sites {
                if site._id == siteId {
                    return site
                }
            }
        }
        return nil
    }
    
    func rebootCamera() {
        guard let siteId = placeList?.selectedPlace?.selectedSite?._id else {
            return
        }
        
        Endpoint.getSiteCameraList(siteId: siteId) { cameraListData, error in
            if error == nil {
                let decoder = JSONDecoder()
                if let cameraList = try? decoder.decode(CameraList.self, from: cameraListData!), !cameraList.data.isEmpty {
                    for camera in cameraList.data {
                        if camera.ptz {
                            let params = RebootCameraParams(deviceSerial: camera.device_serial, payload: ["channelNo": camera.channel_no])
                            AF.request("https://api.hiklink.cn/api-device/v2/action/deviceInfo/rebootV2", method: .post, parameters: params, encoder: JSONParameterEncoder.default, headers: ["Content-Type": "application/json", "Authorization": "Bearer 5d9be206-bd15-4c19-b525-abe55752f671"]).responseDecodable(of: RebootCameraResponse.self) { response in
                                debugPrint("rebootCamera Response: \(response)")
                                switch response.result {
                                case .success(let value):
                                    debugPrint("rebootCamera success: \(value.msg)")
                                case .failure(let error):
                                    debugPrint("rebootCamera failure: \(error)")
                                }
                            }
                        }
                    }
                }
            }
        }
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
