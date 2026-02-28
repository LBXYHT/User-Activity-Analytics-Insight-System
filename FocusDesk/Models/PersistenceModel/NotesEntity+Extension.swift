//
//  NotesEntity+Extension.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/2/19.
//

import Foundation
import CoreData

extension NotesEntity {
    
    // 创建新的 note
    static func createNewNote(in context: NSManagedObjectContext) {
        
        let note = NotesEntity(context: context)
        
        note.id = UUID()
        note.title = generateUntitledTitle(in: context)
        note.content = ""
        note.createdAt = Date()
        note.updatedAt = Date()
        
        do {
            // 持久化
            try context.save()
        } catch {
            // 打印日志
            print("Failed to create new note: \(error)")
            // TODO
        }
        
    }
    
    private static func generateUntitledTitle(
        in context: NSManagedObjectContext
    ) -> String {
        
        let request: NSFetchRequest<NotesEntity> = NotesEntity.fetchRequest()
        
        request.predicate = NSPredicate(
            format: "title BEGINSWITH %@", "Untitled Note"
        )
        
        // count for untitled title
        let count = (try? context.count(for: request)) ?? 0
        
        return "Untitled Note\(count + 1)"
    }
    
    func delete(in context: NSManagedObjectContext) {
        
        context.delete(self)
        
        do {
            try context.save()
        } catch {
            print("Failed to delete note: \(error)")
        }
        
    }
    
    func updateTitle(_ newTitle: String, in context: NSManagedObjectContext) {
        
        title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            // 持久化
            try context.save()
        } catch {
            print("Failed to update note title: \(error)")
        }
        
    }
    
    // 定义方法，在 title，content 更新时判断当天有没有 Note 对应的 EditEvent，没有就创建
    func recordEditEventIfNeeded(in context: NSManagedObjectContext) {
        
        // 定义今天0点、明天0点的时间上下界，在时间窗口内查找是否存在 note 对应的 EditEvent
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        guard let tomorrowStart = calendar.date(byAdding: .day, value: 1, to: todayStart) else {
            return
        }
        
        let request: NSFetchRequest<EditEvent> = EditEvent.fetchRequest()
        
        request.predicate = NSPredicate(
            format: "note == %@ AND timestamp >= %@ AND timestamp < %@",
            self,
            todayStart as NSDate,
            tomorrowStart as NSDate
        )
        
        // 设置 fetch 结果数量限制
        request.fetchLimit = 1
        
        let existing = try? context.fetch(request)
        /*
        if existing?.isEmpty != true {
            print("There is already EditEvent for current note!")
        }
         */
        
        if existing?.isEmpty ?? true {
            
            let event = EditEvent(context: context)
            event.id = UUID()
            event.timestamp = Date()
            event.note = self

        }
    }
    
    var wrappedID: UUID {
        id ?? UUID()
    }
    
    var wrappedTitle: String {
        title ?? ""
    }
    
    var wrappedContent: String {
        content ?? ""
    }
    
    var wrappedCreatedAt: Date {
        createdAt ?? Date()
    }
    
    var wrappedUpdatedAt: Date {
        updatedAt ?? Date()
    }
    
}
