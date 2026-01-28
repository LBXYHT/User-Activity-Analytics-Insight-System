//
//  ContentView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/13.
//

import SwiftUI
import CoreData

struct RootView: View {

    // RootView 是“导航状态的拥有者”
    @State private var selection: SidebarItem? = .tasks
    
    
    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
        } detail: {
            contentView
        }
        .frame(minWidth: 1000, minHeight: 600)
    }
    
    @ViewBuilder
    private var contentView: some View {
        switch selection {
        case .tasks:
            TaskListView()
        case .notes:
            NotesRootView()
        case .stats:
            StatsView()
        case .settings:
            SettingsView()
            // Text("Settings View")
        case .none:
            Text("Select an item")
        }
    }
    
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

