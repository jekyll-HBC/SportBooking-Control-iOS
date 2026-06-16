//
//  TXPlayerManager.swift
//  SportBooking
//
//  Created by zhanglong on 2026/6/16.
//

import TXLiteAVSDK_Player

class TXPlayerManager: NSObject {
    static let shared = TXPlayerManager()
    
    func setup() {
        let licenseURL = "https://1323052652.trtcube-license.cn/license/v2/1323052652_1/v_cube.license"
        let licenseKey = "a55ce7fa21a8fb705ee2784fd34cc5a9"
        TXLiveBase.setLicenceURL(licenseURL, key: licenseKey)
        TXLiveBase.sharedInstance().delegate = self
        NSLog("TXLiveBase SDK Version = %@", TXLiveBase.getSDKVersionStr())
    }
}

// MARK: - TXLiveBaseDelegate

extension TXPlayerManager: TXLiveBaseDelegate {
    func onLicenceLoaded(_ result: Int32, reason: String) {
        NSLog("TXLiveBase onLicenceLoaded: result:%d reason:%@", result, reason)
    }
}
