//
//  InsightRefreshFrequency.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/11.
//

import Foundation

// 设置状态机，应用在三种刷新频率模式下的切换
enum InsightRefreshMode: String, CaseIterable {
    
    case immediate
    case daily
    case manual
}

//

extension InsightRefreshMode {
    
    // 用于 AppStorage / UserDefaults 的 key
    static let storageKey = "insight_refresh_mode"
    
    // 默认值
    static let defaultValue: InsightRefreshMode = .immediate
    
    // 绑定 case 和 字符串
    var displayName: String {
        switch self {
        case .immediate: return "Immediate"
        case .daily: return "Daily"
        case .manual: return "Manual"
        }
    }
}
