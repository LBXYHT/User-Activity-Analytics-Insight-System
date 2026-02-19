//
//  InsightDisplayRule.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/30.
//

import Foundation

// 这里是优先级排序规则，限定每个 Level 的 insight 最大有效计数
struct InsightDisplayRule {
    
    let maxCount: Int
    
}

let displayRule: [StatsInsight.Level:InsightDisplayRule] = [
    .positive: .init(maxCount: 2),
    .warning: .init(maxCount: 2),
    .info: .init(maxCount: 1)
]

