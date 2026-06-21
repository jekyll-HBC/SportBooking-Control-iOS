//
//  CourseManager.swift
//  SportBooking
//
//  Created by Aimee on 2026/6/19.
//

import UIKit

extension Notification.Name {
    static let CourseOfferUpdated = Notification.Name("SportBooking-CourseOfferUpdatedNotification")
}

class CourseManager {
    static let shared = CourseManager()
    
    private lazy var courseOfferView: CourseOfferView = {
        let view = CourseOfferView(frame: CGRect(x: 0, y: 0, width: min(UIScreen.main.bounds.width - 32, 720), height: 0))
        view.okAction = { [weak self] in
            self?.showCourseOfferPayView()
        }
        view.cancelAction = { [weak self] in
            self?.courseOffer?.isHidden = true
            self?.courseOfferView.clearPlayer()
            OrderManager.shared.started = true
        }
        view.closeAction = { [weak self] in
            self?.courseOffer?.isHidden = true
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
            self?.courseOfferView.clearPlayer()
        }
        return view
    }()
    
    var courseOffer: CourseOffer? {
        didSet {
            NotificationCenter.default.post(name: .CourseOfferUpdated, object: nil)
        }
    }
    
    func receiveCourseOffer(_ offer: CourseOffer) {
        if OrderManager.shared.siteTime == nil {
            clear()
            return
        }
        
        if courseOffer != nil && !courseOffer!.isHidden {
            if courseOffer!._id == offer._id && courseOffer!.state == 0 && offer.state == 1 {
                courseOffer = offer
                showCourseOfferPaidView()
            }
        } else {
            courseOffer = offer
            getVideoUrl { [weak self] url in
                self?.courseOffer?.video_url = url ?? ""
                self?.showCourseOfferView()
            }
        }
    }
    
    func clear() {
        courseOffer = nil
        if courseOfferView.superview != nil {
            courseOfferView.close()
        }
        if courseOfferPayView.superview != nil {
            courseOfferPayView.close()
        }
        if courseOfferPaidView.superview != nil {
            courseOfferPaidView.close()
        }
    }
    
    func showCourseOfferView() {
        guard var courseOffer,
              let window = UIWindow.hudkeyWindow else {
            return
        }
        
        courseOffer.isHidden = false
        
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
        guard let containerView = fromView.superview else { return }
        
        toView.frame = fromView.frame
        toView.alpha = 0
        toView.setPuBackgroundView(fromView.puBackgroundView())
        toView.setPuPopupPosition(fromView.puPopupPosition())
        fromView.alpha = 1
        containerView.addSubview(toView)
        
        UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut]) {
            toView.alpha = 1
            fromView.alpha = 0
        } completion: { _ in
            fromView.removeFromSuperview()
            fromView.alpha = 1
        }
    }
    
    func getVideoUrl(_ completed: ((String?) -> Void)?) {
        guard let urlString = courseOffer!.coach_cover_video_url else { return }
        Endpoint.getTempFileURL(fileList: [urlString]) { files, error in
            if error == nil {
                completed?(files!.first!.tempFileURL)
            } else {
                completed?(nil)
            }
        }
    }
}
