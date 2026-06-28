// SportBooking/ViewController/ParamSheetViewController.swift

import UIKit
import SnapKit

/// Bottom-sheet presenting the 4 param cards so users can fine-tune values.
final class ParamSheetViewController: UIViewController {

    // MARK: - Properties

    private var items: [[String: AnyHashable]]
    private let onDone: ([[String: AnyHashable]]) -> Void

    // MARK: - Subviews

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.text = "精细调参"
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        return l
    }()
    private lazy var doneButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("完成", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        b.tintColor = .systemGreen
        b.addTarget(self, action: #selector(actionDone), for: .touchUpInside)
        return b
    }()
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: (UIScreen.main.bounds.width - 48) / 2, height: 140)
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemBackground
        cv.register(ControlItemCell.self, forCellWithReuseIdentifier: "ControlItemCell")
        cv.dataSource = self
        return cv
    }()

    // MARK: - Init

    init(items: [[String: AnyHashable]], onDone: @escaping ([[String: AnyHashable]]) -> Void) {
        self.items = items
        self.onDone = onDone
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(doneButton)
        view.addSubview(collectionView)

        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
        }
        doneButton.snp.makeConstraints { make in
            make.trailing.equalTo(-16)
            make.centerY.equalTo(titleLabel)
        }
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }

    // MARK: - Actions

    @objc private func actionDone() {
        onDone(items)
        dismiss(animated: true)
    }
}

// MARK: - UICollectionViewDataSource

extension ParamSheetViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ControlItemCell", for: indexPath) as! ControlItemCell
        cell.item = items[indexPath.item]
        cell.horizontalLayout = false
        cell.itemUpdatedBlock = { [weak self] updatedItem in
            self?.items[indexPath.item] = updatedItem
            let key = updatedItem["key"] as! String
            let value = updatedItem["value"] as! Int
            switch key {
            case "topRound":
                Control.topRound = UInt8(value)
                BluetoothManager.shared.send(message: Control.topRound(UInt8(value)))
            case "bottomRound":
                Control.bottomRound = UInt8(value)
                BluetoothManager.shared.send(message: Control.bottomRound(UInt8(value)))
            case "frequency":
                Control.frequency = UInt8(value)
                BluetoothManager.shared.send(message: Control.frequency(UInt8(value)))
            case "shortAngle":
                Control.shortAngle = UInt8(value)
                BluetoothManager.shared.send(message: Control.shortAngle(UInt8(value)))
            default:
                break
            }
        }
        return cell
    }
}
