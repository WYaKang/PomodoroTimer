import Foundation

@MainActor
class StatisticsViewModel: ObservableObject {
    @Published var statistics: StatisticsData?
    @Published var selectedPeriod: StatisticsPeriod = .day
    
    private let dataService: DataServiceProtocol
    
    init(dataService: DataServiceProtocol) {
        self.dataService = dataService
    }
    
    func loadStatistics() {
        Task {
            do {
                let stats = try await dataService.getStatistics(for: selectedPeriod)
                self.statistics = stats
            } catch {
                print("Error loading stats: \(error)")
            }
        }
    }
}
