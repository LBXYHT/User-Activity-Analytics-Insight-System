//
//  inActiveStreakInsightBuilder.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/8.
//

import Foundation

struct inActiveStreakInsightBuilder: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    // 新增 insight1，目标是活跃连续性提醒，提醒多久没有活跃了
    // 显示逻辑：如果统计当天不活跃就展示当前 insight
    func build() -> StatsInsight? {
        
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
}
