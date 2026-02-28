//
//  TaskListView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/15.
//

import SwiftUI
import CoreData

struct TaskListView: View {
    
    // 定义编辑态
    // 包括当前正在选中/编辑的是哪一个 task，当前输入的文本是什么
    @State private var selectedTaskID: NSManagedObjectID?
    @State private var editingTaskID: NSManagedObjectID?
    
    // 从 SwiftUI 的环境（Environment）中读取当前视图可用的 NSManagedObjectContext，并把它注入为这个 View 的一个只读依赖
    @Environment(\.managedObjectContext)
    private var viewContext
    
    // 声明一个由 SwiftUI 管理的 Core Data 查询：按 createdAt 倒序获取TaskEntity，并在数据变化时自动刷新视图（带默认动画）
    @FetchRequest(
        sortDescriptors: [
        NSSortDescriptor(keyPath: \TaskEntity.createdAt, ascending: false)
        ],
        animation: nil
    )
    // 上面 @FetchRequest 是真正赋值的语句
    // 声明一个由 SwiftUI 管理的属性，它的值 = 某个 Core Data fetch request 的实时结果。
    private var tasks: FetchedResults<TaskEntity>
    
    // 把 Core Data 查询得到的 tasks 渲染成一个列表：每一行显示一个任务，根据 isCompleted 状态切换图标颜色，并对已完成任务加删除线
    var body: some View {
        // 列表容器
        ScrollView {
            LazyVStack(spacing: 0) {
                // 循环处理每个 task 对象，数据驱动行生成
                // 可以用 ForEach 因为 TaskEntity : Identifiable
                ForEach(tasks, id: \.objectID) { task in
                    
                    TaskRow(
                        task: task,
                        selectedTaskID: selectedTaskID,
                        editingTaskID: editingTaskID,
                        onSelect: { handleRowTap(task) },
                        onCommitEdit: { newTitle in
                            task.updateTitle(newTitle, in: viewContext)
                            editingTaskID = nil
                        },
                        onToggleComplete: {
                            task.toggleCompleted(in: viewContext)
                        },
                        onDelete: {
                            task.delete(in: viewContext)
                        }
                    )
                    
                }
            
            }
        }
        // 在当前视图的工具栏（navigation bar / window toolbar）中添加一个“主操作按钮”，点击后调用 addTask()，图标是“+”，并带有悬停提示 “Add Task”
        // View 修饰符，向当前 View 附加工具栏内容，位置由系统根据平台和 placement 决定
        .toolbar {
            // 工具栏中的单元项
            // 参数：告诉系统 这是“最重要的操作”，根据平台决定位置
            ToolbarItem(placement: .primaryAction) {
                Button{
                    addTask()
                } label: {
                    // 按钮内容，系统内置符号
                    Image(systemName: "plus")
                }
                // 给按钮添加辅助说明
                .help("Add Task")
                .keyboardShortcut("n", modifiers: [.command])
                .accessibilityIdentifier("add_task_button")
            }
        }
        .onTapGesture {
            selectedTaskID = nil
            editingTaskID = nil
        }
    }
    
    // 把创建任务逻辑抽成私有方法
    private func addTask() {
        TaskEntity.createNewTask(in: viewContext)
    }
    
    // 把提取 editingtaskID 和 editingTitle 抽成私有方法
    private func startEditing(_ task:TaskEntity) {
        editingTaskID = task.objectID
    }
    
    //行点击控制
    private func handleRowTap(_ task: TaskEntity) {
        let id = task.objectID
        
        if selectedTaskID == id {
            // 进入编辑态
            startEditing(task)
        } else {
            // 切换task
            selectedTaskID = id;
            editingTaskID = nil
        }
    }
}


// 改成 scrollView 后把 ForEach 的一行封装
// Row 是“纯展示 + 事件回调”的组件
// 定义一个可复用的“任务行”视图。
// 关键目标：把 List/ScrollView 的每一行封装成稳定的 View 树，避免编辑时重建导致焦点/菜单/快捷键丢失。
struct TaskRow: View {

