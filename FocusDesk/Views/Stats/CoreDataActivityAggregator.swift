//
//  Aggregator.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/1.
//

import CoreData

struct CoreDataActivityAggregator: ActivityAggregator {
    
    // 聚合层，只包含纯计算逻辑
    // 整体时间窗口聚合方式是 时间窗口裁剪 + 统一时间语义 + 按天归并
    
    let context: NSManagedObjectContext
    let rangeMode: InsightRangeMode
    
    // 环境变量
    // calendar 的作用：1.把时间归一到“天”的程度 2.做日期加减 3. 计算 weekday
    // let calendar = Calendar.current
    let calendar: Calendar
    let now: Date
    
    // 手写 init 构造器，保持 context 和 rangeMode 性质不变，加入更灵活的 calendar 和 Date() 的初始化
    init (
        context: NSManagedObjectContext,
        rangeMode: InsightRangeMode,
        calendar: Calendar = .current,
        now: Date = Date()
    ) {
        self.context = context
        self.rangeMode = rangeMode
        self.calendar = calendar
        self.now = now
    }
    
    
    func last7DaysSummary() -> [DailyActivitySummary] {
        
        // 第一步：时间窗口裁剪，定义时间窗口的上下界，在 fetch 阶段就减少数据量，而不是全量数据拉进内存再过滤
        // 时间下界：时间窗口长度-1 天前
        // 时间上界：执行统计逻辑当天的第二天 00:00:00
        // 注意：swift 的时间区间是左闭右开的，也就是会统计时间下界开始到时间上界之前的数据，所以时间上界要 +1天
        
        // 初始化桶
        var buckets: [Date: DailyActivitySummaryBuilder] = [:]
        
        // 初始化计算开始日期，往前推 rangeMode-1 天
        let today = calendar.startOfDay(for: now)
        guard let startDate = calendar.date(byAdding: .day, value: -rangeMode.rawValue+1, to: today) else {
            return buckets.keys.sorted().compactMap {
                buckets[$0]?.build()
            }
        }
        
        guard let endDate = calendar.date(byAdding: .day, value: 1, to: today) else {
            return buckets.keys.sorted().compactMap {
                buckets[$0]?.build()
            }
        }
        
        // 用于统计未完成任务的两天前时间戳
        guard let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today) else {
            return buckets.keys.sorted().compactMap {
                buckets[$0]?.build()
            }
        }
        
        // 初始化每一天的桶
        for offset in 0..<rangeMode.rawValue {
            let day = calendar.date(byAdding: .day, value: offset, to: startDate)!
            buckets[day] = DailyActivitySummaryBuilder(date: day)
        }
        
        // 计算 completed task
        // 定义统计 task 的 request 逻辑
        let taskRequest = NSFetchRequest<NSManagedObject>(entityName: "TaskEntity")
        taskRequest.predicate = NSPredicate(
            format: "isCompleted == true AND completedAt > %@ AND completedAt < %@",
            startDate as NSDate,
            endDate as NSDate
        )
        
        let tasks: [NSManagedObject]
        do {
            tasks = try context.fetch(taskRequest)
        } catch {
            print("Failed to generate completed tasks: \(error)")
            return []
        }
        
        // 把统计到的完成的任务放到完成日期对应的桶里
        for task in tasks {
            
            guard let completedAt = task.value(forKey: "completedAt") as? Date else {
                continue
            }
            
            let day = calendar.startOfDay(for: completedAt)
            guard var builder = buckets[day] else {
                continue
            }
            
            builder.completedCount += 1
            
            buckets[day] = builder
            
        }
        
        // 计算 inCompleted task
        // 修正：未完成任务的统计依据不应该是 completedAt，应该用 createdAt
        let taskRequest1 = NSFetchRequest<NSManagedObject>(entityName: "TaskEntity")
        taskRequest1.predicate = NSPredicate(
            format: "isCompleted == false AND createdAt > %@ AND createdAt < %@",
            startDate as NSDate,
            twoDaysAgo as NSDate
        )
        
        let tasks1: [NSManagedObject]
        do {
            tasks1 = try context.fetch(taskRequest1)
        } catch {
            print("Failed to generate inCompleted tasks: \(error)")
            return []
        }
        
        // 把统计到的未完成任务放进每一天的桶里
        for task in tasks1 {
            guard let createdAt = task.value(forKey: "createdAt") as? Date else {
                continue
            }
            
            let day = calendar.startOfDay(for: createdAt)
            guard var builder = buckets[day] else {
                continue
            }
            
            builder.delayCount += 1
            
            buckets[day] = builder
            
        }
        
        
        // 架构更新部分，新增 EditEvent 以及聚合层统计 EditEvent 逻辑
        // 由于 coredata 持久化数据只保存一次事件，对应一个 note 一天内发生了一次或多次修改，那么只关心在时间窗口内的 EditEvent 数量即可
        
        
        let noteEventRequest = NSFetchRequest<EditEvent>(entityName: "EditEvent")
        noteEventRequest.predicate = NSPredicate(
            format: "timestamp >= %@ AND timestamp < %@",
            startDate as NSDate,
            endDate as NSDate
        )
        
        let events: [EditEvent]
        do {
            events = try context.fetch(noteEventRequest)
        } catch {
            print("Failed to generate note events: \(error)")
            return []
        }
        
        for event in events {
            
            guard let ts = event.timestamp else {
                continue
            }
            
            let day = calendar.startOfDay(for: ts)
            guard var builder = buckets[day] else {
                continue
            }
            
            builder.editCount += 1
            
            // 更新桶中桶，也就是时间段计数
            let tr = timeRangeTrans(for: ts, calendar: calendar)
            builder.editTimeBuckets[tr, default: 0] += 1
            // print("\(tr) has one event")
            
            buckets[day] = builder
        }
        
        
        // 计算 updated note
        // 创建一个 Core Data 的“查询请求”，
        // 用来从持久化存储中 fetch 名为 "NoteEntity" 的实体，
        // 并告诉编译器：fetch 出来的对象类型是 NSManagedObject
        
