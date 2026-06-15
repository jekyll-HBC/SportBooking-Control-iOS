//
//  BluetoothManager.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/22.
//

import CoreBluetooth
import UIKit

extension Notification.Name {
    static let PeripheralsUpdated = Notification.Name("SportBooking-PeripheralsUpdatedNotification")
    static let ConnectionUpdated = Notification.Name("SportBooking-ConnectionUpdatedNotification")
}

struct Peripheral: Equatable {
    var peripheral: CBPeripheral
    var rssi: Int
    
    static func == (lhs: Peripheral, rhs: Peripheral) -> Bool {
        return lhs.peripheral.identifier == rhs.peripheral.identifier
    }
}

class BluetoothManager: NSObject {
    static let shared = BluetoothManager()
    
    private var centralManager: CBCentralManager!
    private var peripheralManager: CBPeripheralManager!
    private var serviceId: String?
    private var characteristicId: String?
    private let targetServiceId = "0000FF10-0000-1000-8000-00805F9B34FB"
    private let targetWriteId = "0000FF11-0000-1000-8000-00805F9B34FB"
    private var isManualDisconnect = false
    private var reconnectAttempts = 0
    private let maxReconnectAttempts = 60
    private let reconnectInterval: TimeInterval = 5
    
    private(set) var isCentralPoweredOn = false
    private(set) var isPeripheralPoweredOn = false
    private(set) var isScanning = false
    private(set) var isServiceAdded = false
    private(set) var isAdvertising = false
    private(set) var isConnected = false {
        didSet {
            NotificationCenter.default.post(name: .ConnectionUpdated, object: nil)
        }
    }
    private let UUIDSize = 22
    
    var peripherals = [Peripheral]()
    var selectedPeripheral: Peripheral?
    
    func setup() {
        let optionsCentral: [String: Any] = [
            CBCentralManagerOptionShowPowerAlertKey: NSNumber(booleanLiteral: true),
            CBCentralManagerOptionRestoreIdentifierKey: "SportBooking-Central"
        ]
        centralManager = CBCentralManager(delegate: self, queue: nil, options: optionsCentral)
        
        let optionsPeripheral = [CBPeripheralManagerOptionRestoreIdentifierKey: "SportBooking-Peripheral"]
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil, options: optionsPeripheral)
    }
    
    func startConnect(_ peripheral: Peripheral?) {
        if let peripheral {
            isManualDisconnect = false
            peripheral.peripheral.delegate = self
            centralManager.stopScan()
            centralManager.connect(peripheral.peripheral, options: nil)
        }
    }
    
    func stopConnect() {
        isManualDisconnect = true
        reconnectAttempts = 0
        if let selectedPeripheral {
            centralManager.cancelPeripheralConnection(selectedPeripheral.peripheral)
        } else {
            let serviceUUIDs = [CBUUID(string: targetServiceId)]
            let connectedPeripherals = centralManager.retrieveConnectedPeripherals(withServices: serviceUUIDs)
            if !connectedPeripherals.isEmpty {
                for p in connectedPeripherals {
                    centralManager.cancelPeripheralConnection(p)
                }
            }
        }
    }
    
    func stop() {
        isManualDisconnect = true
        reconnectAttempts = 0
        stopConnect()

        selectedPeripheral = nil
        clearPeripherals()
        
        stopScan()
    }
    
    func send(message: Data) {
        guard let peripheral = selectedPeripheral?.peripheral,
              let services = peripheral.services else {
            return
        }
        
        var ch: CBCharacteristic?
        
        for service in services {
            print("+++:\(service.uuid)")
            if service.uuid.uuidString == "FF10" {
                if let characteristics = service.characteristics {
                    for characteristic in characteristics {
                        print("===:\(characteristic.uuid)")
                        if characteristic.uuid.uuidString == "FF11" {
                            ch = characteristic
                        }
                    }
                }
            }
        }
        
        if ch != nil {
            peripheral.writeValue(message, for: ch!, type: .withResponse)
        }
    }
    
    func startAdvertising() {
        stopAdvertising()
        
        let serviceUUID = CBUUID(string: serviceId!)
        let advertisementData: [String : Any] = [
            CBAdvertisementDataLocalNameKey: "SportBooking-\(UIDevice.getDeviceName())",
            CBAdvertisementDataServiceUUIDsKey: [serviceUUID],
        ]
        peripheralManager.startAdvertising(advertisementData)
    }
    
    func stopAdvertising() {
        isAdvertising = false
        peripheralManager.stopAdvertising()
    }
    
    func addService(serviceId: String, characteristicId: String) {
        isServiceAdded = false
        
        self.serviceId = serviceId
        self.characteristicId = characteristicId
        
        if !isPeripheralPoweredOn {
            return
        }
        
        peripheralManager.removeAllServices()
        
        let serviceUUID = CBUUID(string: serviceId)
        let service = CBMutableService(type: serviceUUID, primary: true)
        
        // 添加特征到服务
        let characteristicUUID = CBUUID(string: characteristicId)
        let characteristic = CBMutableCharacteristic(
            type: characteristicUUID,
            properties: [.read, .write, .notify],
            value: nil,
            permissions: [.readable, .writeable]
        )
        
        service.characteristics = [characteristic]
        
        // 将服务添加到外设
        peripheralManager.add(service)
    }
    
    func autoConnect() {
        if !isCentralPoweredOn {
            return
        }
        
        print("+++ autoConnect")
        
        startScan()
    }
    
    func startScan() {
        isScanning = true
        
//        let serviceUUIDs = [CBUUID(string: targetServiceId)]
//        centralManager.scanForPeripherals(withServices: serviceUUIDs, options: nil)
        centralManager.scanForPeripherals(withServices: nil, options: nil)
    }
    
    func stopScan() {
        isScanning = false
        centralManager.stopScan()
    }
    
    private func addPeripheral(_ peripheral: Peripheral) {
        peripherals.append(peripheral)
        NotificationCenter.default.post(name: .PeripheralsUpdated, object: peripheral)
    }
    
    func clearPeripherals() {
        peripherals.removeAll()
        NotificationCenter.default.post(name: .PeripheralsUpdated, object: nil)
    }
    
    func clearCacheDevice() {
        UserDefaults.standard.removeObject(forKey: "SportBooking-ConnectedDeviceId")
    }
    
    static func getUUIDString(_ string: String) -> String {
        var processedInput = string
        if processedInput.count > 32 {
            processedInput = String(processedInput.prefix(32))
        } else if processedInput.count < 32 {
            let hash = String(processedInput.hashValue)
            processedInput.append(contentsOf: hash.suffix(32 - processedInput.count))
        }
        
        let uuidString = String(format: "%@-%@-%@-%@-%@",
                                String(processedInput.prefix(8)),
                                String(processedInput.prefix(12).suffix(4)),
                                String(processedInput.prefix(16).suffix(4)),
                                String(processedInput.prefix(20).suffix(4)),
                                String(processedInput.suffix(12)))
        print("uuidString: \(uuidString)")
        return uuidString.uppercased()
    }
}

