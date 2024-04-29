//
//  BookingOrder.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/22.
//

import Foundation

enum OrderState: Int, Decodable {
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

struct AccessToken: Decodable {
    let access_token: String
    let expires_in: TimeInterval
}

struct ResponseDecodable: Decodable {
    let errmsg: String
    let errcode: Int
    let resp_data: String?
}

struct BookingOrder: Decodable {
    var state: OrderState
    var reservation = Reservation()
}

struct BookingOrderList: Decodable {
    let list: [BookingOrder]
}

struct PlaceList: Decodable {
    let list: [Place]
}

struct Place: Decodable {
    var sites = [Site]()
}

struct Site: Codable {
    var name = ""
    var _id = ""
    var place_id = ""
    var order = 1
    var wxacode = ""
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

struct Reservation: Decodable {
    var date = ""
    var time_ranges = [TimeRange]()
}

struct TimeRange: Decodable {
    var end_time = ""
    var site_id = ""
    var site_name: String?
    var start_time = ""
    var date: String?
}

struct PlayUser: Decodable {
    var userId = ""
    var time: Int?
}

struct UserList: Decodable {
    let data: [User]?
}

struct User: Decodable {
    var _id = ""
    var binded_phone = ""
    var nickname: String?
    var is_admin: Bool?
}
