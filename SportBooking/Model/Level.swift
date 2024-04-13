//
//  Level.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/27.
//

import Foundation

struct LevelList: Codable {
    var data = [Level]()
}

struct Level: Codable {
    var title = ""
    var actions = [LevelAction]()
    var order = 1
}


struct LevelAction: Codable {
    var name = ""
    var positions = [UInt8]()
    var help_html = ""
    var help_videos = [LevelHelpVideo]()
}

struct LevelHelpVideo: Codable {
    var title = ""
    var cover = ""
    var duration: TimeInterval = 0
    var url = ""
}
