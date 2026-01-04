import Foundation
import OSLog

/// 统一日志管理工具
/// 使用 OSLog 提供高性能日志记录
struct AppLogger {
    /// 子系统标识符
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.pomodoro.timer"
    
    /// 核心日志
    static let core = Logger(subsystem: subsystem, category: "Core")
    /// UI 日志
    static let ui = Logger(subsystem: subsystem, category: "UI")
    /// 数据日志
    static let data = Logger(subsystem: subsystem, category: "Data")
    /// 计时器日志
    static let timer = Logger(subsystem: subsystem, category: "Timer")
    
    // 禁止实例化
    private init() {}
}
