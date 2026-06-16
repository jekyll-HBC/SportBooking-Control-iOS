//
//  InsetLabel.swift
//  SportBooking
//
//  Created by zhanglong on 2026/6/16.
//

import UIKit

class InsetLabel: UILabel {
    var edgeInsets: UIEdgeInsets = .zero {
        didSet {
            guard edgeInsets != oldValue else { return }
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
            setNeedsLayout()
        }
    }
    
    override var intrinsicContentSize: CGSize {
        super.intrinsicContentSize
    }
    
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: edgeInsets))
    }
    
    override func textRect(forBounds bounds: CGRect, limitedToNumberOfLines numberOfLines: Int) -> CGRect {
        let insetBounds = bounds.inset(by: edgeInsets)
        var rect = super.textRect(forBounds: insetBounds, limitedToNumberOfLines: numberOfLines)
        rect.origin.x -= edgeInsets.left
        rect.origin.y -= edgeInsets.top
        rect.size.width += edgeInsets.left + edgeInsets.right
        rect.size.height += edgeInsets.top + edgeInsets.bottom
        return rect
    }
}
