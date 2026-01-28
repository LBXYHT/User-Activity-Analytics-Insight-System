//
//  InsightRangeMode.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/22.
//

import Foundation

// 设置时间窗口长度选项
enum InsightRangeMode: Int, CaseIterable {
    
    case sevenDays = 7
    case fourteenDays = 14
    case thirtyDays = 30
}

extension InsightRangeMode {
    
    // 用于 AppStorage / Userdefaults 的 key
    static let storageKey = "insight_range_mode"
    
    // 默认值
    static let defaultValue: InsightRangeMode = .sevenDays
    
    // 打印 case
    var displayName: String {
        switch self {
        case .sevenDays: return "7 Days"
        case .fourteenDays: return "14 Days"
        case .thirtyDays: return "30 Days"
        }
    }
    
}
