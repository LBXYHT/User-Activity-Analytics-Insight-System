# FocusDesk

FocusDesk 是一款基于 macOS + SwiftUI 的任务管理应用，兼具笔记记录与智能统计分析功能。

## 主要功能

### 1. 任务管理 (Tasks)
- **创建任务**：点击 + 按钮或使用快捷键 `Cmd+N` 创建新任务
- **编辑任务**：点击任务进入编辑态，支持直接修改标题
- **完成任务**：点击圆形图标切换完成状态
- **删除任务**：右键点击任务，选择删除或使用快捷键 `Cmd+D`

### 2. 笔记管理 (Notes)
- **创建笔记**：在笔记列表页面点击 + 按钮创建新笔记
- **编辑笔记**：支持富文本编辑功能
- **删除笔记**：右键点击笔记进行删除
- **时间戳显示**：自动记录更新时间，当日显示时间，历史日期显示完整日期时间

### 3. 统计与洞察 (Stats)

#### 摘要卡片
- 已完成任务数
- 总任务数
- 任务完成率

#### 活动数据
- 最近 N 天创建的任务数
- 最近 N 天完成的任务数
- 最近 N 天编辑的笔记数

#### 智能洞察 (Insight)
基于你的活动数据，自动生成有价值的洞察：

| 洞察类型 | 说明 |
|---------|------|
| 活跃连续天数 | 追踪你持续活跃的天数 |
| 不活跃提醒 | 提醒你多久没有活动了 |
| 时间习惯 | 分析你偏好的工作时间段 |
| 最高效日 | 识别你生产力最高的日子 |
| 活动变化 | 对比近期与之前的活动差异 |
| 积压任务 | 提醒你未完成且积压的任务 |
| 多次编辑 | 提示你频繁编辑同一笔记 |
| 按时完成 | 肯定你按时完成的任务 |
| 平衡工作流 | 分析任务与笔记的平衡情况 |

### 4. 设置 (Settings)

#### 洞察显示模式
- **启用**：显示智能洞察
- **禁用**：隐藏洞察内容

#### 刷新模式
- **即时**：每次进入页面立即刷新
- **手动**：需要手动点击刷新按钮
- **每日**：每天自动刷新一次

#### 时间范围
- **7 天**：查看最近 7 天的数据
- **14 天**：查看最近 14 天的数据
- **30 天**：查看最近 30 天的数据

## 技术架构

### 架构模式
- **Clean Architecture**：清晰的分层结构
- **MVVM**：视图与业务逻辑分离

### 技术栈
- **UI 框架**：SwiftUI
- **数据持久化**：Core Data
- **目标平台**：macOS

### 核心模块

| 模块 | 职责 |
|-----|------|
| `Persistence` | Core Data 堆栈管理 |
| `TaskEntity` | 任务数据模型 |
| `NotesEntity` | 笔记数据模型 |
| `CoreDataActivityAggregator` | Core Data 数据聚合器 |
| `InsightEngine` | 洞察生成引擎 |
| `InsightBuilder` | 洞察构建器协议 |

### 设计模式
- **数据流水线**：Core Data 持久化事实 → ActivityAggregator 聚合 → InsightEngine 规则推导 → UI 展示
- **计算密集型**：时间窗口聚合+Insight规则评估，基于独立的异步任务和纯计算模块，保证UI稳定性和性能可控
- **时间窗口聚合**：时间范围裁剪+统一时间语义+按天归并
- **InsightEngine信息过滤**：优先级排序+语义去重+兜底策略

## 系统设计潜在问题

- **Fetch 成本**：Core Data 查询带来的 I/O 开销
- **内存占用**：大量历史数据可能导致内存压力
- **重复计算**：Insight 规则每次重新评估的计算开销
- **主线程压力**：数据聚合和规则推导对 UI 响应性的影响

## 项目结构

```
FocusDesk/
├── FocusDeskApp.swift          # 应用入口
├── Models/
│   ├── DomainModel/            # 纯 Swift 结构体
│   │   ├── DailyActivitySummary.swift
│   │   ├── StatsInsight.swift
│   │   └── TimeRange.swift
│   ├── PersistenceModel/       # Core Data 实体
│   │   └── TaskEntity+CoreDataClass.swift
│   └── Settings/               # 设置模型
│       ├── InsightDisplayMode.swift
│       ├── InsightRefreshMode.swift
│       └── InsightRangeMode.swift
├── Persistence/
│   └── Persistence.swift       # Core Data 堆栈
├── Views/
│   ├── RootView.swift          # 根视图
│   ├── Sidebar/                # 侧边栏
│   ├── Tasks/                  # 任务模块
│   ├── Notes/                  # 笔记模块
│   ├── Stats/                  # 统计模块
│   │   └── Insight/            # 洞察构建器
│   └── Settings/               # 设置模块
└── Tests/
    ├── AggregatorTests.swift
    └── InsightEngineTests.swift
```

## 许可证

MIT License
