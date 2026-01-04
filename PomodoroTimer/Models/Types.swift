import Foundation

enum TimerState {
    case idle
    case running
    case paused
    case completed
}

enum TimerMode: String, CaseIterable, Identifiable {
    case work
    case shortBreak
    case longBreak
    
    var id: String { self.rawValue }
    
    var displayTitle: String {
        switch self {
        case .work: return "Work"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }
}

enum SoundType: String, CaseIterable, Identifiable {
    case bell
    case digital
    case bird
    
    var id: String { self.rawValue }
}

enum StatisticsPeriod {
    case day
    case week
    case month
}

struct StatisticsData {
    let totalSessions: Int
    let totalFocusTime: TimeInterval
    let averageSessionDuration: Double
    let streakDays: Int
    let dailyBreakdown: [ChartDataPoint]
    let categoryBreakdown: [CategoryChartDataPoint]
}

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
    let label: String
}

struct CategoryChartDataPoint: Identifiable {
    let id = UUID()
    let category: String
    let duration: TimeInterval
}
