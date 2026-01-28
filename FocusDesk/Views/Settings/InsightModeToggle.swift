//
//  InsightModeToggle.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2026/1/9.
//

import SwiftUI

struct InsightModeToggle: View {
    
    @AppStorage(
        InsightDisplayMode.storageKey)
    private var insightMode: InsightDisplayMode = InsightDisplayMode.defaultValue
    
    // 图形系统的精度不应该绑定到某一种浮点精度上，而是根据系统自动适应
    private let width: CGFloat = 36
    // height 决定了整个 Capsule 的高度，圆角半径 = 高度 / 2
    private let height: CGFloat = 20
    private let padding: CGFloat = 1
    
    var body: some View {
        
        // ZStack = 所有子视图“叠在同一个平面上”，共享一个中心点
        // alignment 只管理 Circle() 因为 Capsule() 只是背景
        ZStack(alignment: insightMode == .enabled ? .leading: .trailing) {
            
            // 整体是轨道 + 滑块的构成
            // Track（背景）
            Capsule()
                .fill(insightMode == .enabled ? Color.blue : Color.gray.opacity(0.4))
                .frame(width: width, height: height)
            
            // Thumb（滑块）
            Circle()
                .fill(Color.white)
                // 为什么这里width 和 height 用的参数一样，因为要在给定 frame 内画一个尽可能大的圆
                // 本质是决定图形的横竖直径，如果用 width-padding*2 就会把circle放到轨道中间
                .frame(width: height-padding*2,
                       height: height-padding*2)
                .padding(padding)
                .shadow(radius: 1)
            
        }
        .frame(width: width, height: height)
        .onTapGesture {
            modeToggle()
        }
        .animation(.easeInOut(duration: 0.2), value: insightMode)
    }
    
    private func modeToggle() {
        insightMode = (insightMode == .enabled) ? .disabled : .enabled
    }
    
}
