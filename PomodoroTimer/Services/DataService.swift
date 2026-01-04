import SwiftData
import Foundation

protocol DataServiceProtocol {
    /// 保存专注会话
    func saveSession(_ session: PomodoroSession) async throws
    /// 获取指定时间范围内的会话
    func fetchSessions(from startDate: Date, to endDate: Date) async throws -> [PomodoroSession]
    /// 获取所有会话
    func fetchAllSessions() async throws -> [PomodoroSession]
    /// 删除会话
    func deleteSession(_ session: PomodoroSession) async throws
    /// 获取统计数据
    func getStatistics(for period: StatisticsPeriod) async throws -> StatisticsData
}

/// 数据持久化服务
/// 负责所有 SwiftData 相关操作
class DataService: DataServiceProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        AppLogger.data.info("DataService initialized")
    }
    
    func saveSession(_ session: PomodoroSession) async throws {
        AppLogger.data.info("Saving session: \(session.id)")
        modelContext.insert(session)
        do {
            try modelContext.save()
            AppLogger.data.info("Session saved successfully")
        } catch {
            AppLogger.data.error("Failed to save session: \(error.localizedDescription)")
            throw AppError.saveFailed(error.localizedDescription)
        }
    }
    
    func fetchSessions(from startDate: Date, to endDate: Date) async throws -> [PomodoroSession] {
        AppLogger.data.info("Fetching sessions from \(startDate) to \(endDate)")
        
        // 使用 SwiftData Predicate 进行过滤
        let descriptor = FetchDescriptor<PomodoroSession>(
            predicate: #Predicate { session in
                session.startTime >= startDate && session.startTime <= endDate
            },
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        
        do {
            let sessions = try modelContext.fetch(descriptor)
            AppLogger.data.info("Fetched \(sessions.count) sessions")
            return sessions
        } catch {
            AppLogger.data.error("Failed to fetch sessions: \(error.localizedDescription)")
            throw AppError.dataLoadingFailed
        }
    }
    
    func fetchAllSessions() async throws -> [PomodoroSession] {
        AppLogger.data.info("Fetching all sessions")
        let descriptor = FetchDescriptor<PomodoroSession>(
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        do {
            let sessions = try modelContext.fetch(descriptor)
            return sessions
        } catch {
            AppLogger.data.error("Failed to fetch all sessions: \(error.localizedDescription)")
            throw AppError.dataLoadingFailed
        }
    }
    
    func deleteSession(_ session: PomodoroSession) async throws {
        AppLogger.data.info("Deleting session: \(session.id)")
        modelContext.delete(session)
        do {
            try modelContext.save()
        } catch {
            AppLogger.data.error("Failed to delete session: \(error.localizedDescription)")
            throw AppError.saveFailed("Delete failed: \(error.localizedDescription)")
        }
    }
    
    func getStatistics(for period: StatisticsPeriod) async throws -> StatisticsData {
        let now = Date()
        let startDate: Date
        let calendar = Calendar.current
        
        switch period {
        case .day:
            startDate = calendar.startOfDay(for: now)
        case .week:
            startDate = calendar.date(byAdding: .day, value: -7, to: now)!
        case .month:
            startDate = calendar.date(byAdding: .month, value: -1, to: now)!
        }
        
        let sessions = try await fetchSessions(from: startDate, to: now)
        
        let totalSessions = sessions.count
        let totalFocusTime = sessions.reduce(0) { $0 + $1.duration }
        let avgDuration = totalSessions > 0 ? totalFocusTime / Double(totalSessions) : 0
        
        // 计算每日/每小时分布
        let breakdown = calculateBreakdown(sessions: sessions, period: period)
        
        // 计算分类分布
        let categoryBreakdown = calculateCategoryBreakdown(sessions: sessions)
        
        // 简单计算连胜天数（这里简化处理，仅计算当前是否连续）
        // 实际连胜计算需要查询更多数据，这里暂且设为 0 或简单逻辑
        let streakDays = calculateStreak(sessions: sessions)
        
        return StatisticsData(
            totalSessions: totalSessions,
            totalFocusTime: totalFocusTime,
            averageSessionDuration: avgDuration,
            streakDays: streakDays,
            dailyBreakdown: breakdown,
            categoryBreakdown: categoryBreakdown
        )
    }
    
    private func calculateCategoryBreakdown(sessions: [PomodoroSession]) -> [CategoryChartDataPoint] {
        var categoryMap: [String: TimeInterval] = [:]
        
        for session in sessions {
            let category = session.category ?? "其他"
            categoryMap[category, default: 0] += session.duration
        }
        
        return categoryMap.map { category, duration in
            CategoryChartDataPoint(category: category, duration: duration)
        }.sorted { $0.duration > $1.duration }
    }
    
    private func calculateBreakdown(sessions: [PomodoroSession], period: StatisticsPeriod) -> [ChartDataPoint] {
        var points: [ChartDataPoint] = []
        let calendar = Calendar.current
        
        // Group by day or hour
        let grouped: [Date: TimeInterval] = sessions.reduce(into: [:]) { result, session in
            let components: DateComponents
            if period == .day {
                // 按小时分组
                components = calendar.dateComponents([.year, .month, .day, .hour], from: session.startTime)
            } else {
                // 按天分组
                components = calendar.dateComponents([.year, .month, .day], from: session.startTime)
            }
            if let date = calendar.date(from: components) {
                result[date, default: 0] += session.duration
            }
        }
        
        let sortedDates = grouped.keys.sorted()
        for date in sortedDates {
            let value = grouped[date]!
            let label: String
            if period == .day {
                let hour = calendar.component(.hour, from: date)
                label = String(format: "%02d:00", hour)
            } else {
                let day = calendar.component(.day, from: date)
                let month = calendar.component(.month, from: date)
                label = "\(month)/\(day)"
            }
            points.append(ChartDataPoint(date: date, value: value, label: label))
        }
        
        return points
    }
    
    private func calculateStreak(sessions: [PomodoroSession]) -> Int {
        // 简化的连胜计算逻辑
        guard !sessions.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // 获取所有有记录的日期（去重）
        let daysWithActivity = Set(sessions.map { calendar.startOfDay(for: $0.startTime) })
        
        var streak = 0
        var checkDate = today
        
        // 如果今天没有，检查昨天
        if !daysWithActivity.contains(today) {
            checkDate = calendar.date(byAdding: .day, value: -1, to: today)!
            if !daysWithActivity.contains(checkDate) {
                return 0
            }
        }
        
        // 向前回溯
        while daysWithActivity.contains(checkDate) {
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
        }
        
        return streak
    }
}
