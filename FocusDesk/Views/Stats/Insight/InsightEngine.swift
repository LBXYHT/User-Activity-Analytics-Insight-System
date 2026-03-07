//
//  InsightEngine.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/29.
//

import CoreData

struct insightEngine {
    
    // insight 规则引擎，根据规则 + 优先级进行 insight 生成
    // 只包含纯计算逻辑
    // 考虑优化方向：如果 insight 生成数量继续增大，应该考虑怎样的实现方式，是否需要把 insight 生成逻辑剥离出来统一放到新文件中，让 insightEngine 只负责组织，不负责生成
    
    // 时间窗口：最近 7 天 / 14 天 / 30 天
    
    func generateInsights(
        from summaries: [DailyActivitySummary]
    ) -> [StatsInsight] {
        
        let sorted = summaries.sorted { $0.date < $1.date }
        // var results: [StatsInsight] = []
        
        let builders: [InsightBuilder] = [
            activeStreakInsightBuilder(days: sorted),
            inActiveStreakInsightBuilder(days: sorted),
            timeOfDayHabitInsightBuilder(days: sorted),
            mostProductiveDayBuilder(days: sorted),
            activityChangeBuilder(days: sorted),
            backloggedTaskBuilder(days: sorted),
            multipleEditNotes(days: sorted),
            inTimeTasksInsight(days: sorted),
            balancedWorkflow(days: sorted)
        ]
        
        // 以上 builders 获取的是构造 insight 的对象，但不会自动执行计算、统计逻辑
        // 以下 compactMap 调用了 build()，自动把 nil 扔掉，解包非 nil，返回干净数组
        let results = builders.compactMap { $0.build() }
        
        // 应用 displayrule
        return buildFinalInsights(from: results)
    }
    
}

private extension insightEngine {
    
    // 应用 displayrule 进行优先级排序 + 语义去重 + 兜底策略
    func buildFinalInsights(
        from all: [StatsInsight]
    ) -> [StatsInsight] {
        
        // 由于所有 insight 都是在返回临时对象时进行有效性判定，所以列表中所有 insight 都是有效 insight
        // 按 level 进行分组
        let grouped = Dictionary(grouping: all) { $0.level }
        
        // 对每个分好组的 group 应用 displayrule
        let selected = grouped.flatMap { (level, insights) -> [StatsInsight] in
            guard let rule = displayRule[level] else { return [] }
            
            let sortedInsights = insights
                // 优先级排序 + 语义去重，注意这里不能用 $0 $1 是因为有显示参数的闭包中不能同时用匿名参数写法
                .sorted { a, b in
                    a.priority > b.priority
                }
                // 保留 topN 条
            
            // .prefix 返回的是 swift 为了性能优化设计的轻量视图 ArraySlice<StatsInsight>
            // ArraySlice<T> 作为 Array 的视图，无需拷贝，利用写时拷贝机制 性能 O(1)
            // 需要进行显式类型转换
            return Array(sortedInsights.prefix(rule.maxCount))
        }
        
        return selected.sorted { $0.priority > $1.priority }
        
    }
}

