//
//  View.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/28.
//

import UIKit

extension UIScrollView {
    static func defaultScrollView() -> UIScrollView {
        let scrollView = UIScrollView(frame: UIScreen.main.bounds)
        scrollView.backgroundColor = .clear
        scrollView.clipsToBounds = true
        scrollView.delaysContentTouches = true
        scrollView.keyboardDismissMode = .onDrag
        scrollView.layoutMargins = .zero
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.automaticallyAdjustsScrollIndicatorInsets = false
        return scrollView
    }
}

extension UICollectionView {
    static func defaultCollectionView(layout: UICollectionViewLayout) -> UICollectionView {
        let collectionView = UICollectionView(frame: UIScreen.main.bounds, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isPrefetchingEnabled = false
        collectionView.delaysContentTouches = true
        collectionView.keyboardDismissMode = .onDrag
        collectionView.layoutMargins = .zero
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.automaticallyAdjustsScrollIndicatorInsets = false
        return collectionView
    }
}

extension UIColor {
    func image(_ size: CGSize = CGSize(width: 1, height: 1)) -> UIImage {
        return UIGraphicsImageRenderer(size: size).image { rendererContext in
            self.setFill()
            rendererContext.fill(CGRect(origin: .zero, size: size))
        }
    }
}
