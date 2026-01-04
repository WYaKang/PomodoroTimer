import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: HistoryViewModel
    
    var body: some View {
        ZStack {
            if viewModel.recentSessions.isEmpty {
                emptyState
            } else {
                sessionList
            }
        }
        .navigationTitle("History")
        .onAppear {
            viewModel.fetchHistory()
        }
    }
    
    // MARK: - Subviews
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("暂无专注记录")
                .font(.title2)
                .foregroundColor(.gray)
            Text("完成一次专注即可在这里看到记录")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    private var sessionList: some View {
        List {
            ForEach(viewModel.recentSessions) { session in
                HistoryRow(session: session)
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
}

struct HistoryRow: View {
    let session: PomodoroSession
    
    var body: some View {
        HStack {
            // Icon
            Image(systemName: Constants.Categories.icon(for: session.category))
                .font(.title2)
                .foregroundColor(Constants.Categories.color(for: session.category))
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(session.category ?? "未分类")
                    .font(.headline)
                
                HStack {
                    Text(session.mode.capitalized)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(session.mode == "work" ? Color.green.opacity(0.2) : Color.blue.opacity(0.2))
                        .foregroundColor(session.mode == "work" ? .green : .blue)
                        .cornerRadius(4)
                    
                    Text(session.startTime, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatDuration(session.duration))
                    .font(.subheadline)
                    .monospacedDigit()
                    .fontWeight(.semibold)
                Text(session.startTime, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d min %02d sec", minutes, seconds)
    }
}

// Preview
struct HistoryView_Previews: PreviewProvider {
    static var previews: some View {
        // Preview placeholder
        Text("HistoryView Preview")
    }
}
