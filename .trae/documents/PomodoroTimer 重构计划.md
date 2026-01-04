# PomodoroTimer 重构计划

本计划旨在基于现有项目结构，结合《SwiftUI 开发规范文档》，对 PomodoroTimer 进行全面重构，以提升代码质量、架构稳健性和用户体验。

## 1. 架构与基础设施升级

### 1.1 目录结构调整
- 保持现有的 `Models`, `Views`, `ViewModels`, `Services` 分层。
- 新增 `Core` 目录，存放通用基础设施：
  - `Logger.swift`: 基于 OSLog 的日志系统封装。
  - `AppError.swift`: 统一错误类型定义。
  - `Constants.swift`: 全局常量（布局尺寸、默认值）。
- 新增 `Extensions` 目录，存放 Swift 扩展（如 `Date+Extensions`, `TimeInterval+Extensions`）。

### 1.2 依赖注入与环境
- 优化 `DependencyManager`，确保其作为单一事实来源（Single Source of Truth）。
- 确保所有 Service 通过 Protocol 定义，便于测试和解耦。

### 1.3 日志与错误处理
- 引入分级日志系统，在关键路径（如 Timer 状态变更、数据库操作）添加日志。
- 实现全局错误处理机制，ViewModel 捕获错误并暴露给 View 显示。

## 2. 核心功能重构

### 2.1 TimerService 重构 (核心)
- **问题**: 当前依赖 `Timer.scheduledTimer`，App 进入后台可能导致计时暂停或不准。
- **方案**:
  - 改用“目标时间”机制：`endTime = now + duration`。
  - 计时器 Tick 仅用于刷新 UI，剩余时间通过 `endTime - now` 实时计算。
  - 处理 `ScenePhase` 变化，确保 App 从后台返回时 UI 状态正确同步。
  - 完善通知逻辑，确保后台结束时发送本地通知。

### 2.2 DataService 优化
- 优化 `fetchSessions`，尝试使用 SwiftData 的 `#Predicate` 进行数据库层面过滤，而非内存过滤。
- 确保所有数据库操作在后台线程执行（SwiftData Actor 模型）。

## 3. UI/UX 重构

### 3.1 TimerView 现代化
- 拆分视图：将 TimerDisplay, Controls, ModePicker 拆分为独立的子视图。
- 响应式布局：移除硬编码的 `frame(width: 80)`，改用 `GeometryReader` 或相对布局。
- 动画优化：为进度条和按钮添加平滑动画。

### 3.2 HistoryView & StatisticsView
- 添加“空状态”视图（Empty State）。
- 优化列表项设计，提升信息层级。
- 统计图表组件化，支持按周/月切换。

### 3.3 规范遵循
- 检查所有 View，确保没有直接的业务逻辑，全部下沉到 ViewModel。
- 检查所有硬编码字符串，建议后续迁移到 String Catalog（本次先提取为常量）。
- 补充 SwiftUI Preview，方便开发调试。

## 4. 执行步骤

1.  **基础设施搭建**: 创建 Logger, AppError, Constants。
2.  **服务层重构**: 重写 `TimerService`，优化 `DataService`。
3.  **ViewModel 层适配**: 更新 ViewModel 以适配新的 Service 接口，添加错误处理。
4.  **UI 层重构**: 依次重构 TimerView, HistoryView, SettingsView。
5.  **验证与测试**: 运行测试，验证后台计时准确性。

## 5. 关键代码示例 (预览)

```swift
// Logger 示例
import OSLog
let logger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: "Timer")

// TimerService 计算逻辑
func updateTimer() {
    guard isRunning, let endTime = endTime else { return }
    let remaining = endTime.timeIntervalSinceNow
    if remaining <= 0 {
        completeTimer()
    } else {
        currentTime = remaining
    }
}
```
