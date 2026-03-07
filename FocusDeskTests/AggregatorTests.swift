//
//  AggregatorTests.swift
//  FocusDeskTests
//
//  Created by Viego Zhang on 2026/2/27.
//

import XCTest
@testable import FocusDesk

final class AggregatorTests: XCTestCase {
    
    func testTimeRange() {
        
        let persistence = PersistenceController(inMemory: true)
        let context = persistence.container.viewContext
        
        // T是日期和时间的分隔符，Z是指定时区的符号，指定为UTC(GMT+0)，如果在字符串里需要指定时区，就加上 +08:00（类似格式）
        let eveningTime = ISO8601DateFormatter().date(from: "2026-02-26T20:00:00Z")!
        
        // 默认基于公历
        var fixedCalendar = Calendar(identifier: .gregorian)
        // 时区固定为 UTC(GMT+0)
        fixedCalendar.timeZone = TimeZone(secondsFromGMT: 0)!
        
        let tr = CoreDataActivityAggregator(context: context, rangeMode: InsightRangeMode.sevenDays)
        
        let result = tr.timeRangeTrans(for: eveningTime, calendar: fixedCalendar)
        
        XCTAssertEqual(result, .evening)
        
    }
    
    func testAggregator() {
        
        let persistence = PersistenceController(inMemory: true)
        let context = persistence.container.viewContext
        
        let formatter = ISO8601DateFormatter()
        let fixedTime = formatter.date(from: "2026-02-26T00:00:00Z")!
        // 这里fixedTime 是 20260226，但由于聚合层会把时间上界设置成第二天，所以2.26就是 summaries 统计的最后一天
        
        var fixedCalendar = Calendar(identifier: .gregorian)
        fixedCalendar.timeZone = TimeZone(secondsFromGMT: 0)!
        
        // 生成测试用数据
        // 2月17日（窗口外）
        let task1 = TaskEntity(context: context)
        task1.createdAt = formatter.date(from: "2026-02-17T08:00:00Z")
        task1.isCompleted = false
        task1.title = "Untitled Task1"
        
        let note1 = NotesEntity(context: context)
        note1.createdAt = formatter.date(from: "2026-02-17T10:00:00Z")
        note1.updatedAt = formatter.date(from: "2026-02-17T11:00:00Z")
        note1.title = "Untitled Note1"
        note1.content = ""
        
        let editEvent1 = EditEvent(context: context)
        editEvent1.timestamp = formatter.date(from: "2026-02-17T11:00:00Z")
        editEvent1.note = note1
        
        // 2月20日（窗口内）
        let task2 = TaskEntity(context: context)
        task2.createdAt = formatter.date(from: "2026-02-20T08:00:00Z")
        task2.isCompleted = false
        task2.title = "Untitled Task2"
        
        let note2 = NotesEntity(context: context)
        note2.createdAt = formatter.date(from: "2026-02-20T08:00:00Z")
        note2.updatedAt = formatter.date(from: "2026-02-20T08:00:00Z")
        note2.title = "Untitled Note2"
        note2.content = ""
        
        let editEvent2 = EditEvent(context: context)
        editEvent2.timestamp = formatter.date(from: "2026-02-20T08:00:00Z")
        editEvent2.note = note2
        
        // 2月24日（窗口内）
        let task3 = TaskEntity(context: context)
        task3.createdAt = formatter.date(from: "2026-02-24T15:00:00Z")
        task3.isCompleted = true
        task3.title = "Untitled Task3"
        task3.completedAt = formatter.date(from: "2026-02-24T15:00:00Z")
        
        let task4 = TaskEntity(context: context)
        task4.createdAt = formatter.date(from: "2026-02-24T12:00:00Z")
        task4.isCompleted = false
        task4.title = "Untitled Task4"
        
        let note3 = NotesEntity(context: context)
        note3.createdAt = formatter.date(from: "2026-02-24T12:00:00Z")
        note3.updatedAt = formatter.date(from: "2026-02-24T12:00:00Z")
        note3.title = "Untitled Note3"
        note3.content = ""
        
        let editEvent3 = EditEvent(context: context)
        editEvent3.timestamp = formatter.date(from: "2026-02-24T12:00:00Z")
        editEvent3.note = note3
        
        // 2月25日（窗口内）
        let task5 = TaskEntity(context: context)
        task5.createdAt = formatter.date(from: "2026-02-25T10:00:00Z")
        task5.isCompleted = false
        task5.title = "Untitled Task5"
        
        note2.updatedAt = formatter.date(from: "2026-02-25T10:00:00Z")
        let editEvent4 = EditEvent(context: context)
        editEvent4.timestamp = formatter.date(from: "2026-02-25T10:00:00Z")
        editEvent4.note = note2
        
        let note4 = NotesEntity(context: context)
        note4.createdAt = formatter.date(from: "2026-02-25T11:00:00Z")
        note4.updatedAt = formatter.date(from: "2026-02-25T11:00:00Z")
        note4.title = "Untitled Note4"
        note4.content = ""
        
        let editEvent5 = EditEvent(context: context)
        editEvent5.timestamp = formatter.date(from: "2026-02-25T11:00:00Z")
        editEvent5.note = note4
        
        let aggregator = CoreDataActivityAggregator(context: context, rangeMode: .sevenDays, calendar: fixedCalendar, now: fixedTime)
        
        let summaries = aggregator.last7DaysSummary()
        // 结果排序，排序完成后 下标6 代表2.26，下标0 代表2.20
        let sortedsummary = summaries.sorted { $0.date < $1.date }
        
        XCTAssertEqual(sortedsummary.count, 7)
        XCTAssertEqual(sortedsummary[4].completedCount, 1)
        XCTAssertEqual(sortedsummary[0].delayCount, 1)
        XCTAssertEqual(sortedsummary[5].editCount, 2)
        XCTAssertEqual(sortedsummary[5].editTimeBuckets.count, 1)
        XCTAssertEqual(sortedsummary[5].editTimeBuckets[.morning], 2)
        
    }
    
    
}


