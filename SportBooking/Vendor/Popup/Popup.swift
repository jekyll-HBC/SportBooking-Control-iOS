//
//  Popup.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit

public enum PopupPosition: Int {
    case center, bottom
}

private var puBackgroundViewKey: UInt8 = 0
private var puPopupPositionKey: UInt8 = 0

extension UIView {
    public func setPuBackgroundView(_ view: UIView?) {
        objc_setAssociatedObject(self, &puBackgroundViewKey, view, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
    
    public func puBackgroundView() -> UIView? {
        return objc_getAssociatedObject(self, &puBackgroundViewKey) as? UIView
    }
    
    public func setPuPopupPosition(_ position: PopupPosition?) {
        objc_setAssociatedObject(self, &puPopupPositionKey, NSNumber(value: position?.rawValue ?? 0), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
    
    public func puPopupPosition() -> PopupPosition? {
        let number = objc_getAssociatedObject(self, &puPopupPositionKey) as? NSNumber
        return number == nil ? nil : PopupPosition(rawValue: number!.intValue)
    }
    
    public func popup(inView view: UIView, position: PopupPosition, tapBackgroundClose: Bool) {
        let size = view.bounds.size
        let backgroundView = UIView(frame: CGRect(origin: .zero, size: size))
        setPuBackgroundView(backgroundView)
        backgroundView.backgroundColor = .clear
        UIWindow.hudkeyWindow?.addSubview(backgroundView)
        backgroundView.addSubview(self)
        
        setPuPopupPosition(position)
        
        // 如果高度为0，先根据内容布局计算出实际高度
        var popupWidth = frame.width
        var popupHeight = frame.height
        if popupHeight == 0 {
            if popupWidth == 0 {
                popupWidth = size.width - 32
            }
            let fitSize = CGSize(width: popupWidth, height: UIView.layoutFittingCompressedSize.height)
            let calculatedSize = systemLayoutSizeFitting(fitSize,
                                                         withHorizontalFittingPriority: .required,
                                                         verticalFittingPriority: .fittingSizeLevel)
            popupWidth = calculatedSize.width
            popupHeight = calculatedSize.height
        }
        
        switch position {
        case .center:
            frame = CGRect(x: (size.width - popupWidth) * 0.5, y: (size.height - popupHeight) * 0.5, width: popupWidth, height: popupHeight)
            alpha = 0
            transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                backgroundView.backgroundColor = UIColor(white: 0, alpha: 0.5)
                self.alpha = 1
                self.transform = .identity
            }
        case .bottom:
            frame = CGRect(x: (size.width - popupWidth) * 0.5, y: (size.height - popupHeight) * 0.5, width: popupWidth, height: popupHeight)
            alpha = 0
            transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                backgroundView.backgroundColor = UIColor(white: 0, alpha: 0.5)
                self.alpha = 1
                self.transform = .identity
            }
        }
    }
    
    public func close(_ completed: (() -> Void)? = nil) {
        let position = puPopupPosition() ?? .center
        switch position {
        case .center:
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                self.puBackgroundView()?.backgroundColor = .clear
                self.alpha = 0
                self.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            } completion: { _ in
                completed?()
                self.puBackgroundView()?.removeFromSuperview()
                self.removeFromSuperview()
            }
        case .bottom:
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                self.puBackgroundView()?.backgroundColor = .clear
                self.alpha = 0
                self.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            } completion: { _ in
                completed?()
                self.puBackgroundView()?.removeFromSuperview()
                self.removeFromSuperview()
            }
        }
    }
}
