//
//  SidebarItem.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/13.
//

import Foundation

enum SidebarItem: String, CaseIterable, Identifiable {
    
    // 给每一个 SidebarItem 一个String类型的 rawValue
    case tasks = "Tasks"
    case notes = "Notes"
    case stats = "Stats"
    case settings = "Settings"
    
    // 为每一个 SidebarItem 枚举值，提供一个唯一、稳定的标识符（ID）
    var id: String { self.rawValue }
    
    // 为每一个模块设置对应图标
    var systemImageName: String {
        switch self {
        case .tasks:
            return "checklist"
        case .notes:
            return "note.text"
        case .stats:
            return "chart.bar"
        case .settings:
            return "gearshape"
        }
    }
    
}
