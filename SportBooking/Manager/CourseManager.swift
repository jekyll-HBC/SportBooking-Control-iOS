//
//  CourseManager.swift
//  SportBooking
//
//  Created by Aimee on 2026/6/19.
//

import UIKit

class CourseManager {
    static let shared = CourseManager()
    
    private lazy var courseOfferView: CourseOfferView = {
        let view = CourseOfferView(frame: CGRect(x: 0, y: 0, width: min(UIScreen.main.bounds.width - 32, 720), height: 0))
        view.okAction = { [weak self] in
            self?.showCourseOfferPayView()
        }
        view.closeAction = { [weak self] in
            self?.courseOffer = nil
            self?.courseOfferView.clearPlayer()
        }
        return view
    }()
    private lazy var courseOfferPayView: CourseOfferPayView = {
        let view = CourseOfferPayView(frame: courseOfferView.frame)
        view.closeAction = { [weak self] in
            self?.backCourseOfferView()
        }
        return view
    }()
    private lazy var courseOfferPaidView: CourseOfferPaidView = {
        let view = CourseOfferPaidView(frame: courseOfferView.frame)
        view.closeAction = { [weak self] in
            self?.courseOffer = nil
            self?.courseOfferView.clearPlayer()
        }
        return view
    }()
    
    private var courseOffer: CourseOffer?
    
    func receiveCourseOffer(_ offer: CourseOffer) {
        if courseOffer != nil {
            if courseOffer!._id == offer._id && courseOffer!.state == 0 && offer.state == 1 {
                courseOffer = offer
                showCourseOfferPaidView()
            }
        } else {
            courseOffer = offer
            showCourseOfferView()
        }
    }
    
    private func showCourseOfferView() {
        guard let courseOffer,
              courseOffer.state == 0,
              let window = UIWindow.hudkeyWindow else {
            return
        }
        
        courseOfferView.offer = courseOffer
        courseOfferView.popup(inView: window, position: .center, tapBackgroundClose: false)
    }
    
    private func showCourseOfferPayView() {
        guard let courseOffer,
              courseOffer.state == 0 else {
            return
        }
        
        courseOfferPayView.offer = courseOffer
        transToView(courseOfferPayView, fromView: courseOfferView)
    }
    
    private func backCourseOfferView() {
        transToView(courseOfferView, fromView: courseOfferPayView)
    }
    
    private func showCourseOfferPaidView() {
        guard let courseOffer,
              courseOffer.state == 1 else {
            return
        }
        
        courseOfferPaidView.offer = courseOffer
        
        if courseOfferView.superview != nil {
            transToView(courseOfferPaidView, fromView: courseOfferView)
        }
        
        if courseOfferPayView.superview != nil {
            transToView(courseOfferPaidView, fromView: courseOfferPayView)
        }
    }
    
    private func transToView(_ toView: UIView, fromView: UIView) {
        toView.alpha = 0
        toView.setPuBackgroundView(fromView.puBackgroundView())
        toView.setPuPopupPosition(fromView.puPopupPosition())
        fromView.alpha = 1
        fromView.superview!.addSubview(toView)
        
        UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut]) {
            toView.alpha = 1
            fromView.alpha = 0
        } completion: { _ in
            fromView.removeFromSuperview()
            fromView.alpha = 1
        }
    }
}
