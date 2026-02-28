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
    
    // 验证 使用习惯 insight
    func testTimeOfDayHabit() {
        
        // 构造 Domain Model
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
    
    // 验证 最长连续活跃时间 insight
    func testActiveStreak() {
        
        // 构造 Domain Model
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
        
        let builder = activeStreakInsightBuilder(days: summaries)
        
        let insight = builder.build()
        
        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.message, "You've been active for 3 days in a row.")
        XCTAssertEqual(insight?.priority, 10)
    }
    
    // 验证 连续不活跃时间 insight
    func testInActiveStreak() {
        
        // 构造 Domain Model
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let summaries = [
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -6, to: today)!,
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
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
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
            ),
            DailyActivitySummary(
                date: today,
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
            )
        ]
        
        let builder = inActiveStreakInsightBuilder(days: summaries)
        
        let insight = builder.build()
        
        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.message, "You've been inActive for 4 days in a row.")
        XCTAssertEqual(insight?.priority, 10)
        
    }
    
    func testMostProductiveDay() {
        
        // 构造 Domain Model
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let summaries = [
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -6, to: today)!,
                editCount: 6,
                delayCount: 1,
                completedCount: 2,
                editTimeBuckets: [.evening: 6]
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                editCount: 0,
                delayCount: 0,
                completedCount: 0,
                editTimeBuckets: [:]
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
                editCount: 0,
                delayCount: 0,
                completedCount: 1,
                editTimeBuckets: [.evening: 0]
            ),
            DailyActivitySummary(
                date: today,
                editCount: 1,
                delayCount: 0,
                completedCount: 1,
                editTimeBuckets: [.evening: 1]
            )
        ]
        
        let builder = mostProductiveDayBuilder(days: summaries)
        
        let insight = builder.build()
        
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let weekday = calendar.component(.weekday, from: tomorrow)
        let name = calendar.weekdaySymbols[weekday-1]
        
        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.message, "\(name)s are your most productive days.")
        XCTAssertEqual(insight?.priority, 6)
    }
    
    // 测试架构重构后创建新note，EditEntity 是否正常生成
    func testEditEventCreated() throws {
        
        let context = PersistenceController.preview.container.viewContext
        
        let note = NotesEntity(context: context)
        note.id = UUID()
        note.createdAt = Date()
        note.updatedAt = Date()
        note.title = "untitled title"
        note.content = ""
        
        try context.save()
            
        note.recordEditEventIfNeeded(in: context)
        try context.save()
        
        let request: NSFetchRequest<EditEvent> = EditEvent.fetchRequest()
        request.predicate = NSPredicate(format: "note == %@", note)
        
        let events = try context.fetch(request)
            
        XCTAssertEqual(events.count, 1)
        
    }
    
    // 数据迁移验证
    // 通过构造旧数据并执行数据迁移方法来验证迁移是否成功
    func testMigrateOldData() throws {
        
        let container = PersistenceController(inMemory: true)
        let context = container.container.viewContext
        
        // 构造旧数据
        let note = NotesEntity(context: context)
        note.id = UUID()
        note.createdAt = Date()
        note.updatedAt = Date()
        note.title = "Untitled title1"
        note.content = ""
        
        try context.save()
        
        // 执行迁移
        try container.migratedOldNoteIfNeeded(context: context)
        
        // 验证
        let request: NSFetchRequest<EditEvent> = EditEvent.fetchRequest()
        let events = try context.fetch(request)
        
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events.first?.timestamp, note.updatedAt)
        
    }
}

