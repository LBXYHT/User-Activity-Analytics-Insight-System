//
//  InsightEngine.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/29.
//

import CoreData

struct insightEngine {
    
    // 时间窗口：最近 7 天
    // 从 今天开始向前
    // 连续 isActive == true
    // N ≥ 3 才生成 Insight
    
    func generateInsights(
        from summaries: [DailyActivitySummary]
    ) -> [StatsInsight] {
        
        let sorted = summaries.sorted { $0.date < $1.date }
        var results: [StatsInsight] = []
        
        // priority 1，activeStreakEngine 统计活跃天数
        if let streak = activeStreakInsight(from: sorted) {
            results.append(streak)
        }
        
        // priority 1(alternative), inActiveStreakEngine 统计非活跃天数
        if let streak2 = inActiveStreakInsight(from: sorted) {
            results.append(streak2)
        }
        
        // priority 2，timeOfDayHabitInsight 统计活跃时间段
        if let habit = timeOfDayHabitInsight(from: sorted) {
            results.append(habit)
        }
        
        // priority 3，mostProductiveDay 观察一周内哪一天最活跃
        if let theday = mostProductiveDay(from: sorted) {
            results.append(theday)
        }
        
        // priority 4，
        if results.count < 3, let change = activityChange(from: sorted) {
            results.append(change)
        }
        
        return results
    }
    
}

private extension insightEngine {
    
    // 计算连续活跃天数
    func activeStreakInsight(
        from days: [DailyActivitySummary]
    ) -> StatsInsight? {
        
        // 从今天开始计算
        var streak = 0
        
        // 降序（从后往前）遍历每一天，根据每天活跃情况更新持续时间
        for day in days.reversed() {
            
            if day.isActive {
                streak += 1
            } else {
                break
            }
            
        }
        
        // 只在持续时间大于等于 3天时才使当前 Insight 结果有效
        guard streak >= 3 else {
            return nil
        }
        
        return StatsInsight(
            message: "You've been active for \(streak) days in a row.",
            level: .positive,
            priority: 10)
    }
    
    // 统计活跃时间区间
    func timeOfDayHabitInsight(
        from days: [DailyActivitySummary]
    ) -> StatsInsight? {
        
        // 定义时间段计数存储
        var bucketTotals: [TimeRange: Int] = [:]
        var totalEdits = 0
        
        // 遍历每一天，把每天各时间段的编辑次数累加到一个总表里，同时统计所有编辑的总次数
        for day in days {
            for (range, count) in day.editTimeBuckets {
                
                bucketTotals[range, default: 0] += count
                totalEdits += count
                
            }
        }
        
        // 保证不活跃时不进行最后统计
        guard totalEdits > 0,
              let (range, maxCount) = bucketTotals.max(by: { $0.value < $1.value }),
              Double(maxCount) / Double(totalEdits) >= 0.6
        else {
            return nil
        }
        
        return StatsInsight(
            message: "You usually edit notes in the \(range.rawValue)",
            level: .info,
            priority: 8)
        
    }
    
    // 观察一周内哪一天最活跃
    func mostProductiveDay(
        from days: [DailyActivitySummary]
    ) -> StatsInsight? {
        
        guard !days.isEmpty else {
            return nil
        }
        
        var weekdayTotals: [Int:Int] = [:]
        let calendar = Calendar.current
        // 遍历每一天的 summary 找 count 最多的那一天
        for day in days {
            let weekday = calendar.component(.weekday, from: day.date)
            weekdayTotals[weekday, default: 0] += day.dailyActivityCount
        }
        
        // 从 0 开始累加出所有 weekdayTotals 的value值总和
        let total = weekdayTotals.values.reduce(0, +)
        let avg = Double(total) / Double(weekdayTotals.count)
        
        guard
            // 这里的 max 找最大值，其实是在对比两个值时 判断左边是否比右边更小，所以这里用 <
            let (weekday, maxValue) = weekdayTotals.max(by: { $0.value < $1.value }),
            Double(maxValue) >= avg * 1.5
        else {
            return nil
        }
        
        // 使用 apple 的 weekdaySymbols 约定进行 int 到 string 的转换
        // 用 Weekday 会因为 int 开放集合和 enum 封闭集合的矛盾导致会报 warning
        let name = calendar.weekdaySymbols[weekday-1]
        
        return StatsInsight(
            message: "\(name)s are your most productive days.",
            level: .info,
            priority: 6)
    }
    
