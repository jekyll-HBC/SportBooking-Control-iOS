//
//  YSVerDashRadiusBoard.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/30.
//

import UIKit

class YSVerDashRadiusBoard: UIView {
    private lazy var dashBoard: YSVerDashBoard = {
        return YSVerDashBoard(frame: CGRect(x: frame.width - 8, y: 0, width: 8, height: frame.height))
    }()
    private lazy var arrowView: UIImageView = {
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: 12, height: 12))
        imageView.image = UIImage(named: "ptz_scale_arrow_right")
        return imageView
    }()
    
    init(frame: CGRect, percent: Float) {
        super.init(frame: frame)
        
        addSubview(arrowView)
        addSubview(dashBoard)
        updatePercent(percent: percent, animated: false)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updatePercent(percent: Float, animated: Bool) {
        let curHeight = CGFloat(percent) * frame.height
        if animated {
            UIView.animate(withDuration: 0.1) {
                self.arrowView.frame = CGRect(x: 0, y: curHeight - 6, width: 12, height: 12)
            }
        }
        else {
            arrowView.frame = CGRect(x: 0, y: curHeight - 6, width: 12, height: 12)
        }
    }
}

class YSVerDashBoard: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func draw(_ rect: CGRect) {
        guard let con = UIGraphicsGetCurrentContext() else { return }
        con.setLineWidth(1)
        con.setStrokeColor(UIColor.white.cgColor)
        con.setLineWidth(1)
        
        let margin = ceil(frame.height / 8)
        for i in 0...9 {
            if i == 0 {
                con.move(to: CGPoint(x: 0, y: 1))
                con.addLine(to: CGPoint(x: frame.width - 1, y: 1))
            }
            else if i == 9 {
                con.move(to: CGPoint(x: 0, y: frame.height - 0.5))
                con.addLine(to: CGPoint(x: frame.width - 1, y: frame.height - 0.5))
            }
            else {
                con.move(to: CGPoint(x: i % 2 == 1 ? frame.width / 2 : 0, y: CGFloat(i) * margin))
                con.addLine(to: CGPoint(x: frame.width - 1, y: CGFloat(i) * margin))
            }
            con.strokePath()
        }
        
        con.move(to: CGPoint(x: frame.width - 1, y: 0))
        con.addLine(to: CGPoint(x: frame.width - 1, y: frame.height))
        con.strokePath()
    }
}
