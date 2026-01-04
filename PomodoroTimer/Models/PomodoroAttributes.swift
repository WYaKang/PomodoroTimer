import Foundation
import ActivityKit

struct PomodoroAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // 动态状态
        var targetTime: Date
        var startTime: Date
        var totalDuration: TimeInterval
        var isPaused: Bool
    }

    // 静态数据
    var timerMode: String
    var categoryName: String
    var categoryIcon: String
}
