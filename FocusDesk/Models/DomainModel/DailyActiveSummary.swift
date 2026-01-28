//
//  DailyActiveSummary.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/29.
//

import CoreData

struct DailyActivitySummary {
    
    let date: Date
    let editCount: Int
    let delayCount: Int
    let completedCount: Int
    let editTimeBuckets: [TimeRange: Int]
    
}

extension DailyActivitySummary {
    
    var dailyActivityCount: Int {
        editCount + completedCount
    }
    
    var isActive: Bool {
        editCount + completedCount >= 1
    }
    
}
