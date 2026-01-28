//
//  NotesRootView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/19.
//

import SwiftUI

struct NotesRootView: View {
    
    @State private var selectedNoteID: NSManagedObjectID?
    @State private var edittingNoteID: NSManagedObjectID?
    @State private var noteTitle: String = ""
    
    @Environment(\.managedObjectContext)
    private var viewContext
    
    var body: some View {
        
        HStack(spacing: 0) {
            // 下层视图定义 @Binding 变量，这里插入下层视图必须传入参数
            // @Binding 本身不存储数据，它只是“一条通道”。通道必须连到某个真正存在的数据源上。
            NotesListView(selectedNoteID: $selectedNoteID, noteTitle: $noteTitle)
                .frame(minWidth:300, maxWidth:300)
                
            
            Divider()
            
            if let id = selectedNoteID,
                // 给定一个 objectID，在持久化存储中返回确实存在的这个对象，否则抛错
                // try? 尝试执行一个可能抛错的表达式，但会丢失错误信息
                // as? NotesEntity，可选类型转换为 NotesEntity，类型正确转换成功，否则返回 nil
                let note = try? viewContext.existingObject(with: id) as? NotesEntity {
                NoteDetailView(note: note).id(note.objectID)
            } else {
                NoteDetailPlaceholderView()
            }
        }
        
    }
    
}
