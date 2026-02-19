//
//  mostProductiveDayBuilder.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/8.
//

import Foundation

struct mostProductiveDayBuilder: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    // 观察一周内哪一天最活跃
    func build() -> StatsInsight? {
        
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
    
}
