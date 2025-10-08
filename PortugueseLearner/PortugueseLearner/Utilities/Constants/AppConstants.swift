import Foundation
import SwiftUI

enum AppConstants {
    static let appName = "葡萄牙语学习"
    static let version = "1.0.0"
    
    enum Learning {
        static let dailyGoal = 10
        static let reviewInterval: TimeInterval = 24 * 60 * 60 // 24小时
    }
    
    enum Colors {
        static let primary = Color.blue
        static let secondary = Color.orange
        static let background = Color(.systemGray6)
    }
}
