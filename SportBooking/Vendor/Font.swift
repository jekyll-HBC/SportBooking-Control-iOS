//
//  Font.swift
//  SportBooking
//
//  Created by 张龙 on 2024/5/22.
//

import UIKit

extension UIFont {
    static func digitFont(ofSize size: CGFloat, weight: Weight = .regular) -> UIFont {
        return .monospacedDigitSystemFont(ofSize: UIDevice.isLargeScreen() ? size + 2 : size, weight: weight)
    }
    
    static func font(ofSize size: CGFloat, weight: Weight = .regular) -> UIFont {
        return .systemFont(ofSize: UIDevice.isLargeScreen() ? size + 2 : size, weight: weight)
    }
}
