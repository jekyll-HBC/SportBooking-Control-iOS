//
//  YSHorDashRadiusBoard.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/30.
//

import UIKit

class YSHorDashRadiusBoard: UIView {
    private lazy var dashBoard: YSHorDashBoard = {
        return YSHorDashBoard(frame: CGRect(x: 0, y: frame.height - 8, width: 4 + 48 + 4, height: 8))
    }()
    private lazy var arrowView: UIImageView = {
        let imageView = UIImageView(frame: CGRect(x: frame.width / 2 - 6, y: 0 , width: 12, height: 12))
        imageView.image = UIImage(named: "ptz_scale_arrow_down")
        return imageView
    }()
    private lazy var lineLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.bounds = CGRect(x: 0, y: frame.height - 1, width: frame.width, height: 1)
        layer.borderWidth = 0
        layer.frame = CGRect(x: 0, y: frame.height - 1, width: frame.width, height: 1)
        layer.colors = [
            UIColor(white: 1, alpha: 0).cgColor,
            UIColor.white.cgColor,
            UIColor.white.cgColor,
            UIColor(white:1, alpha: 0).cgColor
        ]
        layer.locations = [
            NSNumber(value: 1.0 / frame.width),
            NSNumber(value: 4.0 / frame.width),
            NSNumber(value: (frame.width - 4) / frame.width),
            NSNumber(value: (frame.width - 1) / frame.width)
        ]
        layer.startPoint = CGPoint(x: 0, y: 0)
        layer.endPoint = CGPoint(x: 1, y: 0)
        return layer
    }()
    
    init(frame: CGRect, percent: Float) {
        super.init(frame: frame)
        
        addSubview(arrowView)
        addSubview(dashBoard)
        layer.addSublayer(lineLayer)
        updatePercent(percent: percent, isSupportNoLimit: false)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updatePercent(percent: Float, isSupportNoLimit: Bool) {
        if isSupportNoLimit {
            dashBoard.updatePercent(percent)
            dashBoard.setNeedsLayout()
            dashBoard.layoutIfNeeded()
            arrowView.frame = CGRect(x: frame.width / 2 - 6, y: 0 , width: 12, height: 12)
        }
        else {
            dashBoard.updatePercent(0.5)
            let curWidth = CGFloat(percent) * (frame.width - 8)
            arrowView.frame = CGRect(x: curWidth + 4 - 6, y: 0 , width: 12, height: 12)
        }
    }
}


class YSHorDashBoard: UIView {
    var percent: Float = 0
    
    override init(frame: CGRect) {
        percent = 0.5
        super.init(frame: frame)
        
        backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updatePercent(_ percent: Float) {
        let curValue = Int(self.percent) * 100
        let nValue = Int(percent) * 100
        if curValue == nValue {
            return
        }
        
        self.percent = percent
        setNeedsDisplay()
    }
    
    override func draw(_ rect: CGRect) {
        guard let con = UIGraphicsGetCurrentContext() else { return }
        con.setLineWidth(1)
        con.setStrokeColor(UIColor.white.cgColor)
        con.setLineWidth(1)
        
        let x: CGFloat = CGFloat(percent) * 360 / 90
        let offsetX: CGFloat = (CGFloat(percent) * 360 - 90 * x) * 6 / 45
        let firstX: CGFloat = 4
        for i in 0..<10 {
            if firstX - offsetX + CGFloat(i) * 6 < 4 {
                continue;
            }
            if firstX - offsetX + CGFloat(i) * 6 > frame.width - 4 {
                continue;
            }
            con.move(to: CGPoint(x: firstX - offsetX + CGFloat(i) * 6, y: frame.height - 1))
            con.addLine(to: CGPoint(x: firstX - offsetX + CGFloat(i) * 6, y: i % 2 == 1 ? frame.height / 2 : 0))
            con.strokePath()
        }
    }
}
