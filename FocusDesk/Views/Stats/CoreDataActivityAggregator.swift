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
    let calendar = Calendar.current
    
    let rangeMode: InsightRangeMode
    
    
    func last7DaysSummary() -> [DailyActivitySummary] {
        
        // 第一步：时间窗口裁剪，定义时间窗口的上下界，在 fetch 阶段就减少数据量，而不是全量数据拉进内存再过滤
        // 时间下界：时间窗口长度-1 天前
        // 时间上界：执行统计逻辑当天的第二天 00:00:00
        // 注意：swift 的时间区间是左闭右开的，也就是会统计时间下界开始到时间上界之前的数据，所以时间上界要 +1天
        
        // 初始化桶
        var buckets: [Date: DailyActivitySummaryBuilder] = [:]
        
        // 初始化计算开始日期，往前推 rangeMode-1 天
        let today = calendar.startOfDay(for: Date())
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
        let taskRequest1 = NSFetchRequest<NSManagedObject>(entityName: "TaskEntity")
        taskRequest1.predicate = NSPredicate(
            format: "isCompleted == false AND completedAt > %@ AND completedAt < %@",
            startDate as NSDate,
            endDate as NSDate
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
            guard let completedAt = task.value(forKey: "completedAt") as? Date else {
                continue
            }
            
            let day = calendar.startOfDay(for: completedAt)
            guard var builder = buckets[day] else {
                continue
            }
            
            builder.delayCount += 1
            
            buckets[day] = builder
            
        }
        
        
        
        // 计算 updated note
        // 创建一个 Core Data 的“查询请求”，
        // 用来从持久化存储中 fetch 名为 "NoteEntity" 的实体，
        // 并告诉编译器：fetch 出来的对象类型是 NSManagedObject
        let noteRequest = NSFetchRequest<NSManagedObject>(entityName: "NotesEntity")
        noteRequest.predicate = NSPredicate(
            format: "updatedAt > %@ AND updatedAt < %@",
            startDate as NSDate,
            endDate as NSDate
        )
        
        // 根据 NotesEntity 设定条件到上下文中发出请求查找
        let notes: [NSManagedObject]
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
            guard let updatedAt = note.value(forKey: "updatedAt") as? Date else {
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

    func build() -> DailyActivitySummary {
        DailyActivitySummary(
            date: date,
            editCount: editCount,
            delayCount: delayCount,
            completedCount: completedCount,
            editTimeBuckets: editTimeBuckets
        )
    }
}

protocol ActivityAggregator {
    func last7DaysSummary() -> [DailyActivitySummary]
}
