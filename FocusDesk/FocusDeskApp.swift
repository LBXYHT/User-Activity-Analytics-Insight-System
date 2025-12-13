//
//  FocusDeskApp.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/13.
//

import SwiftUI

@main
struct FocusDeskApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
