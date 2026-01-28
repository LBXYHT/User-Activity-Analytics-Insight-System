//
//  InsightDisplayMode.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/9.
//

import Foundation

// 设置状态机，适合切换的场景，比 bool 控制更全面
enum InsightDisplayMode: String, CaseIterable {
    
    case enabled
    case disabled
}

// 语义增强，优化 mode == .enable
extension InsightDisplayMode {
    
    var isEnabled: Bool {
        self == .enabled
    }
    
    // 用于 AppStorage / UserDefaults 的 key
    static let storageKey = "insight_display_mode"

    // 默认值（首次启动使用）
    static let defaultValue: InsightDisplayMode = .enabled
}
