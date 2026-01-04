# 番茄时钟 APP 优化计划 (Phase 2)

基于对当前代码的分析，我制定了以下优化计划，旨在完善番茄工作法的核心体验，并增强数据维度的丰富性。

## 1. 核心功能增强：长休息 (Long Break)
标准的番茄工作法包含"4个番茄钟后进行一次长休息"的规则。
- **数据模型 (`UserSettings`)**:
  - 新增 `longBreakDuration` (默认 15分钟)
  - 新增 `sessionsBeforeLongBreak` (默认 4次)
- **状态管理 (`Types.swift`)**:
  - `TimerMode` 枚举增加 `.longBreak` 类型
- **业务逻辑 (`TimerViewModel`)**:
  - 增加 `completedWorkSessions` 计数器
  - 优化 `switchTimerMode()` 逻辑：判断是否达到长休息触发条件
- **界面更新 (`SettingsView`)**:
  - 添加"长休息时长"和"长休息间隔"的设置项

## 2. 数据维度扩展：任务分类 (Categories)
让用户可以标记当前专注的内容（如"学习"、"工作"、"阅读"）。
- **业务逻辑 (`TimerViewModel`)**:
  - 新增 `selectedCategory` 属性
  - 保存会话时写入 `category` 字段
- **界面交互 (`TimerView`)**:
  - 在计时器下方添加分类选择器 (Menu 或 Picker)
  - 提供预设分类 (Work, Study, Exercise, Coding, Reading)

## 3. 交互体验优化：交互式通知
让用户在锁屏界面即可直接操作下一阶段。
- **通知服务 (`TimerService`)**:
  - 注册通知类别 (Categories)
  - 添加 "开始休息" 或 "开始专注" 的快捷操作按钮
  - (注：这将极大提升用户体验，无需打开APP即可流转状态)

## 4. 统计功能完善
- **图表优化**:
  - 修复 SwiftCharts 在 iOS 16 以下的兼容性处理（确保代码健壮性）
  - 尝试按"分类"显示简单的统计概览（如果数据量允许）

---

### 执行步骤
1. **更新数据模型与类型** (`Types.swift`, `UserSettings.swift`)
2. **实现长休息逻辑** (`TimerViewModel.swift`)
3. **实现分类选择功能** (`TimerView.swift`, `TimerViewModel.swift`)
4. **更新设置页面** (`SettingsView.swift`)
5. **集成交互式通知** (`TimerService.swift`)
6. **验证与测试**