        // 更新 fetch 逻辑，拉取没有 event 记录的note
        let noteRequest = NSFetchRequest<NotesEntity>(entityName: "NotesEntity")
        noteRequest.predicate = NSPredicate(
            format: "editEvents.@count == 0 AND updatedAt >= %@ AND updatedAt < %@",
            startDate as NSDate,
            endDate as NSDate
        )
        
        // 根据 NotesEntity 设定条件到上下文中发出请求查找
        let notes: [NotesEntity]
        do {
            // 得到一系列 NSManagedObject 数据，因为前面 noteRequest 被声明为 NSFetchRequest<NSManagedObject>
            notes = try context.fetch(noteRequest)
        } catch {
            print("Failed to generate notes: \(error)")
            return []
        }
        
        // 按时间对桶中数据计算
        for note in notes {
            // 对于每个在时间范围内的 note，按照 updateAt 时间放在对应的桶里
            guard let updatedAt = note.updatedAt else {
                continue
            }
            
            let day = calendar.startOfDay(for: updatedAt)
            guard var builder = buckets[day] else {
                continue
            }

            builder.editCount += 1
            
            // 更新桶中桶，也就是时间段计数
            let tr = timeRangeTrans(for: updatedAt, calendar: calendar)
            builder.editTimeBuckets[tr, default: 0] += 1
            
            buckets[day] = builder
            
        }
        
        
        // 统计关联多个 EditEvent 的 note 数量
        let multiNoteRequest = NSFetchRequest<NotesEntity>(entityName: "NotesEntity")
        multiNoteRequest.predicate = NSPredicate(
            format: "editEvents.@count > 1 AND updatedAt >= %@ AND updatedAt < %@",
            startDate as NSDate,
            endDate as NSDate
        )
        
        let multiNotes: [NotesEntity]
        do {
            // core data fetch，获取被编辑多次（体现为在多天进行编辑）的 note
            multiNotes = try context.fetch(multiNoteRequest)
        } catch {
            print("Failed to generate Multi-editEvents notes: \(error)")
            return []
        }
        
        // print(multiNotes.count)
        
        // 根据 multiNotes.count 设置 summary 属性
        // 可能的可优化点：分析 count 是否需要分天统计，还是只需要时间窗口内的 count 就行，目前看是只需要总和，所以直接给每一天的 summary 都给一样的值，最后在获取值时 从任意一天获取即可
        for offset in 0..<7 {
            
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else {
                continue
            }
            guard var builder = buckets[day] else {
                continue
            }
            
            builder.multiEditCount = multiNotes.count
            buckets[day] = builder
            
        }
        
        
        // 统计一天内完成的 task 数量，inTimeCount
        let oneday: TimeInterval = 24 * 60 * 60
        let inTimeTaskRequest = NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
        inTimeTaskRequest.predicate = NSPredicate(
            format: "completedAt != nil AND completedAt > %@ AND completedAt < %@ AND completedAt <= createdAt + %f",
            startDate as NSDate,
            endDate as NSDate,
            oneday
        )
        
        let inTimeTasks: [TaskEntity]
        do {
            // fetch
            inTimeTasks = try context.fetch(inTimeTaskRequest)
            
        } catch {
            print("Failed to generate inTime tasks: \(error)")
            return []
        }
        
        for task in inTimeTasks {
            
            // 这里在重构TaskEntity 后需要修改
            guard let completedAt = task.value(forKey: "completedAt") as? Date else {
                continue
            }
            
            let day = calendar.startOfDay(for: completedAt)
            guard var builder = buckets[day] else {
                continue
            }
            
            builder.inTimeCount += 1
            
            buckets[day] = builder
            
        }
        
        
        // 输出，升序
        // 按 key 排序 buckets，对每个 key 找到对应的 bucket，尝试把它 build 成结果模型，
        // 丢弃 build 失败的项，最终返回一个有序数组
        return buckets.keys.sorted().compactMap {
            buckets[$0]?.build()
        }
        
    }
    
    func timeRangeTrans(for date: Date, calendar: Calendar) -> TimeRange {
        
        let hourTime = calendar.component(.hour, from: date)
        
        switch hourTime {
        case 6..<12:
            return .morning
        case 12..<18:
            return .afternoon
        case 18..<24:
            return .evening
        default:
            return .night
        }
        
    }
    
}

// builder 避免 struct + dictionary的坑
// 回看前面流程，我做的是 把桶里每一天对应的 Domain Model 拿出来，改完数据后放回去，这个过程拿到的是 值类型（副本）数据，所以直接修改桶里的 Domain Model 不会使修改有效
// Builder 的作用是使上述过程更安全，保证构建阶段随意修改，但产出阶段统一 build 来避免半成品
struct DailyActivitySummaryBuilder {
    let date: Date
    var editCount: Int = 0
    var delayCount: Int = 0
    var completedCount: Int = 0
    var editTimeBuckets: [TimeRange: Int] = [:]
    var multiEditCount: Int = 0
    var inTimeCount: Int = 0

    func build() -> DailyActivitySummary {
        DailyActivitySummary(
            date: date,
            completedCount: completedCount,
            delayCount: delayCount,
            editCount: editCount,
            editTimeBuckets: editTimeBuckets,
            multiEditCount: multiEditCount,
            inTimeCount: inTimeCount
        )
    }
}

protocol ActivityAggregator {
    func last7DaysSummary() -> [DailyActivitySummary]
}
