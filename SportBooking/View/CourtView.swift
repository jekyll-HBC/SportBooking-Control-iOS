//
//  CourtView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/3/1.
//

import UIKit
import AVFoundation

class CourtView: UIView {
    private lazy var courtImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "SBImageCourt")
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    private lazy var ballViews: [BallView] = []
    
    private var maxCount = 28
    
    var positions = [Int]() {
        didSet {
            reloadData()
        }
    }
    var positionsUpdatedBlock: (([Int]) -> Void)?
    var clearPositionBlock: ((Int) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        backgroundColor = .clear
        layer.cornerRadius = 4
        layer.masksToBounds = true
    }
    
    private func createUI() {
        addSubview(courtImageView)
        
        courtImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        reloadData()
    }
    
    @objc private func actionSelectBall(_ sender: UITapGestureRecognizer) {
        AudioServicesPlaySystemSound(1123)
        
        let position = sender.view!.tag
        if positions.count == maxCount {
            HUD.show(status: .none, subtitle: "最多设置\(maxCount)个落点")
            return
        }
        positions.append(position)
        
        positionsUpdatedBlock?(positions)
    }
    
    private func reloadData() {
        ballViews.forEach { view in
            view.removeFromSuperview()
        }
        ballViews.removeAll()
        
        let width = UIScreen.main.bounds.width - 16
        let height = round(width * 0.4)
        
        let row1Width = round(width * 0.575)
        let row1Y = round(height * 0.495) - 20
        let row1Spacing = round((row1Width - 5 * 40) / 4)
        let row1X = round((width - row1Width) * 0.5)
        
        for i in 0..<5 {
            let view = BallView(frame: CGRect(x: row1X + (40 + row1Spacing) * CGFloat(i), y: row1Y, width: 40, height: 40))
            view.tag = i + 6
            ballViews.append(view)
        }
        
        let row2Width = round(width * 0.652)
        let row2Y = round(height * 0.795) - 20
        let row2Spacing = round((row2Width - 5 * 40) / 4)
        let row2X = round((width - row2Width) * 0.5)
        
        for i in 0..<5 {
            let view = BallView(frame: CGRect(x: row2X + (40 + row2Spacing) * CGFloat(i), y: row2Y, width: 40, height: 40))
            view.tag = i + 1
            ballViews.append(view)
        }
        
        ballViews.forEach { view in
            let position = view.tag
            view.index = position
            view.count = countOfPosition(position)
            view.isChecked = positions.contains(position)
            view.isDisabled = false
            view.longPressAction = { [weak self] index in
                self?.clearPositionBlock?(index)
            }
            let tap = UITapGestureRecognizer(target: self, action: #selector(actionSelectBall))
            view.addGestureRecognizer(tap)
            addSubview(view)
        }
    }
    
    private func countOfPosition(_ position: Int) -> Int {
        var count = 0
        for p in positions {
            if p == position {
                count += 1
            }
        }
        return count
    }
}

// MARK: - BallView

class BallView: UIView {
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = isChecked ? .systemGreen : .systemGray2
        let wide = UIScreen.main.bounds.width >= 500
        label.layer.cornerRadius = wide ? 20 : 16
        label.layer.masksToBounds = true
        label.textColor = .white
        label.font = .systemFont(ofSize: 14)
        label.textAlignment = .center
        label.isUserInteractionEnabled = true
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(actionLongPress))
        longPressGesture.minimumPressDuration = 0.5
        label.addGestureRecognizer(longPressGesture)
        return label
    }()
    private lazy var countLabel: UILabel = {
        let label = UILabel()
        label.backgroundColor = .systemOrange
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.textColor = .white
        label.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        label.textAlignment = .center
        return label
    }()
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .systemGreen
        imageView.image = UIImage(systemName: "tennisball")
        return imageView
    }()
    
    var index = 1 {
        didSet {
            nameLabel.text = "\(index)"
        }
    }
    var count = 0 {
        didSet {
            if count <= 1 {
                countLabel.text = ""
                countLabel.isHidden = true
            } else {
                countLabel.text = "\(count)"
                countLabel.isHidden = false
            }
            
            countLabel.snp.updateConstraints { make in
                make.width.equalTo(count > 9 ? 24 : 16)
            }
        }
    }
    var isChecked = false {
        didSet {
            nameLabel.backgroundColor = isChecked ? .systemGreen : .systemGray2
        }
    }
    var isDisabled = false {
        didSet {
            nameLabel.isHidden = isDisabled
            imageView.isHidden = !isDisabled
        }
    }
    var longPressAction: ((Int) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        addSubview(nameLabel)
        addSubview(countLabel)
        addSubview(imageView)
        
        let wide = UIScreen.main.bounds.width >= 500
        
        nameLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(wide ? 40 : 32)
            make.height.equalTo(wide ? 40 : 32)
        }
        
        countLabel.snp.makeConstraints { make in
            make.centerX.equalTo(nameLabel.snp.trailing).offset(-4)
            make.centerY.equalTo(nameLabel.snp.top).offset(4)
            make.width.equalTo(16)
            make.height.equalTo(16)
        }
        
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(32)
            make.height.equalTo(32)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func actionLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            longPressAction?(index)
        }
    }
}
