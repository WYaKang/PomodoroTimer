## 1. 架构设计

```mermaid
graph TD
    A[SwiftUI View Layer] --> B[ViewModel Layer]
    B --> C[Model Layer]
    C --> D[SwiftData Storage]
    B --> E[Combine Framework]
    E --> F[Timer Service]
    B --> G[Audio Service]
    B --> H[Haptic Service]

    subgraph "Presentation Layer"
        A
    end

    subgraph "Business Logic Layer"
        B
        E
        F
        G
        H
    end

    subgraph "Data Layer"
        C
        D
    end
```

## 2. 技术描述

- **前端框架**: SwiftUI (iOS 15.0+)
- **状态管理**: Combine Framework + ObservableObject
- **数据持久化**: SwiftData (替代Core Data)
- **音频播放**: AVFoundation
- **触觉反馈**: Core Haptics
- **架构模式**: MVVM + Protocol-Oriented Programming
- **依赖管理**: Swift Package Manager

## 3. 路由定义

| 路由 | 目的 |
|------|------|
| /timer | 计时器主页面，显示当前计时状态 |
| /settings | 设置页面，配置应用参数 |
| /history | 历史记录页面，显示统计数据 |
| /statistics | 详细统计页面，展示趋势分析 |

## 4. 核心协议定义

### 4.1 计时器服务协议
```swift
protocol TimerServiceProtocol {
    var currentTime: TimeInterval { get }
    var isRunning: Bool { get }
    var timerState: TimerState { get }
    
    func startTimer(duration: TimeInterval)
    func pauseTimer()
    func resumeTimer()
    func stopTimer()
    func skipTimer()
}

enum TimerState {
    case idle
    case running
    case paused
    case completed
}

enum TimerMode {
    case work
    case break
}
```

### 4.2 数据服务协议
```swift
protocol DataServiceProtocol {
    func saveSession(_ session: PomodoroSession) async throws
    func fetchSessions(from startDate: Date, to endDate: Date) async throws -> [PomodoroSession]
    func deleteSession(_ session: PomodoroSession) async throws
    func getStatistics(for period: StatisticsPeriod) async throws -> StatisticsData
}

struct PomodoroSession {
    let id: UUID
    let startTime: Date
    let endTime: Date
    let duration: TimeInterval
    let mode: TimerMode
    let completed: Bool
}
```

## 5. 模块架构图

```mermaid
graph TD
    A[TimerView] --> B[TimerViewModel]
    B --> C[TimerService]
    B --> D[SettingsService]
    
    E[SettingsView] --> F[SettingsViewModel]
    F --> D
    
    G[HistoryView] --> H[HistoryViewModel]
    H --> I[DataService]
    
    J[StatisticsView] --> K[StatisticsViewModel]
    K --> I
    
    C --> L[Combine Timer]
    D --> M[UserDefaults]
    I --> N[SwiftData]
    
    subgraph "View Layer"
        A
        E
        G
        J
    end
    
    subgraph "ViewModel Layer"
        B
        F
        H
        K
    end
    
    subgraph "Service Layer"
        C
        D
        I
    end
    
    subgraph "Data Storage"
        M
        N
    end
```

## 6. 数据模型

### 6.1 数据模型定义
```mermaid
erDiagram
    POMODORO_SESSION ||--o{ STATISTICS_DATA : contains
    USER_SETTINGS ||--o{ POMODORO_SESSION : influences
    
    POMODORO_SESSION {
        UUID id PK
        Date startTime
        Date endTime
        TimeInterval duration
        String mode
        Boolean completed
        String category
    }
    
    USER_SETTINGS {
        UUID id PK
        TimeInterval workDuration
        TimeInterval breakDuration
        Boolean soundEnabled
        String soundType
        Boolean hapticEnabled
        String theme
    }
    
    STATISTICS_DATA {
        UUID id PK
        Date date
        Integer totalSessions
        TimeInterval totalFocusTime
        Double averageSessionDuration
        Integer streakDays
    }
```

### 6.2 数据定义语言

**番茄钟会话表 (PomodoroSession)**
```swift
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
```

**用户设置表 (UserSettings)**
```swift
@Model
class UserSettings {
    @Attribute(.unique) var id: UUID
    var workDuration: TimeInterval // 默认25分钟
    var breakDuration: TimeInterval // 默认5分钟
    var soundEnabled: Bool
    var soundType: String
    var hapticEnabled: Bool
    var theme: String // "light" or "dark"
    
    init(id: UUID = UUID(),
         workDuration: TimeInterval = 1500, // 25分钟
         breakDuration: TimeInterval = 300, // 5分钟
         soundEnabled: Bool = true,
         soundType: String = "bell",
         hapticEnabled: Bool = true,
         theme: String = "light") {
        self.id = id
        self.workDuration = workDuration
        self.breakDuration = breakDuration
        self.soundEnabled = soundEnabled
        self.soundType = soundType
        self.hapticEnabled = hapticEnabled
        self.theme = theme
    }
}
```

## 7. 服务层实现

### 7.1 计时器服务
```swift
actor TimerService: TimerServiceProtocol {
    private var timer: Timer?
    private var currentTimerMode: TimerMode = .work
    private var timerEndTime: Date?
    
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var timerState: TimerState = .idle
    
    func startTimer(duration: TimeInterval) {
        timerEndTime = Date().addingTimeInterval(duration)
        isRunning = true
        timerState = .running
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                self.updateTimer()
            }
        }
    }
    
    private func updateTimer() {
        guard let endTime = timerEndTime else { return }
        
        let remainingTime = endTime.timeIntervalSinceNow
        if remainingTime <= 0 {
            currentTime = 0
            timerState = .completed
            stopTimer()
            NotificationCenter.default.post(name: .timerCompleted, object: nil)
        } else {
            currentTime = remainingTime
        }
    }
}
```

### 7.2 音频服务
```swift
protocol AudioServiceProtocol {
    func playSound(type: SoundType)
    func stopSound()
    func configureAudioSession()
}

class AudioService: AudioServiceProtocol {
    private var audioPlayer: AVAudioPlayer?
    
    func playSound(type: SoundType) {
        guard let soundURL = Bundle.main.url(forResource: type.rawValue, withExtension: "mp3") else { return }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.play()
        } catch {
            print("音频播放错误: \(error)")
        }
    }
}
```

## 8. ViewModel实现规范

### 8.1 TimerViewModel
```swift
@MainActor
class TimerViewModel: ObservableObject {
    @Published var currentTime: TimeInterval = 0
    @Published var timerMode: TimerMode = .work
    @Published var isRunning: Bool = false
    @Published var timerState: TimerState = .idle
    
    private let timerService: TimerServiceProtocol
    private let audioService: AudioServiceProtocol
    private let settingsService: SettingsServiceProtocol
    
    init(timerService: TimerServiceProtocol,
         audioService: AudioServiceProtocol,
         settingsService: SettingsServiceProtocol) {
        self.timerService = timerService
        self.audioService = audioService
        self.settingsService = settingsService
        
        setupBindings()
    }
    
    private func setupBindings() {
        timerService.$currentTime
            .receive(on: DispatchQueue.main)
            .assign(to: &$currentTime)
        
        timerService.$isRunning
            .receive(on: DispatchQueue.main)
            .assign(to: &$isRunning)
        
        timerService.$timerState
            .receive(on: DispatchQueue.main)
            .assign(to: &$timerState)
    }
    
    func startTimer() {
        let duration = timerMode == .work ? settingsService.workDuration : settingsService.breakDuration
        timerService.startTimer(duration: duration)
    }
}
```