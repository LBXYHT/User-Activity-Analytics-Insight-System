//
//  activityChangeBuilder.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/8.
//

import Foundation

struct activityChangeBuilder: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    // 观察趋势变化 .info
    // 这是一个兜底 insight，displayrule中保证至少输出一条
    // 逻辑是将一个 7天区间分成前三天和后四天，比对前后两个子区间的 count，按照比例打印 message
    func build() -> StatsInsight? {
        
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
}
