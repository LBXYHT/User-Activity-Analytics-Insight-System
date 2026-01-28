 //
//  StatsInsight.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/29.
//

import CoreData

struct StatsInsight: Identifiable, Codable {
    
    let id: UUID
    let message: String
    let level: Level
    let priority: Int
    
    enum Level: String, Codable {
        case positive
        case info
        case warning
    }
    
    init(message: String, level: Level, priority: Int) {
        self.id = UUID()
        self.message = message
        self.level = level
        self.priority = priority
    }
    
}
