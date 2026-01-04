import SwiftData
import Foundation

@Model
class UserSettings {
    @Attribute(.unique) var id: UUID
    var workDuration: TimeInterval // 默认25分钟
    var breakDuration: TimeInterval // 默认5分钟
    var longBreakDuration: TimeInterval // 默认15分钟
    var sessionsBeforeLongBreak: Int // 默认4次
    var soundEnabled: Bool
    var soundType: String
    var hapticEnabled: Bool
    var theme: String // "light" or "dark"
    
    init(id: UUID = UUID(),
         workDuration: TimeInterval = 1500, // 25分钟
         breakDuration: TimeInterval = 300, // 5分钟
         longBreakDuration: TimeInterval = 900, // 15分钟
         sessionsBeforeLongBreak: Int = 4,
         soundEnabled: Bool = true,
         soundType: String = "bell",
         hapticEnabled: Bool = true,
         theme: String = "light") {
        self.id = id
        self.workDuration = workDuration
        self.breakDuration = breakDuration
        self.longBreakDuration = longBreakDuration
        self.sessionsBeforeLongBreak = sessionsBeforeLongBreak
        self.soundEnabled = soundEnabled
        self.soundType = soundType
        self.hapticEnabled = hapticEnabled
        self.theme = theme
    }
}
