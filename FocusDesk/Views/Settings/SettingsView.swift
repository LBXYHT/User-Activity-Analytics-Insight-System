//
//  SettingsView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/9.
//

import SwiftUI

struct SettingsView: View {
    
    @Environment(\.managedObjectContext)
    private var context
    
    var body: some View {
        
        ScrollView {
            // spacing设置为0 保证 divider() 本身不会导致额外的留空，保证边框范围完全由HStack的 padding 决定
            VStack(alignment: .leading, spacing: 0) {
                
                HStack {
                    Text("Enable Insight Mode in Stats Field")
                    Spacer()
                    InsightModeToggle()
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                // 设置最大最小高度统一style
                .frame(maxHeight: 32)
                
                Divider()
                
                HStack {
                    Text("Toggle Insight Refresh Frequency")
                    Spacer()
                    RefreshModeToggle()
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .frame(maxHeight: 32)
                
                Divider()
                
                HStack {
                    Text("Toggle Insight Time Window Range")
                    Spacer()
                    RangeModeToggle()
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .frame(maxHeight: 32)
                
                Divider()
                
                
                
            }
            // 使用 overlay 描绘边框，不用 background，更贴近原生分区块 style
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.secondary.opacity(0.4), lineWidth: 0.5)
            )
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.secondary.opacity(0.05))
            )
            .padding(.horizontal, 20)
            
            
        }
        .padding(.top, 16)
    }
    
}
