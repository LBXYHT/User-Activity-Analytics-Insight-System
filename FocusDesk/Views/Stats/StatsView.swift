//
//  StatsView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/26.
//

import SwiftUI

struct StatsView: View {
    
    @Environment(\.managedObjectContext)
    private var viewContext
    
    // 需要从 “计算型状态” 走向 “缓存型状态”
    @AppStorage(
        InsightCacheStorage.cachedInsightsKey)
    private var cachedInsightsData: Data = Data()
    
    @State private var insights: [StatsInsight] = []
    
    // 持有刷新任务，方便取消
    @State private var loadTask: Task<Void, Never>?
    
    // 全局唯一属性配置 displaymode
    @AppStorage(
        InsightDisplayMode.storageKey)
    private var insightMode: InsightDisplayMode = InsightDisplayMode.defaultValue
    
    // 全局唯一属性配置 refreshfrequency
    @AppStorage(
        InsightRefreshMode.storageKey)
    private var refreshMode: InsightRefreshMode = InsightRefreshMode.defaultValue
    
    @AppStorage(
        InsightRangeMode.storageKey)
    private var rangeMode: InsightRangeMode = InsightRangeMode.defaultValue
    
    // 全局唯一 以 timestamp 形式保存上次刷新时间 直接保存在 appstorage里，无需存入 coredata 即可保证持久化
    // 原因：AppStorage 不支持 Date? 泛型组合的init
    @AppStorage(
        InsightRefreshStorage.lastRefreshDateKey)
    private var lastRefreshTimestamp: Double = 0
    
    private var calculator: StatsCalculator {
        StatsCalculator(context: viewContext, rangeMode: rangeMode)
    }
    
    
    // Swift UI 展示层，只负责订阅结果并展示
    var body: some View {
        
        ScrollView {
            
            VStack(alignment: .leading, spacing: 24) {
                
                // Summary 部分
                StatsSummarySection(
                    totalTasks: calculator.totalTasks(),
                    completedTasks: calculator.finishedTasks(),
                    completionRate: calculator.completionRate()
                )
                
                // Activity 部分
                StatsActivitySection(
                    tasksCreatedsd: calculator.tasksCreatedsd(),
                    tasksCompletedsd: calculator.tasksCompletedsd(),
                    notesEdittedsd: calculator.edittedNotessd(),
                    rangeMode: rangeMode
                )
                
                // Insight 部分
                if insightMode.isEnabled {
                    
                    StatsInsightSection(insights: insights)
                }
                    
                
            }
            .padding(24)
            .toolbar {
                // 只在手动刷新且开启 insight 时显示按钮
                if refreshMode == .manual && insightMode == .enabled {
                    
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            Task {
                                startLoadInsights()
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .help("Refresh Insights")
                    }
                }
            }
        }
        .navigationTitle("Stats")
        // 挂靠在最外层 view 上
        .task {
            // 先从缓存中恢复 insights 数据
            loadCachedInsights()
            
            // 通过判断逻辑建立幂等防护，保证不需要刷新时触发的 task 不会执行刷新逻辑
            if shouldRefreshInsights() {
                startLoadInsights()
            }
        }
    }
    
    // UI 更新安全
    // 分析：Stats/Insight 的刷新是一个 “有依赖，有取消需求，需要和 SwiftUI 状态安全交互的异步流程”
    // 使用 async/await，保证可读性，任务取消，错误处理，结构化并发
    // 不使用 基于队列调度任务的GCD，因为管理成本会急速上升
    @MainActor
    private func loadInsights() async {
        
        if Task.isCancelled { return }
        
        // 把加载的重活丢到后台 Task.detached
        // 在后台新开一个独立任务执行耗时工作，等它算完，把结果拿回来，再继续在当前（MainActor）里用。
        // 相当于创建了一个并发任务
        let summaries = await Task.detached(priority: .userInitiated) {
            let aggregator = CoreDataActivityAggregator(context: viewContext, rangeMode: rangeMode)
            return aggregator.last7DaysSummary()
        }.value
        
        if Task.isCancelled { return }
        
        let engine = insightEngine()
        let newInsights = engine.generateInsights(from: summaries)
        
        // 将新生成的 insights 写入缓存
        insights = newInsights
        if let data = try? JSONEncoder().encode(newInsights) {
            cachedInsightsData = data
        }
    }
    
