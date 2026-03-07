//
//  multipleEditNotes.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/3/1.
//

import Foundation

// 根据多次编辑的 note 数量输出 insight
struct multipleEditNotes: InsightBuilder {
    
    let days: [DailyActivitySummary]
    
    func build() -> StatsInsight? {
        
        let multiCount = days[6].multiEditCount
        
        switch multiCount {
        case 0:
            return StatsInsight(
                message: "You have no multiple-editted note recently. Try to start from reusing / supplement previous notes.",
                level: .warning,
                priority: 5)
        case 1:
            return StatsInsight(
                message: "You have only one multiple-editted note recently. Check more and refine more notes.",
                level: .warning,
                priority: 5)
        case 2...4:
            return StatsInsight(
                message: "Your have \(multiCount) multiple-editted notes recently. Keep your pace on taking notes.",
                level: .info,
                priority: 5)
        default:
            return StatsInsight(
                message: "Your have \(multiCount) multiple-editted notes recently. Great Work!",
                level: .positive,
                priority: 5)
        }
        
    }
    
}
