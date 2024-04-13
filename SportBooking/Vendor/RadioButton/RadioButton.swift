//
//  RadioButton.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit

public class RadioButton: UIButton {
    private let outerCircleLayer = CAShapeLayer()
    private let innerCircleLayer = CAShapeLayer()
    
    var isChecked: Bool = false {
        didSet {
            let strokeColor = isChecked ? UIColor.systemGreen.cgColor : UIColor.label.cgColor
            let outerRadiusAnimation = CABasicAnimation(keyPath: "strokeColor")
            outerRadiusAnimation.fromValue = outerCircleLayer.strokeColor
            outerRadiusAnimation.toValue = strokeColor
            outerRadiusAnimation.duration = 0.1
            outerCircleLayer.add(outerRadiusAnimation, forKey: "strokeColor")
            outerCircleLayer.strokeColor = strokeColor
            
            let size: CGFloat = isChecked ? 16 : 0
            let path = UIBezierPath(ovalIn: CGRect(x: (bounds.width - size) / 2, y: (bounds.height - size) / 2, width: size, height: size)).cgPath
            
            let innerRadiusAnimation = CABasicAnimation(keyPath: "path")
            innerRadiusAnimation.fromValue = innerCircleLayer.path
            innerRadiusAnimation.toValue = path
            innerRadiusAnimation.duration = 0.1
            innerCircleLayer.add(innerRadiusAnimation, forKey: "path")
            innerCircleLayer.path = path
        }
    }
    
    var checkAction: ((Bool) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupView()
    }
    
    private func setupView() {
        // Outer circle
        let outFrame = CGRect(x: (bounds.width - 20) / 2, y: (bounds.height - 20) / 2, width: 20, height: 20)
        outerCircleLayer.path = UIBezierPath(ovalIn: outFrame).cgPath
        outerCircleLayer.lineWidth = 2
        outerCircleLayer.fillColor = UIColor.clear.cgColor
        outerCircleLayer.strokeColor = isChecked ? UIColor.systemGreen.cgColor : UIColor.label.cgColor
        layer.addSublayer(outerCircleLayer)
        
        // Inner circle (initially hidden)
        let size: CGFloat = isChecked ? 16 : 0
        let path = UIBezierPath(ovalIn: CGRect(x: (bounds.width - size) / 2, y: (bounds.height - size) / 2, width: size, height: size)).cgPath
        innerCircleLayer.path = path
        innerCircleLayer.fillColor = UIColor.systemGreen.cgColor
        innerCircleLayer.strokeColor = UIColor.clear.cgColor
        layer.addSublayer(innerCircleLayer)
        
        addTarget(self, action: #selector(actionCheck), for: .touchUpInside)
    }
    
    @objc private func actionCheck() {
        isChecked.toggle()
        checkAction?(isChecked)
    }
}
