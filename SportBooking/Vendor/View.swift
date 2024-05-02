//
//  View.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/28.
//

import UIKit
import Nuke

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

extension UIView {
    func findViewController() -> UIViewController? {
        if let nextResponder = next as? UIViewController {
            return nextResponder
        } else if let nextResponder = next as? UIView {
            return nextResponder.findViewController()
        } else {
            return nil
        }
    }
}

extension UIImageView {
    func cloudSetImage(withURLString URLString: String?, mode: UIView.ContentMode, placeholderImage: UIImage? = UIImage(named: "SBImgPlaceholder"), errorImage: UIImage? = UIImage(named: "SBImgError")) {
        contentMode = .center
        backgroundColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 0.25)
        image = placeholderImage
        
        if let URLString {
            if let cachedImage = ImagePipeline.shared.cache.cachedImage(for: URLString) {
                contentMode = mode
                backgroundColor = .clear
                image = cachedImage.image
            } else {
                Endpoint.getTempFileURL(fileList: [URLString]) { files, error in
                    if error == nil {
                        if let url = URL(string: files!.first!.tempFileURL) {
                            let request = ImageRequest(url: url, userInfo: [.imageIdKey: URLString])
                            Nuke.loadImage(with: request, into: self) { result in
                                switch result {
                                case .success(let value):
                                    self.contentMode = mode
                                    self.backgroundColor = .clear
                                    self.image = value.image
                                case .failure:
                                    if errorImage != nil {
                                        self.contentMode = .center
                                        self.backgroundColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 0.25)
                                        self.image = errorImage
                                    }
                                }
                            }
                        } else {
                            if errorImage != nil {
                                self.contentMode = .center
                                self.backgroundColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 0.25)
                                self.image = errorImage
                            }
                        }
                    } else {
                        if errorImage != nil {
                            self.contentMode = .center
                            self.backgroundColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 0.25)
                            self.image = errorImage
                        }
                    }
                }
            }
        } else {
            if errorImage != nil {
                contentMode = .center
                backgroundColor = UIColor(red: 153 / 255, green: 153 / 255, blue: 153 / 255, alpha: 0.25)
                image = errorImage
            }
        }
    }
}

extension UIImage {
    func sb_resize(targetSize: CGSize) -> UIImage {
        let scale = UIScreen.main.scale
        let newSize = CGSize(width: targetSize.width * scale, height: targetSize.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let image = renderer.image { (context) in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return image
    }
}
