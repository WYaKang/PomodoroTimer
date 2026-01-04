import Foundation
import Combine
import SwiftUI

/// 计时器视图模型
/// 负责协调 TimerService, AudioService, HapticService 和 DataService
@MainActor
class TimerViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentTime: TimeInterval = 0
    @Published var timerMode: TimerMode = .work
    @Published var isRunning: Bool = false
    @Published var timerState: TimerState = .idle
    @Published var progress: Double = 0.0
    @Published var selectedCategory: String = "Work"
    @Published var completedWorkSessions: Int = 0
    
    // 错误处理
    @Published var errorMessage: String?
    @Published var showError: Bool = false
    
    // MARK: - Dependencies
    
    private let timerService: TimerServiceProtocol
    private let audioService: AudioServiceProtocol
    private let hapticService: HapticServiceProtocol
    private let settingsService: SettingsServiceProtocol
    private let dataService: DataServiceProtocol
    
    let availableCategories = ["Work", "Study", "Reading", "Exercise", "Coding", "Meeting"]
    
    private var cancellables = Set<AnyCancellable>()
    private var currentSessionStartTime: Date?
    
    // MARK: - Initialization
    
    init(timerService: TimerServiceProtocol,
         audioService: AudioServiceProtocol,
         hapticService: HapticServiceProtocol,
         settingsService: SettingsServiceProtocol,
         dataService: DataServiceProtocol) {
        self.timerService = timerService
        self.audioService = audioService
        self.hapticService = hapticService
        self.settingsService = settingsService
        self.dataService = dataService
        
        AppLogger.ui.info("TimerViewModel initialized")
        setupBindings()
        
        // Initialize with default duration
        resetTimer()
    }
    
    // MARK: - Private Setup
    
    private func setupBindings() {
        // 绑定 TimerService 的状态
        timerService.currentTimePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] time in
                self?.currentTime = time
                self?.updateProgress()
            }
            .store(in: &cancellables)
            
        timerService.isRunningPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: &$isRunning)
        
        timerService.timerStatePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.timerState = state
                if state == .completed {
                    self?.handleTimerCompleted()
                }
            }
            .store(in: &cancellables)
    }
    
    private func updateProgress() {
        var totalDuration: TimeInterval
        switch timerMode {
        case .work:
            totalDuration = settingsService.workDuration
        case .shortBreak:
            totalDuration = settingsService.breakDuration
        case .longBreak:
            totalDuration = settingsService.longBreakDuration
        }
        
        if totalDuration > 0 {
            // progress = 1.0 - (remaining / total)
            // 当 currentTime 为 0 时，progress 为 1.0
            progress = 1.0 - (currentTime / totalDuration)
        } else {
            progress = 0
        }
    }
    
    // MARK: - Public Methods
    
    func requestPermissions() {
        timerService.requestNotificationPermission()
    }
    
    func startTimer() {
        AppLogger.ui.info("User requested start timer")
        if timerState == .idle {
            requestPermissions() // Ensure we have permission
            var duration: TimeInterval
            switch timerMode {
            case .work:
                duration = settingsService.workDuration
            case .shortBreak:
                duration = settingsService.breakDuration
            case .longBreak:
                duration = settingsService.longBreakDuration
            }
            
            let icon = iconForCategory(selectedCategory)
            timerService.startTimer(duration: duration, mode: timerMode, category: selectedCategory, categoryIcon: icon)
            currentSessionStartTime = Date()
            hapticService.playImpact()
        } else {
            timerService.resumeTimer()
        }
    }
    
    func pauseTimer() {
        AppLogger.ui.info("User requested pause timer")
        timerService.pauseTimer()
        hapticService.playImpact()
    }
    
    func resetTimer() {
        AppLogger.ui.info("User requested reset timer")
        timerService.stopTimer()
        var duration: TimeInterval
        switch timerMode {
        case .work:
            duration = settingsService.workDuration
        case .shortBreak:
            duration = settingsService.breakDuration
        case .longBreak:
            duration = settingsService.longBreakDuration
        }
        currentTime = duration
        progress = 0
        hapticService.playNotification(type: .success)
    }
    
    func skipTimer() {
        AppLogger.ui.info("User requested skip timer")
        timerService.skipTimer()
        hapticService.playImpact()
    }
    
    func switchTimerMode() {
        if timerMode == .work {
            if completedWorkSessions >= settingsService.sessionsBeforeLongBreak {
                timerMode = .longBreak
                completedWorkSessions = 0 // Reset counter after long break triggers
            } else {
                timerMode = .shortBreak
            }
        } else {
            // After any break (short or long), go back to work
            timerMode = .work
        }
        AppLogger.ui.info("Switched mode to \(self.timerMode.rawValue)")
        resetTimer()
    }
    
    func timeString() -> String {
        let totalSeconds = Int(ceil(currentTime))
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - Helper Methods
    
    private func iconForCategory(_ category: String) -> String {
        switch category {
        case "Work": return "briefcase.fill"
        case "Study": return "book.fill"
        case "Reading": return "eyeglasses"
        case "Exercise": return "figure.walk"
        case "Coding": return "keyboard"
        case "Meeting": return "person.2.fill"
        default: return "tag.fill"
        }
    }
    
    // MARK: - Private Logic
    
    private func handleTimerCompleted() {
        AppLogger.ui.info("Handling timer completion")
        
        Task {
            // Play Sound & Haptic
            let settings = try? await settingsService.getSettings()
            if settings?.soundEnabled == true {
                if let type = SoundType(rawValue: settings?.soundType ?? "bell") {
                    audioService.playSound(type: type)
                }
            }
            if settings?.hapticEnabled == true {
                hapticService.playNotification(type: .success)
            }
            
            // Save Session if it was work mode
            if timerMode == .work {
                completedWorkSessions += 1
                await saveSession()
            }
            
            // Auto switch or wait for user? 
            // 简单的逻辑是自动切换，或者让用户点击。
            // 这里我们保持原有逻辑：完成后自动切换
            switchTimerMode()
        }
    }
    
    private func saveSession() async {
        guard let startTime = currentSessionStartTime else { return }
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        let session = PomodoroSession(
            startTime: startTime,
            endTime: endTime,
            duration: duration,
            mode: timerMode.rawValue,
            completed: true,
            category: selectedCategory
        )
        
        do {
            try await dataService.saveSession(session)
        } catch {
            AppLogger.ui.error("Failed to save session: \(error.localizedDescription)")
            self.errorMessage = "保存记录失败: \(error.localizedDescription)"
            self.showError = true
        }
    }
}
