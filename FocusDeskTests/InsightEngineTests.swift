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
                completedCount: 2,
                delayCount: 1,
                editCount: 3,
                editTimeBuckets: [.evening: 3],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 2,
                editTimeBuckets: [
                    .morning: 1,
                    .evening: 1
                ],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [.evening: 1],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 3,
                editTimeBuckets: [.evening: 3],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [.evening: 1],
                multiEditCount: 0,
                inTimeCount: 0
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
                completedCount: 2,
                delayCount: 1,
                editCount: 3,
                editTimeBuckets: [.evening: 3],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 2,
                editTimeBuckets: [
                    .morning: 1,
                    .evening: 1
                ],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [.evening: 1],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 3,
                editTimeBuckets: [.evening: 3],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [.evening: 1],
                multiEditCount: 0,
                inTimeCount: 0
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
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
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
                completedCount: 2,
                delayCount: 1,
                editCount: 6,
                editTimeBuckets: [.evening: 6],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [.evening: 1],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [.evening: 0],
                multiEditCount: 0,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [.evening: 1],
                multiEditCount: 0,
                inTimeCount: 0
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
    
    // 验证统计多次编辑的 note 数量 insight 功能
    func testMultiEdit() {
        
        // 构造 Domain Model
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let summaries = [
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -6, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 0,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            )
        ]
        
        let builder = multipleEditNotes(days: summaries)
        
        let insight = builder.build()
        
        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.priority, 5)
        XCTAssertEqual(insight?.level, .info)
        XCTAssertEqual(insight?.message, "Your have 3 multiple-editted notes recently. Keep your pace on taking notes.")
        
    }
    
    // inTimeTasksInsight 单元测试
    func testInTimeTasks() {
        
        // 构造 Domain Model
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let summaries = [
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -6, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 1
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 1
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 2,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 2
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 1
            )
        ]
        
        let builder = inTimeTasksInsight(days: summaries)
        
        let insight = builder.build()
        
        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.level, .positive)
        XCTAssertEqual(insight?.priority, 7)
        XCTAssertEqual(insight?.message, "Well Done! You have many tasks finished in time!")
        
    }
    
    
    func testBalancedWorkflow() {
        
        // 构造 Domain Model
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let summaries = [
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -6, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 1
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 1
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -4, to: today)!,
                completedCount: 1,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -2, to: today)!,
                completedCount: 2,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 2
            ),
            DailyActivitySummary(
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                completedCount: 0,
                delayCount: 0,
                editCount: 1,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 0
            ),
            DailyActivitySummary(
                date: today,
                completedCount: 1,
                delayCount: 0,
                editCount: 0,
                editTimeBuckets: [:],
                multiEditCount: 3,
                inTimeCount: 1
            )
        ]
        
        let builder = balancedWorkflow(days: summaries)
        
        let insight = builder.build()
        
        XCTAssertNotNil(insight)
        XCTAssertEqual(insight?.level, .positive);
        XCTAssertEqual(insight?.priority, 8);
        XCTAssertEqual(insight?.message, "You maintained a steady and balanced workflow throughout the period.");
        
    }
}