// MARK: - CBCentralManagerDelegate

extension BluetoothManager: CBCentralManagerDelegate {
    func centralManager(_ central: CBCentralManager, willRestoreState dict: [String : Any]) {
        print("central willRestoreState: \(dict)")
    }
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        print("centralManagerDidUpdateState: \(central.state)")
        isCentralPoweredOn = central.state == .poweredOn
        autoConnect()
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        if peripheral.name != nil, RSSI.intValue > -85 {
            let serviceUUIDs = advertisementData["kCBAdvDataServiceUUIDs"] as? [CBUUID] ?? []
            
//            print("didDiscover peripheral:\n======\n\(peripheral.name!):\(peripheral.identifier.uuidString)\nserviceUUIDs: \(serviceUUIDs.map { $0.uuidString })\nrssi: \(RSSI)\n++++++")
            let peripheralWithRSSI = Peripheral(peripheral: peripheral, rssi: RSSI.intValue)
            if !peripherals.contains(peripheralWithRSSI) {
                addPeripheral(peripheralWithRSSI)
            }
            
            let deviceId = UserDefaults.standard.string(forKey: "SportBooking-ConnectedDeviceId")
            if deviceId != nil && peripheral.identifier.uuidString == deviceId {
                selectedPeripheral = peripheralWithRSSI
                startConnect(peripheralWithRSSI)
            }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        print("didConnect: \(peripheral.name ?? ""):\(peripheral.identifier.uuidString)")
        selectedPeripheral?.peripheral.discoverServices(nil)
        isConnected = true
        reconnectAttempts = 0
        isManualDisconnect = false
        selectedPeripheral = Peripheral(peripheral: peripheral, rssi: -66)
        HUD.show(status: .success, subtitle: "连接成功", direction: .horizontal)
        UserDefaults.standard.set(peripheral.identifier.uuidString, forKey: "SportBooking-ConnectedDeviceId")
        
        stopScan()
    }
    
