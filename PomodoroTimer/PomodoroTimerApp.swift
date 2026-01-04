import SwiftUI
import SwiftData

@main
struct PomodoroTimerApp: App {
    @StateObject private var dependencies = DependencyManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                timerViewModel: dependencies.timerViewModel,
                settingsViewModel: dependencies.settingsViewModel,
                historyViewModel: dependencies.historyViewModel,
                statisticsViewModel: dependencies.statisticsViewModel
            )
        }
        .modelContainer(dependencies.container)
    }
}
