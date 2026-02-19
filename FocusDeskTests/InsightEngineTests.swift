//
//  InsightEngineTests.swift
//  FocusDeskTests
//
//  Created by Viego Zhang on 2026/2/17.
//

// 单元测试 给定输入数据 → 是否得到预期的 insight
// 不是测 Core Data 好不好，SwiftUI 显示对不对

// xctest 进行单元测试，符合 given，when，then 三段式结构
// given 测试用的数据，when 执行时机（这个可以没有，默认立即执行），then 通过断言判断结果符不符合预期
import XCTest
@testable import FocusDesk

final class InsightBuilderTest: XCTestCase {
    func testOverdueTasksProducesWarning() {
        
        // 构造时间戳
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let summaries = [
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -6, to: today)!,
                editCount: 3,
                delayCount: 1,
                completedCount: 2,
                editTimeBuckets: [.evening: 3]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                editCount: 2,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [
                    .morning: 1,
                    .evening: 2
                ]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                editCount: 0,
                delayCount: 0,
                completedCount: 1,
                editTimeBuckets: [:]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                editCount: 1,
                delayCount: 0,
                completedCount: 1,
                editTimeBuckets: [.evening: 1]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                editCount: 3,
                delayCount: 0,
                completedCount: 1,
                editTimeBuckets: [.evening: 3]
            ),
            DailyActivitySummary(
                date: today,
                editCount: 1,
                delayCount: 0,
                completedCount: 1,
                editTimeBuckets: [.evening: 1]
            )
        ]

        let builder = timeOfDayHabitInsightBuilder(days: summaries)

        let insight = builder.build()

        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.message, "You usually edit notes in the evening")
        XCTAssertEqual(insight?.priority, 8)
    }
}

