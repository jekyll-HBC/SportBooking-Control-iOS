//
//  Endpoint.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/27.
//

import Foundation
import Alamofire

struct CloudFileList: Codable {
    var fileList = [CloudFile]()
}

struct CloudFile: Codable {
    var fileID = ""
    var tempFileURL = ""
}

struct Endpoint {
    static let tokenURL = "https://api.weixin.qq.com/cgi-bin/stable_token"
    static let tokenGrantType = "client_credential"
    static let appId = "wxd6e7b94d4fe9bf16"
    static let secret = "5ca980b3fd55653fa859e2b47108198a"
    
    static let cloudfunctionURL = "https://api.weixin.qq.com/tcb/invokecloudfunction"
    #if DEBUG
    static let cloudEnv = "tt-cloud-test-4g538klic9ed29c9"
    #else
    static let cloudEnv = "tt-cloud-3gmp5vxye8a33522"
    #endif
    
    typealias ErrorMsg = String
    
    static func getAccessToken(refresh: Bool = false, completion: @escaping (String?, ErrorMsg?) -> Void) {
        let expiresDate = UserDefaults.standard.object(forKey: "SportBooking-ExpiresDate") as? TimeInterval
        if refresh || expiresDate == nil || expiresDate! < Date().timeIntervalSince1970 {
            AF.request(tokenURL, method: .post, parameters: ["grant_type": tokenGrantType, "appid": appId, "secret": secret], encoder: JSONParameterEncoder.default).responseDecodable(of: AccessToken.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    UserDefaults.standard.set(value.access_token, forKey: "SportBooking-AccessToken")
                    let expiresDate = Date().timeIntervalSince1970 + value.expires_in
                    UserDefaults.standard.set(expiresDate, forKey: "SportBooking-ExpiresDate")
                    completion(value.access_token, nil)
                case .failure(let error):
                    completion(nil, "获取 Token 失败，\(error.localizedDescription)")
                }
            }
        } else {
            let accessToken = UserDefaults.standard.object(forKey: "SportBooking-AccessToken") as? String
            completion(accessToken!, nil)
        }
    }
    
    static func getConfigAndPlaceList(refresh: Bool, completion: @escaping (PlaceList?, ErrorMsg?) -> Void) {
        if !refresh, let data = UserDefaults.standard.object(forKey: "SportBooking-PlaceList") as? Data {
            let decoder = JSONDecoder()
            let placeList = (try? decoder.decode(PlaceList.self, from: data))!
            completion(placeList, nil)
        } else {
            getAccessToken(refresh: refresh) { accessToken, error in
                if error != nil {
                    completion(nil, error)
                    return
                }
                let params = ConfigAndPlaceListRequestParameters(states: [1], outside: false)
                AF.request(cloudfunctionURL(accessToken!, "getConfigAndPlaceList"), method: .post, parameters: params, encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                    debugPrint("Response: \(response)")
                    switch response.result {
                    case .success(let value):
                        if let jsonData = value.resp_data?.data(using: .utf8) {
                            let decoder = JSONDecoder()
                            let configAndPlaceList = try? decoder.decode(ConfigAndPlaceList.self, from: jsonData)
                            if let list = configAndPlaceList?.data.place_list, !list.isEmpty {
                                var array = [Place]()
                                for (i, place) in list.enumerated() {
                                    var sorted = place.sites.sorted { $0.order < $1.order }
                                    if sorted.count > 0 {
                                        sorted[0].isSelected = i == 0
                                    }
                                    
                                    var p = place
                                    p.sites = sorted
                                    p.isSelected = i == 0
                                    array.append(p)
                                }
                                let obj = PlaceList(list: array)
                                let encoder = JSONEncoder()
                                if let encoded = try? encoder.encode(obj) {
                                    UserDefaults.standard.set(encoded, forKey: "SportBooking-PlaceList")
                                }
                                completion(obj, nil)
                            } else {
                                completion(nil, "场地列表为空")
                            }
                        } else {
                            completion(nil, "场地列表数据格式错误")
                        }
                    case .failure(let error):
                        completion(nil, "获取场地列表失败，\(error.localizedDescription)")
                    }
                }
            }
        }
    }
    
    static func updateSiteDeviceToken(siteId: String, deviceToken: String, completion: @escaping (ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "updateSiteDeviceToken"), method: .post, parameters: ["site_id": siteId, "device_token": deviceToken], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let dataString = value.resp_data,
                       let result = try? JSONSerialization.jsonObject(with: dataString.data(using: .utf8)!) as? [String: Any],
                       let errMsg = result["errMsg"] as? String {
                        if errMsg == "document.update:ok" {
                            completion(nil)
                        } else {
                            completion("更新DeviceToken失败，更新数据库失败")
                        }
                    } else {
                        completion("更新DeviceToken失败，未知错误")
                    }
                case .failure(let error):
                    completion("更新DeviceToken失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getLevels(completion: @escaping ([Level]?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getLevelList"), method: .post).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        let levelList = try? decoder.decode(LevelList.self, from: jsonData)
                        if let levels = levelList?.data, !levels.isEmpty {
                            let sorted = levels.sorted { $0.order < $1.order }
                            completion(sorted, nil)
                        } else {
                            completion(nil, "水平列表为空")
                        }
                    } else {
                        completion(nil, "水平列表数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取水平列表失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getTempFileURL(fileList: [String], completion: @escaping ([CloudFile]?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getTempFileURL"), method: .post, parameters: ["fileList": fileList], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        let decoder = JSONDecoder()
                        let fileList = try? decoder.decode(CloudFileList.self, from: jsonData)
                        if let files = fileList?.fileList, !files.isEmpty {
                            completion(files, nil)
                        } else {
                            completion(nil, "文件列表为空")
                        }
                    } else {
                        completion(nil, "文件列表数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取文件列表失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getUserOrderList(userId: String, completion: @escaping (Data?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getUserOrderList"), method: .post, parameters: ["userId": userId], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        completion(jsonData, nil)
                    } else {
                        completion(nil, "订单列表数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取订单列表失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getUserRolePlaceInfo(userId: String, placeId: String?, completion: @escaping (Data?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getUserRolePlaceInfo"), method: .post, parameters: ["user_id": userId, "place_id": placeId ?? ""], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        completion(jsonData, nil)
                    } else {
                        completion(nil, "用户信息数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取用户信息失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getOrderDetail(orderId: String, completion: @escaping (Data?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getOrderDetail"), method: .post, parameters: ["_id": orderId], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        completion(jsonData, nil)
                    } else {
                        completion(nil, "订单数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取订单失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getUserCouponList(userId: String, completion: @escaping (Data?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            let params = UserCouponListRequestParameters(userId: userId, states: [1, -1], skip: 0, limit: 20)
            AF.request(cloudfunctionURL(accessToken!, "getUserCouponList"), method: .post, parameters: params, encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        completion(jsonData, nil)
                    } else {
                        completion(nil, "导师优惠卡券信息数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取导师优惠卡券信息失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func getEzvizToken(completion: @escaping (String?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getAccessToken"), method: .post, parameters: ["key": "ys"], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let dataString = value.resp_data,
                       let jsonData = dataString.data(using: .utf8),
                       let result = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                       let dataArray = result["data"] as? [[String: Any]],
                       let token = dataArray.first?["value"] as? String {
                        completion(token, nil)
                    } else {
                        completion(nil, "获取萤石Token失败，数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取萤石Token失败，\(error.localizedDescription)")
                }
            }
        }
    }

    static func getSiteCameraList(siteId: String, completion: @escaping (Data?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "getCameraList"), method: .post, parameters: ["siteIds": [siteId]], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        completion(jsonData, nil)
                    } else {
                        completion(nil, "场地摄像头信息数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取场地摄像头信息失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func aes(mode: String, data: String, completion: @escaping (Data?, ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(nil, error)
                return
            }
            AF.request(cloudfunctionURL(accessToken!, "aes"), method: .post, parameters: ["mode": mode, "data": data], encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let jsonData = value.resp_data?.data(using: .utf8) {
                        completion(jsonData, nil)
                    } else {
                        completion(nil, "订单数据格式错误")
                    }
                case .failure(let error):
                    completion(nil, "获取订单失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func updateOrderControlAc(reservationId: String, siteId: String, on: Bool, completion: @escaping (ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(error)
                return
            }
            let params = OrderControlRequestParameters(reservation_id: reservationId, site_id: siteId, type: "ac", on: on)
            AF.request(cloudfunctionURL(accessToken!, "updateOrderControl"), method: .post, parameters: params, encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let dataString = value.resp_data,
                       let result = try? JSONSerialization.jsonObject(with: dataString.data(using: .utf8)!) as? [String: Any],
                       let success = result["success"] as? Bool,
                       let errMsg = result["errMsg"] as? String {
                        if success {
                            completion(nil)
                        } else {
                            completion(errMsg)
                        }
                    } else {
                        completion("控制失败，未知错误")
                    }
                case .failure(let error):
                    completion("控制失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func startOrder(reservationId: String, siteId: String, completion: @escaping (ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(error)
                return
            }
            
            let params = ActionDataParameters(action: "startOrder", data: ["site_id": siteId, "reservation_id": reservationId])
            AF.request(cloudfunctionURL(accessToken!, "order"), method: .post, parameters: params, encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let dataString = value.resp_data,
                       let result = try? JSONSerialization.jsonObject(with: dataString.data(using: .utf8)!) as? [String: Any],
                       let success = result["success"] as? Bool,
                       let errMsg = result["errMsg"] as? String {
                        if success {
                            completion(nil)
                        } else {
                            completion(errMsg)
                        }
                    } else {
                        completion("开启订单失败，未知错误")
                    }
                case .failure(let error):
                    completion("开启订单失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    static func startCourseOffer(_ courseOfferId: String, completion: @escaping (ErrorMsg?) -> Void) {
        getAccessToken() { accessToken, error in
            if error != nil {
                completion(error)
                return
            }
            
            let params = ActionDataParameters(action: "startCourseOffer", data: ["course_offer_id": courseOfferId])
            AF.request(cloudfunctionURL(accessToken!, "course"), method: .post, parameters: params, encoder: JSONParameterEncoder.default).responseDecodable(of: ResponseDecodable.self) { response in
                debugPrint("Response: \(response)")
                switch response.result {
                case .success(let value):
                    if let dataString = value.resp_data,
                       let result = try? JSONSerialization.jsonObject(with: dataString.data(using: .utf8)!) as? [String: Any],
                       let success = result["success"] as? Bool,
                       let errMsg = result["errMsg"] as? String {
                        if success {
                            completion(nil)
                        } else {
                            completion(errMsg)
                        }
                    } else {
                        completion("开始课程失败，未知错误")
                    }
                case .failure(let error):
                    completion("开始课程失败，\(error.localizedDescription)")
                }
            }
        }
    }
    
    private static func cloudfunctionURL(_ accessToken: String, _ name: String) -> String {
        return "\(cloudfunctionURL)?access_token=\(accessToken)&env=\(cloudEnv)&name=\(name)"
    }
}

struct ConfigAndPlaceListRequestParameters : Codable {
    let states: [Int]
    let outside: Bool
}

struct UserCouponListRequestParameters : Codable {
    let userId: String
    let states: [Int]
    let skip: Int
    let limit: Int
}

struct OrderControlRequestParameters : Codable {
    let reservation_id: String
    let site_id: String
    let type: String
    let on: Bool
}

struct ActionDataParameters : Codable {
    let action: String
    let data: [String: String]
}
