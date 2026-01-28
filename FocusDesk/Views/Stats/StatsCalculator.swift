//
//  StatsCalculator.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/27.
//

import CoreData

// 作为 struct 无状态、每次用完就丢、只依赖传入的 context，非常适合 Stats 这种“派生数据”
struct StatsCalculator {
    
    let context: NSManagedObjectContext
    
    let rangeMode: InsightRangeMode
    
    // 计算所有任务的总数
    func totalTasks() -> Int {
        
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        
        do {
            // 计算属性
            return try context.count(for: request)
            
        } catch {
            print("Calculate tasks total count failed: \(error)")
            return 0
        }
    }
    
    // 计算完成任务的总数
    func finishedTasks() ->Int {
        
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == true")
        
        do {
            // 计算属性
            return try context.count(for: request)
            
        } catch {
            print("Calculate tasks completed count failed: \(error)")
            return 0
        }
        
    }
    
    // 计算任务完成率
    func completionRate() -> Double {
        
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        
        do {
            let total = try context.count(for: request)
            request.predicate = NSPredicate(format: "isCompleted == true")
            let finished = try context.count(for: request)
            
            let rawRate: Double = (Double(finished) / Double(total)) * 100
            return round(rawRate * 100.00) / 100.00
            
        } catch {
            print("Calculate completion rate failed: \(error)")
            return 0
        }
        
    }
    
    // 计算任务创建数 setdays
    func tasksCreatedsd() -> Int {
        
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        // 计算往前推 rangeMode 天的时间
        // 显式表达假设，保证 crash 有错误信息返回
        // 因为这里几乎不可能为 nil，但系统需要给非公历、非法组件的使用留出错误响应冗余，所以返回类型是 Date()?
        guard let startTime = Calendar.current
            .date(byAdding: .day, value: -rangeMode.rawValue, to: Date()) else {
            assertionFailure("Invalid calendar calculation")
            return 0
        }
        
        request.predicate = NSPredicate(
            format: "createdAt > %@",
            // 这里进行类型转换是因为 NSPredicate 的参数 CVarArg 是 c/oc 的参数约定，这里需要 NSDate 这个 oc 类型接入 api，而不能直接使用 Date()
            startTime as NSDate
        )
        
        do {
            return try context.count(for: request)
            
        } catch {
            print("Failed to calculate tasks created in \(rangeMode.rawValue) days: \(error)")
            return 0
        }
        
    }
    
    // 计算任务完成数 set days
    func tasksCompletedsd() -> Int {
        
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        
        guard let startTime = Calendar.current
            .date(byAdding: .day, value: -rangeMode.rawValue, to: Date()) else {
            assertionFailure("Invalid calendar calculation")
            return 0
        }
        
        request.predicate = NSPredicate(
            format: "isCompleted == true and createdAt > %@",
            startTime as NSDate
        )
        
        do {
            // 计算属性
            return try context.count(for: request)
            
        } catch {
            print("Calculate tasks completed count failed: \(error)")
            return 0
        }
        
    }
    
    // 计算编辑 note 数量 set days
    func edittedNotessd() -> Int {
    
        let request: NSFetchRequest<NotesEntity> = NotesEntity.fetchRequest()
        
        guard let startTime = Calendar.current
            .date(byAdding: .day, value: -rangeMode.rawValue, to: Date()) else {
            assertionFailure("Invalid calendar calculation")
            return 0
        }
        
        request.predicate = NSPredicate(
            format: "updatedAt > %@",
            startTime as NSDate
        )
        
        do {
            // 计算属性
            return try context.count(for: request)
            
        } catch {
            print("Calculate editted notes count failed: \(error)")
            return 0
        }
        
    }
    
}


    