    // 观察趋势变化
    // 这是一个兜底 insight，只有 1-3 不够3条时才考虑
    // 逻辑是将一个 7天区间分成前三天和后四天，比对前后两个子区间的 count，按照比例打印 message
    func activityChange(
        from days: [DailyActivitySummary]
    ) -> StatsInsight? {
        
        // 限制有效days
        guard days.count >= 5 else {
            return nil
        }
        
        // 通过 prefix suffix 从字典取区间
        let first = days.prefix(3)
        let second = days.suffix(from: 3)
        
        // 通过 reduce 计算区间和
        let firstSum = first.reduce(0) {
            $0 + $1.dailyActivityCount
        }
        let secondSum = second.reduce(0) {
            $0 + $1.dailyActivityCount
        }
        
        
        if Double(secondSum) <= Double(firstSum) * 0.6 {
            
            switch days.count {
            case 7:
                return StatsInsight(
                    message: "Your activity dropped compared to earlier this week.",
                    level: .warning,
                    priority: 2)
            case 14:
                return StatsInsight(
                    message: "Your activity dropped compared to earlier these two weeks.",
                    level: .warning,
                    priority: 2)
            case 30:
                return StatsInsight(
                    message: "Your activity dropped compared to earlier this month.",
                    level: .warning,
                    priority: 2)
            default:
                return StatsInsight(
                    message: "Your activity dropped compared to earlier this time period.",
                    level: .warning,
                    priority: 2)
            }
                
        } else if Double(secondSum) >= Double(firstSum) * 1.4 {
            
            return StatsInsight(
                message: "You’ve been more active recently.",
                level: .positive,
                priority: 2)
        }
        
        return nil
    }
    
    
    // 新增 insight1，目标是活跃连续性提醒，提醒多久没有活跃了
    // 显示逻辑：如果统计当天不活跃就展示当前 insight
    func inActiveStreakInsight(
        from days: [DailyActivitySummary]
    ) -> StatsInsight? {
        
        // 从今天开始算
        var streak = 0
        
        for day in days.reversed() {
            if !day.isActive {
                streak += 1
            } else {
                break
            }
        }
        
        if streak == 0 {
            return nil
        }
        
        return streak > 1 ? StatsInsight(
            message: "You've been inActive for \(streak) days in a row.",
            level: .warning,
            priority: 10) :
        StatsInsight(
            message: "You've been inActive for \(streak) day in a row.",
            level: .warning,
            priority: 10)
        
    }
    
    // 新增 insight2，目标是未完成任务的提醒，输出创建3天以上但未完成的任务数量
    func backloggedTask(
        days: [DailyActivitySummary]
    ) -> StatsInsight? {
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let threeDaysAgo = calendar.date(byAdding: .day, value: -2, to: today) else {
            return nil
        }
        
        var delay = 0
        
        for day in days.reversed() {
            guard day.date < threeDaysAgo else {
                continue
            }
            
            delay += day.delayCount
            
        }
        
        switch delay {
        case 0:
            return StatsInsight(
                message: "Nice! You're on top of your tasks.",
                level: .warning,
                priority: 6)
        case 1:
            return StatsInsight(
                message: "You have \(delay) task lingering for over 3 days within past \(days.count) days.",
                level: .warning,
                priority: 6)
        case 2...5:
            return StatsInsight(
                message: "\(delay) tasks have been pending for more than 3 days within past \(days.count) days. Consider tackling one today.",
                level: .warning,
                priority: 6)
        default:
            return StatsInsight(
                message: "\(delay) overdue tasks are piling up. Try prioritizing just one to regain momentum.",
                level: .warning,
                priority: 6)
        }
    }
}

