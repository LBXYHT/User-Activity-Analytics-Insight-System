//
//  activeStreakInsightBuilder.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/8.
//

import CoreData

struct activeStreakInsightBuilder: InsightBuilder {
    
    let days:[DailyActivitySummary]
    
    // 从 今天开始向前
    // 连续 isActive == true
    // N ≥ 3 才生成 Insight
    // 计算连续活跃天数
    func build() -> StatsInsight? {
        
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
    
}
