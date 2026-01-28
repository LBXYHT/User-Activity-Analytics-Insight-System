//
//  NotesEntity+CoreDataClass.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/19.
//
//

import Foundation
import CoreData

@objc(NotesEntity)
public class NotesEntity: NSManagedObject {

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
    
}

extension NotesEntity {
    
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
    
}
