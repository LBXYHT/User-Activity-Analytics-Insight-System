//
//  FocusDeskApp.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/13.
//

import SwiftUI

@main
struct FocusDeskApp: App {
    
    // let persistenceController = PersistenceController.shared
    let persistenceController: PersistenceController
    
    init() {
        let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        
        persistenceController = PersistenceController(inMemory: isUITesting)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
