import SwiftUI

struct ContentView: View {
    @ObservedObject var timerViewModel: TimerViewModel
    @ObservedObject var settingsViewModel: SettingsViewModel
    @ObservedObject var historyViewModel: HistoryViewModel
    @ObservedObject var statisticsViewModel: StatisticsViewModel
    
    var body: some View {
        TabView {
            NavigationView {
                TimerView(viewModel: timerViewModel)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            NavigationLink(destination: SettingsView(viewModel: settingsViewModel)) {
                                Image(systemName: "gear")
                            }
                        }
                    }
            }
            .tabItem {
                Label("Timer", systemImage: "timer")
            }
            
            NavigationView {
                HistoryView(viewModel: historyViewModel)
            }
            .tabItem {
                Label("History", systemImage: "clock.arrow.circlepath")
            }
            
            NavigationView {
                StatisticsView(viewModel: statisticsViewModel)
            }
            .tabItem {
                Label("Stats", systemImage: "chart.bar")
            }
        }
        .preferredColorScheme(settingsViewModel.isDarkMode ? .dark : .light)
    }
}
