//
//  NotesListView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/19.
//

import SwiftUI
import CoreData

struct NotesListView: View {
    
    // 从 SwiftUI 的环境（Environment）中读取当前视图可用的 NSManagedObjectContext，并把它注入为这个 View 的一个只读依赖
    @Environment(\.managedObjectContext)
    private var viewContext
    
    @FetchRequest(
        sortDescriptors: [
            NSSortDescriptor(keyPath: \NotesEntity.updatedAt, ascending: false)
        ],
        animation: .default
    )
    private var notes: FetchedResults<NotesEntity>
    
    // 让NotesRootView 持有“当前选中”，NotesListView 可以 access
    @Binding var selectedNoteID: NSManagedObjectID?
    
    // 设置编辑态 id参数
    //@Binding var edittingNoteID: NSManagedObjectID?
    @Binding var noteTitle: String
    
    //@FocusState private var isTitleFieldFocused: Bool
    
    var body: some View {
        List {
            ForEach(notes) { note in
                VStack {
                    HStack {
                        
                        Text(note.wrappedTitle)
                            .font(.system(size: 12, weight: .medium))
                    
                        Spacer()
                        
                    }
                    
                    HStack {
                        
                        let updateTimeStamp = note.wrappedUpdatedAt.formatted(
                            .dateTime.year().month().day().hour().minute())
                        let updateDate = note.wrappedUpdatedAt.formatted(
                            .dateTime.year().month().day())
                        let updateTime = note.wrappedUpdatedAt.formatted(
                            .dateTime.hour().minute())
                        let currentDate = Date().formatted(.dateTime.year().month().day())
                        
                        Text(updateDate == currentDate ? updateTime : updateTimeStamp)
                            .font(.system(size: 10, weight: .medium))
                        
                        Spacer()
                        
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(selectedNoteID == note.objectID ? Color.accentColor.opacity(0.25) : Color.clear)
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedNoteID = note.objectID
                }
                .contextMenu {
                    Button(role: .destructive) {
                        note.delete(in: viewContext)
                        // 如果不重置 id 会怎样
                        if selectedNoteID == note.objectID {
                            selectedNoteID = nil
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    .keyboardShortcut("d", modifiers: [.command])
                }
                
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    addNote()
                } label: {
                    Image(systemName: "plus")
                }
                .help("Add Note")
                .keyboardShortcut("n", modifiers: [.command])
            }
        }
        .onTapGesture {
            selectedNoteID = nil
        }
        //.navigationTitle("Notes")
    }
    
    private func addNote() {
        NotesEntity.createNewNote(in: viewContext)
    }
    
}
