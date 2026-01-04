import Foundation
import Combine
import UserNotifications
import UIKit

protocol TimerServiceProtocol {
    /// 当前剩余时间
    var currentTime: TimeInterval { get }
    /// 是否正在运行
    var isRunning: Bool { get }
    /// 计时器状态
    var timerState: TimerState { get }
    
    // Publishers
    var currentTimePublisher: Published<TimeInterval>.Publisher { get }
    var isRunningPublisher: Published<Bool>.Publisher { get }
    var timerStatePublisher: Published<TimerState>.Publisher { get }
    
    /// 开始计时
    func startTimer(duration: TimeInterval, mode: TimerMode, category: String, categoryIcon: String)
    /// 暂停计时
    func pauseTimer()
    /// 恢复计时
    func resumeTimer()
    /// 停止计时
    func stopTimer()
    /// 跳过当前计时
    func skipTimer()
    /// 请求通知权限
    func requestNotificationPermission()
}

/// 核心计时服务
/// 负责管理倒计时逻辑、后台状态处理和本地通知
class TimerService: NSObject, TimerServiceProtocol, ObservableObject, UNUserNotificationCenterDelegate {
    
    // MARK: - Properties
    
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var timerState: TimerState = .idle
    
    var currentTimePublisher: Published<TimeInterval>.Publisher { $currentTime }
    var isRunningPublisher: Published<Bool>.Publisher { $isRunning }
    var timerStatePublisher: Published<TimerState>.Publisher { $timerState }
    
    private var timer: Timer?
    /// 计时结束的目标时间点
    private var targetTime: Date?
    /// 暂停时的剩余时间
    private var remainingTimeWhenPaused: TimeInterval?
    /// 总时长（用于记录）
    private var totalDuration: TimeInterval = 0
    /// 当前模式
    private var currentMode: TimerMode = .work
    
    private let liveActivityManager: LiveActivityManagerProtocol
    
    // MARK: - Initialization
    
    init(liveActivityManager: LiveActivityManagerProtocol = LiveActivityManager()) {
        self.liveActivityManager = liveActivityManager
        super.init()
        AppLogger.timer.info("TimerService initialized")
        setupNotifications()
    }
    
    private func setupNotifications() {
        UNUserNotificationCenter.current().delegate = self
        
        let startBreakAction = UNNotificationAction(identifier: "START_BREAK", title: "开始休息", options: [.foreground])
        let startWorkAction = UNNotificationAction(identifier: "START_WORK", title: "开始专注", options: [.foreground])
        
        let workCategory = UNNotificationCategory(identifier: "WORK_COMPLETED", actions: [startBreakAction], intentIdentifiers: [], options: [])
        let breakCategory = UNNotificationCategory(identifier: "BREAK_COMPLETED", actions: [startWorkAction], intentIdentifiers: [], options: [])
        
        UNUserNotificationCenter.current().setNotificationCategories([workCategory, breakCategory])
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.actionIdentifier == "START_BREAK" {
            NotificationCenter.default.post(name: .startBreakAction, object: nil)
        } else if response.actionIdentifier == "START_WORK" {
            NotificationCenter.default.post(name: .startWorkAction, object: nil)
        }
        completionHandler()
    }
    
