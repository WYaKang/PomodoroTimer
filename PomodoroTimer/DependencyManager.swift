import SwiftUI
import SwiftData

@MainActor
class DependencyManager: ObservableObject {
    let container: ModelContainer
    
    let timerViewModel: TimerViewModel
    let settingsViewModel: SettingsViewModel
    let historyViewModel: HistoryViewModel
    let statisticsViewModel: StatisticsViewModel
    
    init() {
        do {
            let schema = Schema([
                PomodoroSession.self,
                UserSettings.self
            ])
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            let modelContext = container.mainContext
            
            let audioService = AudioService()
            let hapticService = HapticService()
            let timerService = TimerService()
            let dataService = DataService(modelContext: modelContext)
            let settingsService = SettingsService(modelContext: modelContext)
            
            self.settingsViewModel = SettingsViewModel(
                settingsService: settingsService,
                dataService: dataService
            )
            self.timerViewModel = TimerViewModel(
                timerService: timerService,
                audioService: audioService,
                hapticService: hapticService,
                settingsService: settingsService,
                dataService: dataService
            )
            self.historyViewModel = HistoryViewModel(dataService: dataService)
            self.statisticsViewModel = StatisticsViewModel(dataService: dataService)
            
        } catch {
            fatalError("Failed to configure SwiftData container: \(error)")
        }
    }
}
