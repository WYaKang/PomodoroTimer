import Foundation

/// 统一错误类型定义
enum AppError: LocalizedError, Equatable {
    case dataLoadingFailed
    case saveFailed(String)
    case invalidState
    case notificationPermissionDenied
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .dataLoadingFailed:
            return "无法加载数据，请稍后重试。"
        case .saveFailed(let reason):
            return "保存失败: \(reason)"
        case .invalidState:
            return "应用程序状态异常。"
        case .notificationPermissionDenied:
            return "通知权限被拒绝，请在设置中开启。"
        case .unknown(let message):
            return "未知错误: \(message)"
        }
    }
}