    let task: TaskEntity

    // 父视图传进来的“当前编辑状态”
    let selectedTaskID: NSManagedObjectID?
    let editingTaskID: NSManagedObjectID?

    // 回调（避免在 Row 里直接操作父状态），本质是一种事件上抛模式，把操作扔给父 View
    // Row 只负责 UI 和触发事件
    // 真正的数据变更（Core Data save、父状态 editingTaskID）在父视图处理
    
    // 回调的目的：解耦：Row 不需要 @Environment，更容易复用 / 测试
    // 稳定：避免 Row 内部一改数据就引发大范围刷新
    
    // 以下形式指代，输入、输出，说明都是函数类型的变量，执行一段动作
    let onSelect: () -> Void
    let onCommitEdit: (String) -> Void
    let onToggleComplete: () -> Void
    let onDelete: () -> Void

    // 编辑缓冲区，只改本地 state，而不是每次修改都改 core data
    @State private var draftTitle: String
    // 自己管理焦点，而不是交给父 View，每行自己管焦点更稳定
    @FocusState private var isFocused: Bool

    // 手动 init 初始化，目的是给 draftTitle 注入初始值
    // 不用 init 就没法在声明处用 task.wrappedTitle 初始化 @State（因为那时 self.task 还没准备好）
    init(
        task: TaskEntity,
        selectedTaskID: NSManagedObjectID?,
        editingTaskID: NSManagedObjectID?,
        onSelect: @escaping () -> Void,
        onCommitEdit: @escaping (String) -> Void,
        onToggleComplete: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.task = task
        self.selectedTaskID = selectedTaskID
        self.editingTaskID = editingTaskID
        self.onSelect = onSelect
        self.onCommitEdit = onCommitEdit
        self.onToggleComplete = onToggleComplete
        self.onDelete = onDelete
        // 下划线 _draftTitle 代表 State 的存储包装器本身
        _draftTitle = State(initialValue: task.wrappedTitle)
    }

    var body: some View {
        HStack {
            
            // 只负责触发 toggle，不改变外部状态
            Button(action: onToggleComplete) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("task_toggle_button")
            
            // 绑定 draftTitle 而不是 core data 字段，保证输入不会引发数据库更新 / 列表刷新
            TextField("Task Title", text: $draftTitle)
                // TextField 左对齐
                .multilineTextAlignment(.leading)
                // 去掉默认边框，看起来像内联编辑
                .textFieldStyle(.plain)
                // 绑定焦点，进入编辑态自动聚焦
                .focused($isFocused)
                // 不用 if/else 切换空间类型（这会导致 View 重建
                // 而所通过在非编辑态设置 TextField 不可编辑和看不见来展示 Text 内容）
                .disabled(editingTaskID != task.objectID)
                .opacity(editingTaskID == task.objectID ? 1 : 0)
                // 非编辑态显示 Text
                .overlay(alignment: .leading) {
                    if editingTaskID != task.objectID {
                        Text(task.wrappedTitle)
                            .strikethrough(task.isCompleted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("task_title")
                    }
                }
                // 提交草稿修改
                .onSubmit {
                    onCommitEdit(draftTitle)
                }
                .accessibilityIdentifier("task_input_field")

            Spacer()
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(selectedTaskID == task.objectID
                      ? Color.accentColor.opacity(0.25)
                      : Color.clear)
        )
        .contentShape(Rectangle())
        // 点击选择：上抛事件
        .onTapGesture {
            onSelect()
        }
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
            .keyboardShortcut("d", modifiers: [.command])
            .accessibilityIdentifier("delete_button")
        }
        // 进入编辑态自动聚焦
        .onChange(of: editingTaskID) { newValue in
            if newValue == task.objectID {
                isFocused = true
            }
        }
    }
}
