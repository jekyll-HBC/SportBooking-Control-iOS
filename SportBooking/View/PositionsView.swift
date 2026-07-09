//
//  PositionsView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit

class PositionsView: UIView {
    private lazy var segmentedControl: UISegmentedControl = {
        let segmentedControl = UISegmentedControl(items: positionSections.map { $0.title })
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.label], for: .normal)
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.systemGreen], for: .selected)
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(actionSelectSection), for: .valueChanged)
        return segmentedControl
    }()
    private lazy var collectionView: UICollectionView = {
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
    }()
    
    private var selectedSection: PositionSection?
    private var sectionSelectedIndexs: [Int] = []
    
    var positionSections: [PositionSection] = [] {
        didSet {
            segmentedControl.removeAllSegments()
            for section in positionSections.reversed() {
                segmentedControl.insertSegment(withTitle: section.title, at: 0, animated: false)
            }
            
            reset()
        }
    }
    var selectedItemAction: ((PositionItem) -> Void)?
    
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
    
    // MARK: - Actions
    
    @objc private func actionSelectSection() {
        let index = segmentedControl.selectedSegmentIndex
        selectSection(index)
    }
    
    func reset() {
        guard !positionSections.isEmpty else { return }
        sectionSelectedIndexs = Array(repeating: 0, count: positionSections.count)
        segmentedControl.selectedSegmentIndex = 0
        selectSection(0)
    }
    
    private func selectSection(_ index: Int) {
        guard index >= 0, index < positionSections.count else { return }
        selectedSection = positionSections[index]
        
        let itemIndex = sectionSelectedIndexs[index]
        
        collectionView.reloadData()
        collectionView.selectItem(at: IndexPath(item: itemIndex, section: 0), animated: true, scrollPosition: [])
        
        selectItem(itemIndex)
    }
    
    private func selectItem(_ index: Int) {
        if let items = selectedSection?.items {
            if let i = positionSections.firstIndex(where: { $0.title == selectedSection?.title }) {
                sectionSelectedIndexs[i] = index
            }
            
            selectedItemAction?(items[index])
        }
    }
}

extension PositionsView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if let items = selectedSection?.items {
            return items.count
        } else {
            return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SystemModeSecionItemCell", for: indexPath) as! SystemModeSecionItemCell
        cell.item = selectedSection!.items[indexPath.item]
        return cell
    }
}

extension PositionsView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectItem(indexPath.item)
    }
}

class SystemModeSecionItemCell: UICollectionViewCell {
    private lazy var nameLabel = makeNameLabel()
    
    var item: PositionItem! {
        didSet {
            nameLabel.text = item.name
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
