//
//  backloggedTaskBuilder.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/8.
//

import Foundation

struct backloggedTaskBuilder: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    // 新增 insight2，目标是未完成任务的提醒，输出创建3天以上但未完成的任务数量
    func build() -> StatsInsight? {
        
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
