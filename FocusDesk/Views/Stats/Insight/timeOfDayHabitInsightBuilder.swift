//
//  timeOfDayHabitInsightBuilder.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/8.
//

import Foundation

struct timeOfDayHabitInsightBuilder: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    // 统计活跃时间区间
    func build() -> StatsInsight? {
        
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
    
}
