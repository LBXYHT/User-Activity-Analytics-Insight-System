//
//  inTimeTasksInsight.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/3/2.
//

import Foundation

struct inTimeTasksInsight: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    func build() -> StatsInsight? {
        
        var inTimeCount = 0
        
        for day in days {
            
            inTimeCount += day.inTimeCount
            
        }
        
        switch (inTimeCount) {
        case 0:
            return StatsInsight(
                message: "No task was finished within one day. Be more efficient!",
                level: .warning,
                priority: 7
            )
        case 1:
            return StatsInsight(
                message: "Only 1 task was finished in time :(.",
                level: .warning,
                priority: 7
            )
        case 2...4:
            return StatsInsight(
                message: "There were \(inTimeCount) tasks finished in time. Maintain your pace.",
                level: .info,
                priority: 7
            )
        default:
            return StatsInsight(
                message: "Well Done! You have many tasks finished in time!",
                level: .positive,
                priority: 7
            )
        }
    }
}
