//
//  ActionsView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/23.
//

import UIKit

class ActionsView: UIView {
    private lazy var collectionView = makeCollectionView()
        
    var actions = [LevelAction]() {
        didSet {
            let rows = ceil(Float(actions.count) / 3)
            let height = (rows + 1) * 4 + rows * 40
            collectionView.snp.updateConstraints { make in
                make.height.equalTo(height)
            }
            collectionView.setNeedsLayout()
            collectionView.layoutIfNeeded()
            
            collectionView.reloadData()
            
            collectionView.selectItem(at: IndexPath(item: 0, section: 0), animated: false, scrollPosition: [])
        }
    }
    var selectedActionBlock: ((LevelAction) -> Void)?
    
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
    }
    
    private func createUI() {
        addSubview(collectionView)
        
        let rows = 1
        let height = (rows + 1) * 4 + rows * 40
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(0)
            make.bottom.equalTo(0)
            make.height.equalTo(height)
        }
    }
    
    private func makeCollectionView() -> UICollectionView {
        let width = floor((UIScreen.main.bounds.width - 16 - 16) / 3)
        
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: width, height: 40)
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 4
        layout.minimumInteritemSpacing = 4
        layout.sectionInset = UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        
        let collectionView = UICollectionView.defaultCollectionView(layout: layout)
        collectionView.alwaysBounceVertical = false
        collectionView.alwaysBounceHorizontal = false
        collectionView.register(ActionCell.self, forCellWithReuseIdentifier: "ActionCell")
        collectionView.dataSource = self
        collectionView.delegate = self
        
        return collectionView
    }
    
    func selectAction(atIndex index: Int) {
        collectionView.selectItem(at: IndexPath(item: index, section: 0), animated: false, scrollPosition: [])
    }
}

extension ActionsView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return actions.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ActionCell", for: indexPath) as! ActionCell
        cell.action = actions[indexPath.item]
        return cell
    }
}

extension ActionsView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedActionBlock?(actions[indexPath.item])
    }
}

class ActionCell: UICollectionViewCell {
    private lazy var nameLabel = makeNameLabel()
    
    var action: LevelAction! {
        didSet {
            nameLabel.text = action.name
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layer.cornerRadius = 4
        backgroundColor = isSelected ? .systemGreen : .tertiaryLabel
        
        contentView.addSubview(nameLabel)
        
        nameLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(4)
            make.trailing.lessThanOrEqualTo(-4)
            make.center.equalToSuperview()
        }
    }
    
    override var isSelected: Bool {
        didSet {
            backgroundColor = isSelected ? .systemGreen : .tertiaryLabel
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func makeNameLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .medium)
        return label
    }
}
