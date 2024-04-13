//
//  SelectedBallsView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit


class SelectedBallsView: UIView {
    private lazy var randomButton = makeRandomButton()
    private lazy var collectionView = makeCollectionView()
    private lazy var clearButton = makeClearButton()
    
    var random = false {
        didSet {
            randomButton.setImage(UIImage(systemName: random ? "shuffle" : "repeat"), for: .normal)
            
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
        
        randomButton.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.centerY.equalTo(collectionView)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        
        let totalWidth = UIScreen.main.bounds.width - 96
        let count = floor(totalWidth / 40)
        let rows = ceil(28 / count)
        
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(randomButton.snp.trailing).offset(0)
            make.top.equalTo(0)
            make.bottom.equalTo(0)
            make.height.equalTo(rows * 40 + 8)
        }
        
        clearButton.snp.makeConstraints { make in
            make.leading.equalTo(collectionView.snp.trailing).offset(0)
            make.trailing.equalTo(0)
            make.centerY.equalTo(collectionView)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
    }
    
    private func makeRandomButton() -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.setImage(UIImage(systemName: "repeat"), for: .normal)
        button.addTarget(self, action: #selector(actionRandom), for: .touchUpInside)
        return button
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
        collectionView.alwaysBounceHorizontal = false
        collectionView.showsHorizontalScrollIndicator = false
        
        collectionView.register(SelectedBallCell.self, forCellWithReuseIdentifier: "SelectedBallCell")
        collectionView.dataSource = self
        collectionView.delegate = self

        return collectionView
    }
    
    private func makeClearButton() -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(systemName: "delete.left"), for: .normal)
        button.addTarget(self, action: #selector(actionClear), for: .touchUpInside)
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(actionClearLongPress))
        longPressGesture.minimumPressDuration = 0.5
        button.addGestureRecognizer(longPressGesture)
        return button
    }
    
    @objc private func actionRandom() {
        random.toggle()
    }
    
    @objc private func actionClear() {
        clearAction?()
    }
    
    @objc private func actionClearLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            clearAllAction?()
        }
    }
}

// MARK: - UICollectionViewDataSource

extension SelectedBallsView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return maxCount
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
                dashedBorder.opacity = 1
                CATransaction.commit()
                
                nameLabel.layer.borderColor = UIColor.clear.cgColor
                nameLabel.textColor = .tertiaryLabel
                nameLabel.text = "\(index)"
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
        }
    }
}
