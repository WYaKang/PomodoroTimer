import SwiftUI
import Charts

struct StatisticsView: View {
    @ObservedObject var viewModel: StatisticsViewModel
    
    var body: some View {
        VStack {
            Picker("Period", selection: $viewModel.selectedPeriod) {
                Text("Day").tag(StatisticsPeriod.day)
                Text("Week").tag(StatisticsPeriod.week)
                Text("Month").tag(StatisticsPeriod.month)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            .onChange(of: viewModel.selectedPeriod) { _ in
                viewModel.loadStatistics()
            }
            
            if let stats = viewModel.statistics {
                List {
                    Section(header: Text("Summary")) {
                        StatRow(title: "Total Sessions", value: "\(stats.totalSessions)")
                        StatRow(title: "Total Focus Time", value: formatDuration(stats.totalFocusTime))
                        StatRow(title: "Avg Session", value: formatDuration(stats.averageSessionDuration))
                    }
                    
                    if #available(iOS 16.0, *) {
                        Section(header: Text("Trend")) {
                            Chart(stats.dailyBreakdown) { point in
                                BarMark(
                                    x: .value("Date", point.label),
                                    y: .value("Duration", point.value / 60) // Minutes
                                )
                                .foregroundStyle(Color.green)
                            }
                            .frame(height: 200)
                            .padding(.vertical)
                        }
                        
                        Section(header: Text("Distribution")) {
                            if stats.categoryBreakdown.isEmpty {
                                Text("No data available")
                                    .foregroundColor(.secondary)
                            } else {
                                Chart(stats.categoryBreakdown) { point in
                                    SectorMark(
                                        angle: .value("Duration", point.duration),
                                        innerRadius: .ratio(0.5),
                                        angularInset: 1.5
                                    )
                                    .cornerRadius(5)
                                    .foregroundStyle(by: .value("Category", point.category))
                                }
                                .frame(height: 200)
                                .padding(.vertical)
                                .chartLegend(position: .trailing)
                            }
                        }
                    }
                }
            } else {
                ProgressView()
            }
        }
        .navigationTitle("Statistics")
        .onAppear {
            viewModel.loadStatistics()
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        return "\(minutes) min"
    }
}

struct StatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}
