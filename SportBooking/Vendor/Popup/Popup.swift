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
        
        switch position {
        case .center:
            frame = CGRect(x: (size.width - frame.width) * 0.5, y: (size.height - frame.height) * 0.5, width: frame.width, height: frame.height)
            alpha = 0
            transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                backgroundView.backgroundColor = UIColor(white: 0, alpha: 0.5)
                self.alpha = 1
                self.transform = .identity
            }
        case .bottom:
            frame = CGRect(x: (size.width - frame.width) * 0.5, y: size.height, width: frame.width, height: frame.height)
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                backgroundView.backgroundColor = UIColor(white: 0, alpha: 0.5)
                self.frame = CGRect(x: (size.width - self.frame.width) * 0.5, y: size.height - self.frame.height, width: self.frame.width, height: self.frame.height)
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
                self.alpha = 1
                self.transform = .identity
            }
        case .bottom:
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
                self.puBackgroundView()?.backgroundColor = .clear
                let size = self.puBackgroundView()!.bounds.size
                self.frame = CGRect(x: (size.width - self.frame.width) * 0.5, y: size.height, width: self.frame.width, height: self.frame.height)
            } completion: { _ in
                completed?()
                self.puBackgroundView()?.removeFromSuperview()
                self.removeFromSuperview()
            }
        }
    }
}