    // MARK: - Public Methods
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                AppLogger.timer.info("Notification permission granted")
            } else if let error = error {
                AppLogger.timer.error("Notification permission denied: \(error.localizedDescription)")
            }
        }
    }
    
    func startTimer(duration: TimeInterval, mode: TimerMode, category: String, categoryIcon: String) {
        AppLogger.timer.info("Starting timer with duration: \(duration)")
        
        self.currentMode = mode
        self.totalDuration = duration
        self.targetTime = Date().addingTimeInterval(duration)
        
        self.isRunning = true
        self.timerState = .running
        self.currentTime = duration
        
        scheduleNotification(at: self.targetTime!, mode: mode)
        startTicker()
        
        // Start Live Activity
        liveActivityManager.start(
            targetTime: self.targetTime!,
            totalDuration: duration,
            mode: mode.displayTitle,
            category: category,
            categoryIcon: categoryIcon
        )
    }
    
    func pauseTimer() {
        guard isRunning else { return }
        AppLogger.timer.info("Pausing timer")
        
        timer?.invalidate()
        timer = nil
        
        // 计算剩余时间并保存
        if let targetTime = targetTime {
            self.remainingTimeWhenPaused = max(0, targetTime.timeIntervalSinceNow)
        }
        
        self.isRunning = false
        self.timerState = .paused
        cancelNotification()
        
        // Update Live Activity
        if let targetTime = targetTime {
             liveActivityManager.update(targetTime: targetTime, totalDuration: totalDuration, isPaused: true)
        }
    }
    
    func resumeTimer() {
        guard let remaining = remainingTimeWhenPaused else { return }
        AppLogger.timer.info("Resuming timer with remaining: \(remaining)")
        
        // 根据剩余时间重新计算目标时间
        self.targetTime = Date().addingTimeInterval(remaining)
        self.remainingTimeWhenPaused = nil
        
        self.isRunning = true
        self.timerState = .running
        
        scheduleNotification(at: self.targetTime!, mode: self.currentMode)
        startTicker()
        
        // Update Live Activity
        liveActivityManager.update(targetTime: self.targetTime!, totalDuration: totalDuration, isPaused: false)
    }
    
    func stopTimer() {
        AppLogger.timer.info("Stopping timer")
        
        invalidateTimer()
        targetTime = nil
        remainingTimeWhenPaused = nil
        
        self.isRunning = false
        self.timerState = .idle
        self.currentTime = 0
        
        cancelNotification()
        
        // End Live Activity
        liveActivityManager.end(totalDuration: totalDuration)
    }
    
    func skipTimer() {
        AppLogger.timer.info("Skipping timer")
        stopTimer()
        NotificationCenter.default.post(name: .timerCompleted, object: nil)
    }
    
    // MARK: - Private Methods
    
    private func invalidateTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func startTicker() {
        invalidateTimer()
        // 使用 0.1s 精度更新 UI，保证平滑
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateTimer()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }
    
    private func updateTimer() {
        guard let targetTime = targetTime else { return }
        
        let remaining = targetTime.timeIntervalSinceNow
        
        if remaining <= 0 {
            completeTimer()
        } else {
            self.currentTime = remaining
        }
    }
    
    private func completeTimer() {
        AppLogger.timer.info("Timer completed")
        
        self.currentTime = 0
        self.timerState = .completed
        self.isRunning = false
        invalidateTimer()
        self.targetTime = nil
        
        NotificationCenter.default.post(name: .timerCompleted, object: nil)
        
        // End Live Activity
        liveActivityManager.end(totalDuration: totalDuration)
    }
    
    // MARK: - Notifications
    
    private func scheduleNotification(at date: Date, mode: TimerMode) {
        let content = UNMutableNotificationContent()
        
        if mode == .work {
            content.title = "专注完成！"
            content.body = "太棒了！休息一下吧。"
            content.categoryIdentifier = "WORK_COMPLETED"
        } else {
            content.title = "休息结束"
            content.body = "准备好开始新的专注了吗？"
            content.categoryIdentifier = "BREAK_COMPLETED"
        }
        
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        
        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        
        let request = UNNotificationRequest(identifier: "timer_end", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                AppLogger.timer.error("Failed to schedule notification: \(error.localizedDescription)")
            }
        }
    }
    
    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["timer_end"])
    }
}

extension Notification.Name {
    static let timerCompleted = Notification.Name("timerCompleted")
    static let startBreakAction = Notification.Name("startBreakAction")
    static let startWorkAction = Notification.Name("startWorkAction")
}