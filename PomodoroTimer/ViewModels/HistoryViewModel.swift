import Foundation
import SwiftData

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var recentSessions: [PomodoroSession] = []
    
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol) {
        self.dataService = dataService
    }
    
    func fetchHistory() {
        Task {
            do {
                // Fetch last 30 days for now
                let endDate = Date()
                let startDate = Calendar.current.date(byAdding: .day, value: -30, to: endDate)!
                let sessions = try await dataService.fetchSessions(from: startDate, to: endDate)
                self.recentSessions = sessions
            } catch {
                print("Error fetching history: \(error)")
            }
        }
    }
}
