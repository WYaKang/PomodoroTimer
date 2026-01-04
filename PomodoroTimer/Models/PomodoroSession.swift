import SwiftData
import Foundation

@Model
class PomodoroSession {
    @Attribute(.unique) var id: UUID
    var startTime: Date
    var endTime: Date
    var duration: TimeInterval
    var mode: String // "work" or "break"
    var completed: Bool
    var category: String?
    
    init(id: UUID = UUID(), 
         startTime: Date, 
         endTime: Date, 
         duration: TimeInterval, 
         mode: String, 
         completed: Bool,
         category: String? = nil) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.mode = mode
        self.completed = completed
        self.category = category
    }
}
