//
//  RefreshModeToggle.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/13.
//

import SwiftUI

struct RefreshModeToggle: View {
    
    @AppStorage(
        InsightRefreshMode.storageKey)
    private var refreshMode: InsightRefreshMode = InsightRefreshMode.defaultValue
    
    var body: some View {
        
        // ZStack
        ZStack() {
            
            Menu {
                ForEach(InsightRefreshMode.allCases, id: \.self) { mode in
                    
                    Button {
                        refreshMode = mode
                    } label: {
                        Text(mode.displayName)
                    }
                    
                }
            } label: {
                HStack {
                    Text(refreshMode.displayName)
                }
            }
            .frame(maxWidth: 120, maxHeight: 16)
        }
        
    }
    
}


