//
//  PositionsView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit

class PositionsView: UIView {
    private lazy var segmentedControl = makeSegmentedControl()
    private lazy var collectionView = makeCollectionView()
    
    private let sections = [
        [
            "title": "新手",
            "items": [
                ["name": "正手", "positions": [8]],
                ["name": "反手", "positions": [7]],
                ["name": "正反手", "positions": [8, 7, 8, 7, 8, 7]]
            ],
            "topRound": 35, "bottomRound": 30, "frequency": 5, "shortAngle": 45
        ],
        [
            "title": "定点",
            "items": [
                ["name": "定点1", "positions": [1]],
                ["name": "定点2", "positions": [3]],
                ["name": "定点3", "positions": [5]],
                ["name": "定点4", "positions": [6]],
                ["name": "定点5", "positions": [8]],
                ["name": "定点6", "positions": [10]]
            ],
            "topRound": 45, "bottomRound": 45, "shortAngle": 30
        ],
        [
            "title": "水平",
            "items": [
                ["name": "水平1", "positions": [2, 4]],
                ["name": "水平2", "positions": [1, 3, 5, 3]],
                ["name": "水平3", "positions": [1, 5]],
                ["name": "水平4", "positions": [7, 9]],
                ["name": "水平5", "positions": [6, 8, 10, 8]],
                ["name": "水平6", "positions": [6, 10]]
            ],
            "topRound": 45, "bottomRound": 45, "shortAngle": 30
        ],
        [
            "title": "深浅",
            "items": [
                ["name": "深浅1", "positions": [1, 6]],
                ["name": "深浅2", "positions": [2, 7]],
                ["name": "深浅3", "positions": [3, 8]],
                ["name": "深浅4", "positions": [4, 9]],
                ["name": "深浅5", "positions": [5, 10]]
            ],
            "topRound": 45, "bottomRound": 45, "shortAngle": 30
        ],
        [
            "title": "交叉",
            "items": [
                ["name": "交叉1", "positions": [8, 1]],
                ["name": "交叉2", "positions": [8, 5]],
                ["name": "交叉3", "positions": [6, 3]],
                ["name": "交叉4", "positions": [10, 3]],
                ["name": "交叉5", "positions": [2, 9, 7, 4]],
                ["name": "交叉6", "positions": [1, 10, 6, 5]]
            ],
            "topRound": 45, "bottomRound": 45, "shortAngle": 30
        ],
        [
            "title": "高压",
            "items": [
                ["name": "高压1", "positions": [3]],
                ["name": "高压2", "positions": [1]],
                ["name": "高压3", "positions": [5]],
                ["name": "高压4", "positions": [1, 3, 5, 3]],
                ["name": "高压5", "positions": [2, 4]],
                ["name": "高压6", "positions": [1, 5]]
            ],
            "topRound": 45, "bottomRound": 45, "shortAngle": 60
        ],
        [
            "title": "截击",
            "items": [
                ["name": "截击1", "positions": [3]],
                ["name": "截击2", "positions": [1]],
                ["name": "截击3", "positions": [5]],
                ["name": "截击4", "positions": [1, 3, 5, 3]],
                ["name": "截击5", "positions": [1, 5, 2, 4]],
                ["name": "截击6", "positions": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]]
            ],
            "topRound": 60, "bottomRound": 60, "shortAngle": 20
        ],
    ]
    private var selectedSection = [String: Any]() {
        didSet {
            selectedSectionAction?(selectedSection)
        }
    }
    
    var selectedSectionAction: (([String: Any]) -> Void)?
    var selectedPositionsAction: (([Int]) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
        
        collectionView.selectItem(at: IndexPath(item: 0, section: 0), animated: true, scrollPosition: [])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        
        if superview != nil {
            selectedItems(0)
        }
    }
    
    private func setup() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 4
        
        selectedSection = sections[0]
    }
    
    private func createUI() {
        addSubview(segmentedControl)
        addSubview(collectionView)
        
        segmentedControl.snp.makeConstraints { make in
            make.leading.equalTo(4)
            make.trailing.equalTo(-4)
            make.top.equalTo(4)
        }
        
        let height = 12 + 80
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(segmentedControl.snp.bottom).offset(0)
            make.bottom.equalTo(0)
            make.height.equalTo(height)
        }
    }
    
    private func makeSegmentedControl() -> UISegmentedControl {
        let segmentedControl = UISegmentedControl(items: sections.map { $0["title"] as! String })
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.label], for: .normal)
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.systemGreen], for: .selected)
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(actionSelectType), for: .valueChanged)
        return segmentedControl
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
        
        collectionView.register(SystemModeSecionItemCell.self, forCellWithReuseIdentifier: "SystemModeSecionItemCell")
        collectionView.dataSource = self
        collectionView.delegate = self
        
        return collectionView
    }
    
    @objc private func actionSelectType() {
        let index = segmentedControl.selectedSegmentIndex
        selectedSection = sections[index]
        collectionView.reloadData()
        collectionView.selectItem(at: IndexPath(item: 0, section: 0), animated: true, scrollPosition: [])
        
        selectedItems(0)
    }
    
    private func selectedItems(_ index: Int) {
        let item = (selectedSection["items"] as! [[String: Any]])[index]
        if let items = item["positions"] as? [Int] {
            selectedPositionsAction?(items)
        }
    }
}

extension PositionsView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let items = selectedSection["items"] as! [[String: Any]]
        return items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SystemModeSecionItemCell", for: indexPath) as! SystemModeSecionItemCell
        cell.item = (selectedSection["items"] as! [[String: Any]])[indexPath.item]
        return cell
    }
}

extension PositionsView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedItems(indexPath.item)
    }
}

class SystemModeSecionItemCell: UICollectionViewCell {
    private lazy var nameLabel = makeNameLabel()
    
    var item: [String: Any]! {
        didSet {
            nameLabel.text = item["name"] as? String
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
