//
//  SidebarView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/13.
//

import SwiftUI

struct SidebarView: View {
    
    // 父子视图共享同一份状态，对父视图 selection 提供引用式访问
    @Binding var selection: SidebarItem?
    
    var body: some View {
        // enum 自动生成所有case；selection绑定
        // 数据源，选中状态
        List(SidebarItem.allCases, selection: $selection) { item in
            // Row Builder 闭包，给一条数据，返回一行 View 的函数，行构建器
            Label(item.rawValue, systemImage: item.systemImageName)
                // 绑定 item 到 selection
                .tag(item)
        }
        // 使用系统的 sidebar 样式
        .listStyle(.sidebar)
    }
    
}

struct SidebarView_PreviewsWrapper: View {
    @State private var selection: SidebarItem? = .tasks

    var body: some View {
        SidebarView(selection: $selection)
            .frame(width: 250)
    }
}

struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        SidebarView_PreviewsWrapper()
    }
}
