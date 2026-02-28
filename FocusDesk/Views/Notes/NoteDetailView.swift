//
//  NoteDetailView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/20.
//

import SwiftUI
import CoreData
import AppKit

struct NoteDetailView: View {
    
    // 从 SwiftUI 的环境（Environment）中读取当前视图可用的 NSManagedObjectContext，并把它注入为这个 View 的一个只读依赖
    @Environment(\.managedObjectContext)
    private var viewContext
    
    
    @ObservedObject var note: NotesEntity
    
    @State var noteTitle: String = ""
    @State var noteContent: String = ""
    
    // 判断是否切换 note 并正在同步 title content
    @State private var isSyncing = false
    
    // 防抖逻辑优化
    // DispatchWorkItem：一个可以被排队、取消、复用、监听状态的任务对象
    @State private var pendingSaveWorkItem: DispatchWorkItem?
    
    // dirty标记标题内容是否真正被修改
    @State private var isDirty = false
    
    // FocusState 管理正文是否聚焦
    @FocusState private var isContentFocused: Bool
    
    var body: some View {
        
        // 控制垂直子视图的 左边缘对齐
        VStack(alignment: .leading) {
            
            Text(
                // ? 可选链防止nil，
                "Updated At \(note.updatedAt?.formatted(date: .abbreviated, time: .shortened) ?? "")"
            )
            .padding(.all, 4)
            
            TextField(
                "Title",
                text: $noteTitle
            )
            .font(.title2)
            .textFieldStyle(.plain)
            .padding()
            // 去掉自带背景
            .scrollContentBackground(.hidden)
            // 自身透明，背景由外层提供
            .background(Color.clear)
            
            TextEditor(
                text: $noteContent
            )
            .font(.system(size: 16, weight: .medium))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            // 去掉自带背景
            .scrollContentBackground(.hidden)
            // 自身透明，背景由外层提供
            .background(Color.clear)
            .focused($isContentFocused)
            
            Button("") {
                pendingSaveWorkItem?.cancel()
                saveChanges()
            }
            .keyboardShortcut("s", modifiers: [.command])
            .hidden()
        }
        // 引入 MacOS 支持的 AppKit，允许 NSColor 调用系统背景颜色
        .background(Color(NSColor.windowBackgroundColor))
        .task(id: note.objectID) {
            syncFromNote()
        }
        .onDisappear {
            pendingSaveWorkItem?.cancel()
            saveChanges()
        }
        // 当 noteTitle 发生变化时，调用 saveChanges
        // _ in 表明对观测变量，即闭包参数不关心
        .onChange(of: noteTitle) { _ in
            guard !isSyncing else { return }
            isDirty = true
            scheduleDebouncedSave()
        }
        .onChange(of: noteContent) { _ in
            guard !isSyncing else { return }
            isDirty = true
            scheduleDebouncedSave()
        }
        // 通过 esc 控制编辑态退出
        .onExitCommand {
            isContentFocused = false
        }
        
    }
    
    private func saveChanges() {
        
        guard isDirty else { return }
        
        note.title = noteTitle
        note.content = noteContent
        note.updatedAt = Date()
        
        note.recordEditEventIfNeeded(in: viewContext)
        
        do {
            // 持久化
            try viewContext.save()
            isDirty = false
        } catch {
            print("Failed to save note: \(error)")
        }
        
    }
    
    private func syncFromNote() {
        
        isSyncing = true
        noteTitle = note.wrappedTitle
        noteContent = note.wrappedContent
        
        // 等这一轮 UI 更新完之后再解除
        // 即把代码丢到主线程上，稍后再执行
        // 关键词：主线程，异步，UI 安全
        DispatchQueue.main.async {
            isSyncing = false
            isContentFocused = true
        }
    }
    
    // 防抖方法
    private func scheduleDebouncedSave() {
        
        // 取消上一次未执行的保存
        pendingSaveWorkItem?.cancel()
        
        // 把 saveChanges 封装成可控任务
        let workItem = DispatchWorkItem {
            saveChanges()
        }
        
        // 保存这个任务的引用，只有在下一次调用方法时才能取消这一次创建的任务
        pendingSaveWorkItem = workItem
        
        // 延迟 30 秒执行
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 30,
            execute: workItem
        )
        
    }
    
}
