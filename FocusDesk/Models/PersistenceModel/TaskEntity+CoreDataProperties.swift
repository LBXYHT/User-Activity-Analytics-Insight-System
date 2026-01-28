//
//  TaskEntity+CoreDataProperties.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/26.
//
//

import Foundation
import CoreData


extension TaskEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        return NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var title: String?
    @NSManaged public var completedAt: Date?

}

// Identifiable
extension TaskEntity : Identifiable {

}

// Wrapped (Non-Optional) Properties
extension TaskEntity {

    // 安全的任务标题（永不为 nil）
    var wrappedTitle: String {
        title ?? ""
    }

    // 安全的创建时间（兜底为当前时间）
    var wrappedCreatedAt: Date {
        createdAt ?? Date()
    }

    // 安全的 ID（兜底生成一个）
    var wrappedID: UUID {
        id ?? UUID()
    }
}
