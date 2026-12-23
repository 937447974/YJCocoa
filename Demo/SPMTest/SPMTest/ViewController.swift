//
//  ViewController.swift
//  spm
//
//  Created by 阳君 on 2026/12/23.
//

import UIKit
import YJCocoa

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Objective-C 接口
        let cache = YJNSCache<NSString, NSString>()
        cache.setObject("YJCocoa" as NSString, forKey: "name" as NSString)
        let cacheValue = cache.object(forKey: "name" as NSString) as String? ?? "nil"

        // Swift 接口
        let mutex = YJPthreadMutex()
        var lockedValue = 0
        mutex.lock {
            lockedValue = 42
        }

        let calendar = YJCalendar.current
        let dateText = "\(calendar.year)-\(calendar.month)-\(calendar.day) \(calendar.hour):\(calendar.minute):\(calendar.second)"
        let objcTestResult = Test.runTests()
        YJLogInfo("YJCocoa SPM demo: cache=\(cacheValue), lock=\(lockedValue), date=\(dateText)")

        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .body)
        label.text = [
            "YJCocoa SPM Demo",
            "YJNSCache(OC): \(cacheValue)",
            "YJPthreadMutex(Swift): \(lockedValue)",
            "YJCalendar(Swift): \(dateText)",
            "ObjC Test: \(objcTestResult)",
        ].joined(separator: "\n")
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
        ])
    }

}

