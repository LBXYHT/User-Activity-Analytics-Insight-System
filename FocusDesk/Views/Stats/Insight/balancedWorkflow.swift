//
//  balancedWorkflow.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/3/5.
//

import Foundation

struct balancedWorkflow: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    func build() -> StatsInsight? {
        
        let dailyCount = days.map { Double($0.dailyActivityCount) }
        
        let avg = dailyCount.reduce(0, +) / Double(days.count)
        
        let variance = dailyCount.map { pow($0-avg, 2) }
            .reduce(0, +) / Double(days.count)
        
        if variance < 1 {
            
            return StatsInsight(
                message: "You maintained a steady and balanced workflow throughout the period.",
                level: .positive,
                priority: 8
            )
            
        } else if variance < 2 {
            
            return StatsInsight(
                message: "Your workflow and plans are not balanced enough. Adjust it!",
                level: .info,
                priority: 8
            )
            
        } else {
            
            return nil
            
        }
        
        
    }
    
}
