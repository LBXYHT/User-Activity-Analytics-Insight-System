//
//  RangeModeToggle.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/23.
//

import SwiftUI

struct RangeModeToggle: View {
    
    @AppStorage(
        InsightRangeMode.storageKey)
    private var rangeMode: InsightRangeMode = InsightRangeMode.defaultValue
    
    var body: some View {
        
        // ZStack
        ZStack() {
            Menu {
                ForEach(InsightRangeMode.allCases, id: \.self) { mode in
                    
                    Button {
                        rangeMode = mode
                    } label: {
                        Text(mode.displayName)
                    }
                    
                }
            } label: {
                HStack {
                    Text(rangeMode.displayName)
                    
                }
            }
            .frame(maxWidth: 120, maxHeight: 16)
            
        }
        
        
    }
    
}
