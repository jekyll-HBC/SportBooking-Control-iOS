//
//  BookingOrder.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/22.
//

import Foundation

enum OrderState: Int, Codable {
    case canceled = -2
    case deleted = -1
    case waitingPay = 0
    case payed = 1
    case completed = 2
    case waitingRefund = 3
    case refunded = 4
    
    func stateText() -> String {
        switch self {
        case .canceled:
            return "已取消"
        case .deleted:
            return "已删除"
        case .waitingPay:
            return "待付款"
        case .payed:
            return "已付款"
        case .completed:
            return "已完成"
        case .waitingRefund:
            return "退款中"
        case .refunded:
            return "已退款"
        }
    }
}

struct AccessToken: Codable {
    let access_token: String
    let expires_in: TimeInterval
}

struct ResponseDecodable: Codable {
    let errmsg: String
    let errcode: Int
    let resp_data: String?
}

struct BookingOrder: Codable {
    var state: OrderState
    var reservation = Reservation()
}

struct BookingOrderList: Codable {
    let list: [BookingOrder]
}

struct PlaceList: Codable {
    let list: [Place]
}

struct Place: Codable {
    var sites = [Site]()
    var pages: [String: String]?
}

struct Site: Codable {
    var name = ""
    var _id = ""
    var place_id = ""
    var order = 1
    var wxacode = ""
    var position_sections: [PositionSection] = []
    var device_token: String?
}

struct PositionSection: Codable {
    var title = ""
    var items: [PositionItem] = []
}

struct PositionItem: Codable {
    var name = ""
    var positions: [Int] = []
    var top_round = 0
    var bottom_round = 0
    var frequency = 0
    var short_angle = 0
}

struct SiteTime: Codable {
    var site = Site()
    var start: TimeInterval = 0
    var end: TimeInterval = 0
    
    var timeText: String {
        DateFormatter.default().dateFormat = "M月d日"
        let startDate = DateFormatter.default().string(from: Date(timeIntervalSince1970: start))
        let endDate = DateFormatter.default().string(from: Date(timeIntervalSince1970: end))
        DateFormatter.default().dateFormat = "HH:mm"
        let startTime = DateFormatter.default().string(from: Date(timeIntervalSince1970: start))
        let endTime = DateFormatter.default().string(from: Date(timeIntervalSince1970: end))
        if startDate == endDate {
            return "\(startDate)\(startTime)-\(endTime)（\(site.name)）"
        } else {
            return "\(startDate)\(startTime)-\(endDate)\(endTime)（\(site.name)）"
        }
    }
}

struct Reservation: Codable {
    var date = ""
    var time_ranges = [TimeRange]()
}

struct TimeRange: Codable {
    var end_time = ""
    var site_id = ""
    var site_name: String?
    var start_time = ""
    var date: String?
}

struct PlayUser: Codable {
    var userId = ""
    var time: Int?
}

struct UserResult: Codable {
    let user: User?
}

struct User: Codable {
    var _id = ""
    var binded_phone = ""
    var nickname: String?
    var is_admin: Bool?
    var roleList: [Role]?
}

struct Role: Codable {
    var _id = ""
    var type = ""
    var type_name = ""
    var sub_type = ""
    var sub_type_name = ""
}

struct CouponRecordList: Codable {
    let list: [CouponRecord]
}


struct CouponRecord: Codable {
    var _id = ""
    var state = 0
    var type = ""
    var start_time: Double = 0
    var end_time: Double = 0
    var coupon: Coupon
}

struct Coupon: Codable {
    var _id = ""
    var title = ""
}
