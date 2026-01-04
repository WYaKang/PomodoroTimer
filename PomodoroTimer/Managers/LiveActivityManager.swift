import Foundation
import ActivityKit

protocol LiveActivityManagerProtocol {
    func start(targetTime: Date, totalDuration: TimeInterval, mode: String, category: String, categoryIcon: String)
    func update(targetTime: Date, totalDuration: TimeInterval, isPaused: Bool)
    func end(totalDuration: TimeInterval)
}

class LiveActivityManager: LiveActivityManagerProtocol {
    
    private var currentActivity: Activity<PomodoroAttributes>?
    
    init() {
        AppLogger.core.info("LiveActivityManager initialized")
    }
    
    func start(targetTime: Date, totalDuration: TimeInterval, mode: String, category: String, categoryIcon: String) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        
        let attributes = PomodoroAttributes(
            timerMode: mode,
            categoryName: category,
            categoryIcon: categoryIcon
        )
        
        let contentState = PomodoroAttributes.ContentState(
            targetTime: targetTime,
            startTime: Date(),
            totalDuration: totalDuration,
            isPaused: false
        )
        
        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: .init(state: contentState, staleDate: nil)
            )
            AppLogger.core.info("Live Activity started: \(self.currentActivity?.id ?? "")")
        } catch {
            AppLogger.core.error("Failed to start Live Activity: \(error.localizedDescription)")
        }
    }
    
    func update(targetTime: Date, totalDuration: TimeInterval, isPaused: Bool) {
        Task {
            guard let activity = currentActivity else { return }
            
            let contentState = PomodoroAttributes.ContentState(
                targetTime: targetTime,
                startTime: Date(), // 这里可以根据需求传递真实的 startTime，目前保持简单
                totalDuration: totalDuration,
                isPaused: isPaused
            )
            
            await activity.update(.init(state: contentState, staleDate: nil))
            AppLogger.core.info("Live Activity updated: paused=\(isPaused)")
        }
    }
    
    func end(totalDuration: TimeInterval) {
        Task {
            guard let activity = currentActivity else { return }
            
            let contentState = PomodoroAttributes.ContentState(
                targetTime: Date(),
                startTime: Date(),
                totalDuration: totalDuration,
                isPaused: false
            )
            
            await activity.end(.init(state: contentState, staleDate: nil), dismissalPolicy: .immediate)
            currentActivity = nil
            AppLogger.core.info("Live Activity ended")
        }
    }
}
