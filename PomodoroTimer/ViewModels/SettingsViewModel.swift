import Foundation
import SwiftData
import SwiftUI

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var workDuration: Double = 25
    @Published var breakDuration: Double = 5
    @Published var longBreakDuration: Double = 15
    @Published var sessionsBeforeLongBreak: Int = 4
    @Published var soundEnabled: Bool = true
    @Published var soundType: SoundType = .bell
    @Published var hapticEnabled: Bool = true
    @Published var isDarkMode: Bool = false
    
    private let settingsService: SettingsServiceProtocol
    private let dataService: DataServiceProtocol? // Optional as it might not be passed in original init
    private var currentSettings: UserSettings?
    
    // 导出状态
    @Published var isExporting: Bool = false
    @Published var exportURL: URL?
    @Published var showShareSheet: Bool = false
    
    init(settingsService: SettingsServiceProtocol, dataService: DataServiceProtocol? = nil) {
        self.settingsService = settingsService
        self.dataService = dataService
        Task {
            await loadSettings()
        }
    }
    
    func loadSettings() async {
        do {
            let settings = try await settingsService.getSettings()
            self.currentSettings = settings
            self.workDuration = settings.workDuration / 60.0
            self.breakDuration = settings.breakDuration / 60.0
            self.longBreakDuration = settings.longBreakDuration / 60.0
            self.sessionsBeforeLongBreak = settings.sessionsBeforeLongBreak
            self.soundEnabled = settings.soundEnabled
            self.soundType = SoundType(rawValue: settings.soundType) ?? .bell
            self.hapticEnabled = settings.hapticEnabled
            self.isDarkMode = settings.theme == "dark"
        } catch {
            print("Failed to load settings: \(error)")
        }
    }
    
    func saveSettings() {
        guard let settings = currentSettings else { return }
        
        settings.workDuration = workDuration * 60
        settings.breakDuration = breakDuration * 60
        settings.longBreakDuration = longBreakDuration * 60
        settings.sessionsBeforeLongBreak = sessionsBeforeLongBreak
        settings.soundEnabled = soundEnabled
        settings.soundType = soundType.rawValue
        settings.hapticEnabled = hapticEnabled
        settings.theme = isDarkMode ? "dark" : "light"
        
        Task {
            try? await settingsService.updateSettings(settings)
        }
    }
    
    func exportData() {
        guard let dataService = dataService else { return }
        isExporting = true
        
        Task {
            do {
                let sessions = try await dataService.fetchAllSessions()
                if let url = ExportService.createCSVFile(from: sessions) {
                    DispatchQueue.main.async {
                        self.exportURL = url
                        self.showShareSheet = true
                        self.isExporting = false
                    }
                } else {
                    DispatchQueue.main.async {
                        self.isExporting = false
                    }
                }
            } catch {
                AppLogger.ui.error("Export failed: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.isExporting = false
                }
            }
        }
    }
}