    // 开始刷新任务，并取消旧任务
    private func startLoadInsights() {
        
        // 取消旧任务
        loadTask?.cancel()
        
        // 启动新任务
        loadTask = Task {
            await loadInsights()
            // 避免污染 loadInsights 逻辑，避免无法识别刷新是否属于 daily
            lastRefreshTimestamp = Date().timeIntervalSince1970
        }
    }
    
    // 是否刷新判断逻辑
    private func shouldRefreshInsights() -> Bool {
        
        guard insightMode.isEnabled else {
            return false
        }
        
        switch refreshMode {
        case .immediate:
            return true
            
        case .manual:
            return false
            
        case .daily:
            
            guard lastRefreshTimestamp != 0 else {
                return true
            }
            
            // 提取上次更新时间
            let lastRefreshDate = Date(timeIntervalSince1970: lastRefreshTimestamp)
            // 比较两天是否为同一天
            let isSameDay = Calendar.current.isDate(lastRefreshDate, inSameDayAs: Date())
            
            return !isSameDay
            
        }
        
    }
    
    // Data 到 insights 转换
    private func loadCachedInsights() {
        
        guard !cachedInsightsData.isEmpty else { return }
        
        do {
            // 尝试解码
            let decoded = try JSONDecoder().decode(
                [StatsInsight].self,
                from: cachedInsightsData
            )
            insights = decoded
        } catch {
            // 解码失败时，直接忽略缓存
            print("Failed to decode cached insights:", error)
        }
    }
    
}

struct StatsSummarySection: View {
    
    let totalTasks: Int
    let completedTasks: Int
    let completionRate: Double
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            Text("Summary")
                .font(.headline)
            
            HStack(spacing: 16) {
                
                // 基于卡片组件
                StatsCard(title: "Completed Tasks", value: "\(completedTasks)")
                StatsCard(title: "Total Tasks", value: "\(totalTasks)")
                StatsCard(title: "Completion Rate", value: "\(completionRate)%")
                
            }
        }
    }
}

struct StatsActivitySection: View {
    
    let tasksCreatedsd: Int
    let tasksCompletedsd: Int
    let notesEdittedsd: Int
    
    let rangeMode: InsightRangeMode
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            Text("Last \(rangeMode.rawValue) Days")
                .font(.headline)
            
            HStack(spacing: 16) {
                
                // 基于卡片组件
                StatsCard(title: "Tasks Created (\(rangeMode.rawValue)d)", value: "\(tasksCreatedsd)")
                StatsCard(title: "Tasks Completed (\(rangeMode.rawValue)d)", value: "\(tasksCompletedsd)")
                StatsCard(title: "Notes Editted (\(rangeMode.rawValue)d)", value: "\(notesEdittedsd)")
            }
        }
    }
}

struct StatsInsightSection: View {
    
    let insights: [StatsInsight]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text("Insight")
                .font(.headline)
            
            
            if insights.isEmpty {
                Text("Your activity insights will appear here.")
                    .foregroundColor(.secondary)
            } else {
                // 对 insights 数组里的每一个元素，用 id 作为稳定身份，生成一个对应的子 View
                // view里不能直接用 for 循环或 let
                ForEach(insights, id: \.id) { insight in
                    Text(insight.message)
                }
            }
        }
    }
}



struct StatsCard: View {
    
    let title: String
    let value: String
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            Text(value)
                .font(.largeTitle)
                .bold()
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(10)
        .frame(minWidth: 160, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(NSColor.controlBackgroundColor))
        )
    }
    
}

