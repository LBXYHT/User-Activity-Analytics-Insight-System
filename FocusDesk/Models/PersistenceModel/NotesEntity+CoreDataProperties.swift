//
//  NotesEntity+CoreDataProperties.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/19.
//
//

import Foundation
import CoreData


extension NotesEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<NotesEntity> {
        return NSFetchRequest<NotesEntity>(entityName: "NotesEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var content: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?

}

extension NotesEntity : Identifiable {

}

extension NotesEntity {
    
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
