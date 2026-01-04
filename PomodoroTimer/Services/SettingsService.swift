import SwiftData
import Foundation

protocol SettingsServiceProtocol {
    func getSettings() async throws -> UserSettings
    func updateSettings(_ settings: UserSettings) async throws
    
    var workDuration: TimeInterval { get }
    var breakDuration: TimeInterval { get }
    var longBreakDuration: TimeInterval { get }
    var sessionsBeforeLongBreak: Int { get }
}

class SettingsService: SettingsServiceProtocol {
    private let modelContext: ModelContext
    private var cachedSettings: UserSettings?
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func getSettings() async throws -> UserSettings {
        if let cached = cachedSettings {
            return cached
        }
        
        let descriptor = FetchDescriptor<UserSettings>()
        let settingsList = try modelContext.fetch(descriptor)
        
        if let settings = settingsList.first {
            self.cachedSettings = settings
            return settings
        } else {
            let defaultSettings = UserSettings()
            modelContext.insert(defaultSettings)
            try modelContext.save()
            self.cachedSettings = defaultSettings
            return defaultSettings
        }
    }
    
    func updateSettings(_ settings: UserSettings) async throws {
        // Ensure it's in context
        if settings.modelContext == nil {
            modelContext.insert(settings)
        }
        try modelContext.save()
        self.cachedSettings = settings
    }
    
    // Helper properties for synchronous access if settings are loaded
    // Note: This assumes settings are loaded at app launch or these return defaults
    var workDuration: TimeInterval {
        return cachedSettings?.workDuration ?? 1500
    }
    
    var breakDuration: TimeInterval {
        return cachedSettings?.breakDuration ?? 300
    }
    
    var longBreakDuration: TimeInterval {
        return cachedSettings?.longBreakDuration ?? 900
    }
    
    var sessionsBeforeLongBreak: Int {
        return cachedSettings?.sessionsBeforeLongBreak ?? 4
    }
}
