//
//  TaskEntity+CoreDataClass.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/15.
//
//

import Foundation
import CoreData


public class TaskEntity: NSManagedObject {

    // 新建 tasks
    // in context: 作为初始化方法的参数标签
    static func createNewTask(in context: NSManagedObjectContext) {
        
        // 创建一个 task 实例
        let task = TaskEntity(context: context)
        
        // 进行不能缺失元素的设置
        task.id = UUID()
        task.createdAt = Date()
        task.isCompleted = false
        task.title = generateUntitledTitle(in: context)
        
        do {
            // 尝试 save task
            try context.save()
        } catch {
            // 打印日志
            print("Failed to save task: \(error)")
            // TODO
            // 尝试回滚，补救措施
        }
        
    }
    
    // private static
    // 不应该被外部调用，只是一个实现细节
    // 不依赖某个已存在的 task，也就是属于类而非对象，是“基于 TaskEntity 类型 + context”的逻辑
    private static func generateUntitledTitle(
        in context: NSManagedObjectContext
    ) -> String {
        
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        // 只返回 title以特定字符开头的结果，NSPredicate 设置过滤条件
        request.predicate = NSPredicate(
                    format: "title BEGINSWITH %@", "Untitled Task"
                )
        
        // Core Data API 统计 request 数量，通过 try? 和 ?? 0 进行错误处理和默认值设置
        let count = (try? context.count(for: request)) ?? 0
        
        return "Untitled Task\(count + 1)"
    }
    
}

extension TaskEntity {
    
    // 切换任务完成状态，并立即持久化
    func toggleCompleted(in context: NSManagedObjectContext) {
        
        // 切换 boolean 值，等价于 isCompleted = !isCompleted
        isCompleted.toggle()
        
        if isCompleted == true {
            completedAt = Date()
        } else {
            completedAt = nil
        }
        
        do {
            // 持久化
            try context.save()
        } catch {
            print("Failed to toggle task completion: \(error)")
        }
    }
    
    
    // Task 删除方法，每个 task 通过右键或快捷键触发删除
    func delete(in context: NSManagedObjectContext) {
        
        // TaskEntity 删除自身
        context.delete(self)
        
        do {
            // 持久化
            try context.save()
        } catch {
            print("Failed to delete task: \(error)")
        }
    }
    
    
    // Task 重命名方法，每个 task 通过右键或快捷键触发重命名
    func updateTitle(_ newTitle: String, in context: NSManagedObjectContext) {
        
        // TaskEntity 重命名
        // 消除字符串前后空格和换行符
        title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            // 持久化
            try context.save()
        } catch {
            print("Failed to update title: \(error)")
        }
    }
}
