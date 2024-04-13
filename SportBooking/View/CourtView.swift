//
//  CourtView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/3/1.
//

import UIKit

class CourtView: UIView {
    private lazy var collectionView = makeCollectionView()
    
    private var maxCount = 28
    
    var positions = [Int]() {
        didSet {
            collectionView.reloadData()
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
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        
        if traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            layer.borderColor = UIColor.label.cgColor
        }
    }
    
    private func setup() {
        backgroundColor = .clear
        layer.cornerRadius = 4
        layer.borderColor = UIColor.label.cgColor
        layer.borderWidth = 1
    }
    
    private func createUI() {
        addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    
    private func makeCollectionView() -> UICollectionView {
        let size = floor((UIScreen.main.bounds.width - 16) / 5)
        
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: size, height: size)
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.sectionInset = .zero
        
        let collectionView = UICollectionView.defaultCollectionView(layout: layout)
        collectionView.alwaysBounceVertical = false
        collectionView.alwaysBounceHorizontal = false
        collectionView.register(BallCell.self, forCellWithReuseIdentifier: "BallCell")
        collectionView.dataSource = self
        collectionView.delegate = self
        
        return collectionView
    }
}

// MARK: - UICollectionViewDataSource

extension CourtView: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BallCell", for: indexPath) as! BallCell
        var position = 0
        if indexPath.section == 0 {
            position = indexPath.item + 6
        } else {
            position = indexPath.item + 1
        }
        cell.index = position
        cell.count = countOfPosition(position)
        cell.isChecked = positions.contains(position)
        cell.isDisabled = false
        cell.longPressAction = { [weak self] index in
            self?.clearPositionBlock?(index)
        }
        return cell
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

// MARK: - UICollectionViewDelegate

extension CourtView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        var position = 0
        if indexPath.section == 0 {
            position = indexPath.item + 6
        } else {
            position = indexPath.item + 1
        }
        
        if positions.count == maxCount {
            HUD.show(status: .none, subtitle: "最多设置\(maxCount)个落点")
            return
        }
        positions.append(position)
        
        positionsUpdatedBlock?(positions)
    }
}

// MARK: - BallCell

class BallCell: UICollectionViewCell {
    private lazy var nameLabel = UILabel()
    private lazy var countLabel = UILabel()
    private lazy var imageView = UIImageView()
    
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
        }
    }
    var isChecked = false {
        didSet {
            nameLabel.backgroundColor = isChecked ? .systemGreen.withAlphaComponent(0.16) : .tertiaryLabel
            nameLabel.layer.borderColor = isChecked ? UIColor.systemGreen.cgColor : UIColor.clear.cgColor
            nameLabel.textColor = isChecked ? .systemGreen : .white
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
        
        nameLabel.backgroundColor = isChecked ? .systemGreen.withAlphaComponent(0.16) : .tertiaryLabel
        nameLabel.layer.cornerRadius = 20
        nameLabel.layer.masksToBounds = true
        nameLabel.layer.borderColor = isChecked ? UIColor.systemGreen.cgColor : UIColor.clear.cgColor
        nameLabel.layer.borderWidth = 2
        nameLabel.textColor = isChecked ? .systemGreen : .white
        nameLabel.font = .systemFont(ofSize: 16)
        nameLabel.textAlignment = .center
        nameLabel.isUserInteractionEnabled = true
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(actionLongPress))
        longPressGesture.minimumPressDuration = 0.5
        nameLabel.addGestureRecognizer(longPressGesture)
        contentView.addSubview(nameLabel)
        
        countLabel.backgroundColor = .systemBlue
        countLabel.layer.cornerRadius = 8
        countLabel.layer.masksToBounds = true
        countLabel.textColor = .white
        countLabel.font = .systemFont(ofSize: 12)
        countLabel.textAlignment = .center
        contentView.addSubview(countLabel)
        
        imageView.tintColor = .systemGreen
        imageView.image = UIImage(systemName: "tennisball")
        contentView.addSubview(imageView)
        
        nameLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(40)
            make.height.equalTo(40)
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