    func centralManager(_ central: CBCentralManager, connectionEventDidOccur event: CBConnectionEvent, for peripheral: CBPeripheral) {
        isConnected = event == .peerConnected
        if isConnected {
            HUD.show(status: .none, subtitle: "已连接", direction: .horizontal)
            selectedPeripheral = Peripheral(peripheral: peripheral, rssi: -66)
        } else {
            HUD.show(status: .none, subtitle: "已断开连接", direction: .horizontal)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        HUD.show(status: .success, subtitle: "断开连接", direction: .horizontal)
        isConnected = false
        if !isManualDisconnect, reconnectAttempts < maxReconnectAttempts {
            reconnectAttempts += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + reconnectInterval) {
                self.autoConnect()
            }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, timestamp: CFAbsoluteTime, isReconnecting: Bool, error: Error?) {
        HUD.show(status: .error, subtitle: "已断开连接", direction: .horizontal)
        isConnected = false
        if !isManualDisconnect, !isReconnecting, reconnectAttempts < maxReconnectAttempts {
            reconnectAttempts += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + reconnectInterval) {
                self.autoConnect()
            }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        if let error {
            HUD.show(status: .error, subtitle: "连接失败，\(error.localizedDescription)", direction: .horizontal)
        } else {
            isConnected = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.startConnect(self.selectedPeripheral)
            }
        }
    }
}

// MARK: - CBPeripheralManagerDelegate

extension BluetoothManager: CBPeripheralManagerDelegate {
    func peripheralManager(_ peripheral: CBPeripheralManager, willRestoreState dict: [String : Any]) {
        print("peripheral willRestoreState: \(dict)")
    }
    
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        print("peripheralManagerDidUpdateState: \(peripheral.state)")
        isPeripheralPoweredOn = peripheral.state == .poweredOn
        if !isServiceAdded && serviceId != nil {
            addService(serviceId: serviceId!, characteristicId: characteristicId!)
        }
    }
    
    func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) {
        if let error {
            print("Failed to add service: \(error.localizedDescription)")
        } else {
            print("Service added successfully")
            isServiceAdded = true
            startAdvertising()
        }
    }
    
    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]) {
        guard let characteristicId else {
            return
        }
        
        let characteristicUUID = CBUUID(string: characteristicId)
        if let request = requests.first, request.characteristic.uuid == characteristicUUID, let data = request.value {
            peripheralManager.respond(to: request, withResult: .success)
                        
            if OrderManager.shared.placeList == nil {
                HUD.show(status: .error, subtitle: "请先设置本机场地信息")
                return
            }
            
            let decoder = JSONDecoder()
            if let playUser = try? decoder.decode(PlayUser.self, from: data) {
                if playUser.time != nil { // 开机
                    OrderManager.shared.checkUserOpenOrder(playUser)
                } else {
                    OrderManager.shared.checkUserOrders(playUser.userId)
                }
            } else {
                HUD.show(status: .error, subtitle: "用户信息错误")
            }
        } else {
            HUD.show(status: .error, subtitle: "未收到订单信息")
        }
    }
    
    func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) {
        if let error = error {
            print("peripheralManagerDidStartAdvertising: \(error.localizedDescription)")
            isAdvertising = true
        } else {
            print("peripheralManagerDidStartAdvertising successfully")
        }
    }
}

// MARK: - CBPeripheralDelegate

extension BluetoothManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error = error {
            print("Error discovering services: \(error.localizedDescription)")
            return
        }
        
        peripheral.services?.forEach { service in
            print("didDiscoverServices: \(service)")
        }
        
        peripheral.services?.forEach {
            selectedPeripheral?.peripheral.discoverCharacteristics(nil, for: $0)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        print("didDiscoverCharacteristicsFor: \(service)")
        
        if let error = error {
            print("Error discovering characteristics: \(error.localizedDescription)")
            return
        }
        
        service.characteristics?.forEach { characteristic in
            print("didDiscoverCharacteristicsFor readValue: \(peripheral.readValue(for: characteristic))")
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        print("didUpdateValueFor: \(characteristic)")
        
        if let error = error {
            print("Error updating value for characteristic: \(error.localizedDescription)")
            return
        }
        
        if let value = characteristic.value {
            for byte in value {
                print(String(format: "0x%02X", byte), terminator: " ")
            }
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error = error {
            HUD.show(status: .error, subtitle: "发送失败，\(error.localizedDescription)", direction: .horizontal)
        } else {
//            HUD.show(status: .success, subtitle: "发送成功", direction: .horizontal)
            peripheral.readValue(for: characteristic)
        }
    }
}
