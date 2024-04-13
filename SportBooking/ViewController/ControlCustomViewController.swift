//
//  ControlCustomViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/28.
//

import UIKit
import JXSegmentedView

class ControlCustomViewController: UIViewController {
    
}

extension ControlCustomViewController: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return view
    }
}
