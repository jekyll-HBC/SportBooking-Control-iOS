//
//  SelectedBallsView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit
import AVFoundation
import Nuke

class SelectedBallsView: UIView {
    private lazy var randomButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.titleLabel?.numberOfLines = 0
        button.setTitle("顺序\n发球", for: .normal)
        button.addTarget(self, action: #selector(actionRandom), for: .touchUpInside)
        return button
    }()
    private lazy var collectionView = makeCollectionView()
    private lazy var clearButton = makeClearButton()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .tertiaryLabel
        label.font = .systemFont(ofSize: 14)
        label.text = "点按点位可删除该点位，长按⌫可清空选中点位"
        return label
    }()
    
    var random = false {
        didSet {
            let title = random ? "随机\n发球" : "顺序\n发球"
            randomButton.titleLabel?.text = title
            randomButton.setTitle(title, for: .normal)
            
            Control.random = random ? 1 : 0
            BluetoothManager.shared.send(message: Control.random(random))
        }
    }
    var maxCount = 28 {
        didSet {
            collectionView.reloadData()
        }
    }
    var positions = [Int]() {
        didSet {
            var height: CGFloat = 80 + 8
            if positions.count > 0 {
                let totalWidth = UIScreen.main.bounds.width - 96
                let count = floor(totalWidth / 40)
                let rows = max(ceil(Double(positions.count) / count), 2)
                height = 40 * rows + 8
            }
            
            collectionView.frame.size.height = height
            collectionView.snp.updateConstraints { make in
                make.height.equalTo(height)
            }
            
            collectionView.reloadData()
        }
    }
    var clearPositionAction: ((Int) -> Void)?
    var clearAction: (() -> Void)?
    var clearAllAction: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 4
    }
    
    private func createUI() {
        addSubview(randomButton)
        addSubview(collectionView)
        addSubview(clearButton)
        addSubview(tipLabel)
        
        randomButton.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.centerY.equalTo(collectionView)
            make.width.equalTo(66)
            make.height.equalTo(66)
        }
        
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(randomButton.snp.trailing).offset(16)
            make.top.equalTo(0)
            make.height.equalTo(80 + 8)
        }
        
        clearButton.snp.makeConstraints { make in
            make.leading.equalTo(collectionView.snp.trailing).offset(8)
            make.trailing.equalTo(0)
            make.centerY.equalTo(collectionView)
            make.width.equalTo(66)
            make.height.equalTo(66)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(collectionView.snp.bottom).offset(0)
            make.bottom.equalTo(-8)
        }
    }
    
    private func makeCollectionView() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 40, height: 40)
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.sectionInset = UIEdgeInsets(top: 4, left: 0, bottom: 4, right: 0)
        
        let collectionView = UICollectionView.defaultCollectionView(layout: layout)
        collectionView.alwaysBounceVertical = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.register(SelectedBallCell.self, forCellWithReuseIdentifier: "SelectedBallCell")
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.isScrollEnabled = false

        return collectionView
    }
    
    private func makeClearButton() -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .secondaryLabel
        button.setImage(UIImage(named: "SBIconBackspace"), for: .normal)
        button.addTarget(self, action: #selector(actionClear), for: .touchUpInside)
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(actionClearLongPress))
        longPressGesture.minimumPressDuration = 0.5
        button.addGestureRecognizer(longPressGesture)
        return button
    }
    
    @objc private func actionRandom() {
        random.toggle()
        AudioServicesPlaySystemSound(1123)
    }
    
    @objc private func actionClear() {
        clearAction?()
        AudioServicesPlaySystemSound(1123)
    }
    
    @objc private func actionClearLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            clearAllAction?()
            AudioServicesPlaySystemSound(1123)
        }
    }
}

// MARK: - UICollectionViewDataSource

extension SelectedBallsView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return positions.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SelectedBallCell", for: indexPath) as! SelectedBallCell
        cell.index = indexPath.item + 1
        if indexPath.item < positions.count {
            cell.position = positions[indexPath.item]
        } else {
            cell.position = 0
        }
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension SelectedBallsView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        if indexPath.item < positions.count {
            clearPositionAction?(indexPath.item)
            AudioServicesPlaySystemSound(1123)
        }
    }
}

// MARK: - UICollectionViewCell

class SelectedBallCell: UICollectionViewCell {
    private lazy var nameLabel = UILabel()
    private lazy var dashedBorder = CAShapeLayer()
    
    var index = 1 {
        didSet {
            nameLabel.text = "\(index)"
        }
    }
    
    var position = 0 {
        didSet {
            if position == 0 {
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                dashedBorder.opacity = 0 // 1
                CATransaction.commit()
                
                nameLabel.layer.borderColor = UIColor.clear.cgColor
                nameLabel.textColor = .tertiaryLabel
                nameLabel.text = "" // "\(index)"
            } else {
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                dashedBorder.opacity = 0
                CATransaction.commit()
                
                nameLabel.layer.borderColor = UIColor.systemGreen.cgColor
                nameLabel.textColor = .systemGreen
                nameLabel.text = "\(position)"
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        nameLabel.layer.cornerRadius = 16
        nameLabel.layer.borderWidth = 1
        nameLabel.textColor = position == 0 ? .tertiaryLabel : .systemGreen
        nameLabel.font = .systemFont(ofSize: 14)
        nameLabel.textAlignment = .center
        contentView.addSubview(nameLabel)
        
        let frame = CGRect(x: 0, y: 0, width: 32, height: 32)
        dashedBorder.strokeColor = UIColor.tertiaryLabel.cgColor
        dashedBorder.lineWidth = 1
        dashedBorder.lineDashPattern = [6, 3]
        dashedBorder.frame = frame
        dashedBorder.fillColor = nil
        dashedBorder.path = UIBezierPath(ovalIn: frame).cgPath
        
        nameLabel.layer.addSublayer(dashedBorder)
        
        nameLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(32)
            make.height.equalTo(32)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        
        if traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            dashedBorder.strokeColor = UIColor.tertiaryLabel.cgColor
            nameLabel.layer.borderColor = position == 0 ? UIColor.systemGreen.cgColor : UIColor.systemGreen.cgColor
        }
    }
}
