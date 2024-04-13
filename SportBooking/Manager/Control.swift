//
//  Control.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/26.
//

import Foundation

// 0x7E, 0x3A, // 帧头
// 0x07, // 命令号
// 0x22, // 数据长度
// 0x01, 0x02, 0x05, 0x04, 0x03, 0x00, 0x00, // 球数据
// 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // 球数据
// 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // 球数据
// 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // 球数据
// 0x28, // 上轮机
// 0x28, // 上轮机
// 0x05, // 出球频率
// 0x10, // 短球角度
// 0x01, // 随机，0关 1开
// 0x01, // 启动 0停止 1启动
// 0x57, // 校验和
// 0x0D, 0x0A // 帧尾

struct Control {
    private static let head: [UInt8] = [126, 58]
    private static let end: [UInt8] = [13, 10]
    
    // 命令号，数据长度
    struct Command {
        static let start: [UInt8] = [7, 34] // 启动
        static let stop: [UInt8] = [6, 1] // 停止
        static let topRound: [UInt8] = [1, 1] // 上轮机速度
        static let bottomRound: [UInt8] = [2, 1] // 下轮速度
        static let frequency: [UInt8] = [3, 1] // 发球频率
        static let shortAngle: [UInt8] = [4, 1] // 短球角度
        static let longAngle: [UInt8] = [5, 1]
        static let swing: [UInt8] = [5, 4]
        static let ballOrder: [UInt8] = [9, 28] // 球序
        static let fineTuning: [UInt8] = [11, 1] // 左右微调
        static let random: [UInt8] = [12, 1] // 随机开关
        static let `repeat`: [UInt8] = [13, 2] // 球组延时
        static let levelAngle: [UInt8] = [16, 1] // 水平角度比例
    }
    
    private static var defaultOrderData: [UInt8] = [
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0
    ]
    
    static var orderData = defaultOrderData
    static var topRound: UInt8 = 45
    static var bottomRound: UInt8 = 45
    static var frequency: UInt8 = 5
    static var shortAngle: UInt8 = 30
    static var random: UInt8 = 0
    
    static var hex = true
    
    static var positions = [Int]() {
        didSet {
            orderData = defaultOrderData
            for (index, position) in positions.enumerated() {
                orderData[index] = UInt8(position)
            }
            print(orderData)
        }
    }
    
    /// 启动
    static func start() -> Data {
        var data = orderData
        data.append(contentsOf: [topRound, bottomRound, frequency, shortAngle, random, 1])
        return getMessage(command: Command.start[0], data: data)
    }
    
    /// 启动
    static func start(controlData: [UInt8]) -> Data {
        var data = orderData
        data.append(contentsOf: controlData)
        return getMessage(command: Command.start[0], data: data)
    }
    
    /// 启动
    static func start(data: [UInt8]) -> Data {
        return getMessage(command: Command.start[0], data: data)
    }
    
    /// 停止
    static func stop() -> Data {
        return getMessage(command: Command.stop[0], data: Array(repeating: 0, count: Int(Command.stop[1])))
    }
    
    /// 球序
    static func ballOrder() -> Data {
        return getMessage(command: Command.ballOrder[0], data: orderData)
    }
    
    /// 随机开关
    static func random(_ random: Bool) -> Data {
        return getMessage(command: Command.random[0], data: [random ? 1 : 0])
    }
    
    /// 上轮机速度 20～100，Step 5
    static func topRound(_ speed: UInt8) -> Data {
        return getMessage(command: Command.topRound[0], data: [fixValue(speed, min: 20, max: 100, step: 5)])
    }
    
    /// 下轮机速度 20～100，Step 5
    static func bottomRound(_ speed: UInt8) -> Data {
        return getMessage(command: Command.bottomRound[0], data: [speed])
    }
    
    /// 频率 1～9，Step 1
    static func frequency(_ frequency: UInt8) -> Data {
        return getMessage(command: Command.frequency[0], data: [frequency])
    }
    
    /// 短球发射角度 1～60，Step 1
    static func shortAngle(_ angle: UInt8) -> Data {
        return getMessage(command: Command.shortAngle[0], data: [angle])
    }
    
    /// 长球发射角度 1～60，Step 1
    static func longAngle(_ angle: UInt8) -> Data {
        return getMessage(command: Command.longAngle[0], data: [angle])
    }
    
    private static func getMessage(command: UInt8, data: [UInt8]) -> Data {
        var array = [UInt8]()
        array.append(contentsOf: head)
        array.append(command)
        array.append(UInt8(data.count))
        array.append(contentsOf: data)
        array.append(getSum(command: command, data: data))
        array.append(contentsOf: end)
        var hex = array.map { String(format: "%02X", $0) }
        print(hex)
        
        hex.remove(at: 0)
        hex.remove(at: 0)
        hex.removeLast(3)
        
        print(hex)
        
        NotificationCenter.default.post(name: NSNotification.Name("Message"), object: hex)
        return Data(array)
    }
    
    private static func getSum(command: UInt8, data: [UInt8]) -> UInt8 {
        var sum: Int = Int(head[0] + head[1] + command) + data.count
        for i in data {
            sum += Int(i)
        }
        let hex = String(sum, radix: 16)
        if let parsed = Int(String(hex.suffix(2)), radix: 16) {
            sum = parsed
        }
        return UInt8(sum)
    }
    
    private static func fixValue(_ value: UInt8, min: UInt8, max: UInt8, step: UInt8) -> UInt8 {
        var v = value
        if value < min {
            v = min
        }
        if value > max {
            v = max
        }
        if v / step != 0 {
            let count = round(Float(v) / Float(step))
            v = (UInt8(count) * step)
        }
        return v
    }
}
