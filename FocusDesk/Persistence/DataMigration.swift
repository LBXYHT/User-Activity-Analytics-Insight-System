//
//  DataMigration.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/21.
//

import Foundation
import CoreData

extension PersistenceController {
    
    // 数据迁移：app启动时执行，一次性将历史数据中没有应用 EditEvents 的修改记录进行关联创建，保证持久化数据符合最新的架构
    func migrateIfNeeded() {
        
        // 这里的 container 是 NSPersistentContainer(name: "FocusDesk")，一个打包好的 Core Data 栈
        // 内部管理NSPersistentStore（数据库文件），NSPersistentStoreCoordinator，主线程 context，背景 context 工厂
        let context = container.viewContext
        
        do {
            try migratedOldNoteIfNeeded(context: context)
        } catch {
            print("Migration failed: \(error)")
        }
    }
    
    
    func migratedOldNoteIfNeeded(context: NSManagedObjectContext) throws {
        
        let request: NSFetchRequest<NotesEntity> = NotesEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "editEvents.@count == 0 AND updatedAt != nil"
        )
        
        let notes = try context.fetch(request)
        
        for note in notes {
            
            guard let updatedAt = note.updatedAt else {
                continue
            }
            
            // 在当前 context 插入一个 EditEvent 对象，尚未持久化（需要 save），等价于指定从属于 context 的一个新 EditEvent 对象，持久化需要 context 来管理
            // 插入新 EditEvent 类型
            let event = EditEvent(context: context)
            // 设置并联关系
            event.note = note
            // 修改 EditEvent 属性
            event.timestamp = updatedAt
        }
        
        // 判断这个 context 里是否还有尚未保存的更改
        // 更改包含三种类型：                                                                            inserted：插入了新类型                                                                 updated：修改了已有对象的属性或关系                                                               deleted：标记删除对象
        // 作用：避免无意义的 save，逻辑更清晰
        if context.hasChanges {
            try context.save()
        }
    }
}

