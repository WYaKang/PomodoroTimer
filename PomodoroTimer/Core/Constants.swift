import Foundation
import SwiftUI

/// 全局常量定义
struct Constants {
    /// 布局相关常量
    struct Layout {
        static let defaultPadding: CGFloat = 16.0
        static let cornerRadius: CGFloat = 12.0
        static let buttonHeight: CGFloat = 50.0
    }
    
    /// 默认设置
    struct Defaults {
        static let workDuration: TimeInterval = 25 * 60
        static let breakDuration: TimeInterval = 5 * 60
        static let longBreakDuration: TimeInterval = 15 * 60
    }
    
    /// 动画时长
    struct Animation {
        static let standard: Double = 0.3
    }
    
    /// 分类定义
    struct Categories {
        static let all = ["工作", "学习", "阅读", "运动", "冥想", "其他"]
        
        static func icon(for category: String?) -> String {
            switch category {
            case "工作": return "briefcase.fill"
            case "学习": return "book.fill"
            case "阅读": return "text.book.closed.fill"
            case "运动": return "figure.run"
            case "冥想": return "leaf.fill"
            default: return "tag.fill"
            }
        }
        
        static func color(for category: String?) -> Color {
            switch category {
            case "工作": return .blue
            case "学习": return .orange
            case "阅读": return .green
            case "运动": return .red
            case "冥想": return .purple
            default: return .gray
            }
        }
    }
}
