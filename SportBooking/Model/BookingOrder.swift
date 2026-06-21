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
    var access_token: String
    var expires_in: TimeInterval
}

struct ResponseDecodable: Codable {
    var errmsg: String
    var errcode: Int
    var resp_data: String?
}

struct CourseOffer: Codable {
    var _id = ""
    var course_level = ""
    var course_tip = ""
    var course_title = ""
    var course_count = 0
    var course_time = 0
    var course_price = 0
    var remark = ""
    var coach_avatar = ""
    var coach_nickname = ""
    var coach_intro = ""
    var coach_cover_video_url: String?
    var state = 0
    var pay_code_url: String?
    var pay_expire_time: Int?
    
    var video_url = ""
    var isHidden: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case _id
        case course_level
        case course_tip
        case course_title
        case course_count
        case course_time
        case course_price
        case remark
        case coach_avatar
        case coach_nickname
        case coach_intro
        case coach_cover_video_url
        case state
        case pay_code_url
        case pay_expire_time
    }
}

struct BookingOrder: Codable {
    var place_id: String?
    var state: OrderState
    var reservation = Reservation()
}

struct BookingOrderList: Codable {
    var list: [BookingOrder]
}

struct AESResult: Codable {
    var success = false
    var data = ""
    var errMsg = ""
}

struct ConfigAndPlaceList: Codable {
    var data = ConfigAndPlaceListData()
}

struct ConfigAndPlaceListData: Codable {
    var config = Config()
    var place_list = [Place]()
}

struct Config: Codable {
    var app_name = ""
}

struct PlaceList: Codable {
    var list: [Place]
    
    var selectedPlace: Place? {
        if let selected = list.first(where: { $0.isSelected ?? false }) {
            return selected
        }
        return list.first
    }
    
    var selectedSite: Site? {
        return selectedPlace?.selectedSite
    }
}

struct Place: Codable {
    var _id = ""
    var order = 0
    var shortname = ""
    var service_qrcode_image = ""
    var sites = [Site]()
    var pages: [String: String]?
    
    var isSelected: Bool?
    
    var selectedSite: Site? {
        if let selected = sites.first(where: { $0.isSelected ?? false }) {
            return selected
        }
        return sites.first
    }
}

struct Site: Codable {
    var name = ""
    var _id = ""
    var place_id = ""
    var order = 1
    var wxacode: String?
    var position_sections: [PositionSection]?
    var device_token: String?
    
    var isSelected: Bool?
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
    var reservation_id: String?
    var place = Place()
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
    var _id = ""
    var date = ""
    var time_ranges = [TimeRange]()
}

struct TimeRange: Codable {
    var reservation_id: String?
    var end_time = ""
    var place_id: String?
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
    var user: User?
}

struct User: Codable {
    var _id = ""
    var binded_phone = ""
    var nickname: String?
    var roleList: [UserRole]?
    
    var isMentor: Bool {
        if roleList != nil && !roleList!.isEmpty {
            var isMentor = false
            for item in roleList! {
                if item.role.key == "mentor" {
                    isMentor = true
                    break
                }
            }
            return isMentor
        }
        return false
    }
    
    var isAdmin: Bool {
        if roleList != nil && !roleList!.isEmpty {
            var hasAdminRole = false
            for item in roleList! {
                if item.role.is_admin {
                    hasAdminRole = true
                    break
                }
            }
            return hasAdminRole
        }
        return false
    }
    
    func hasPermissionRobotOpenForPlace(_ placeId: String?) -> Bool {
        if roleList != nil && !roleList!.isEmpty {
            var hasPermission = false
            for item in roleList! {
                if (item.place_id == "" || item.place_id == placeId) && !item.permissionList.isEmpty && item.permissionList.first(where: { $0.key == "robot_open" }) != nil {
                    hasPermission = true
                    break
                }
            }
            return hasPermission
        }
        return false
    }
}

struct UserRole: Codable {
    var role = Role()
    var permissionList = [Permission]()
    var place_id = ""
}

struct Role: Codable {
    var is_admin = false
    var key = ""
}

struct Permission: Codable {
    var key = ""
}

struct CouponRecordList: Codable {
    var list: [CouponRecord]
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

struct CameraList: Codable {
    var data: [Camera]
}

struct Camera: Codable {
    var ptz = false
    var device_serial = ""
    var channel_no = 0
}

struct RebootCameraParams: Encodable {
    var deviceSerial: String
    var payload: [String: Int]
}

struct RebootCameraResponse: Codable {
    var code = 0
    var msg = ""
}
