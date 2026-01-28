//
//  NoteDetailPlaceholderView.swift
//  FocusDesk
//
//  Created by Viego Zhang on 2025/12/20.
//

import SwiftUI

struct NoteDetailPlaceholderView: View {
    
    var body: some View {
        VStack {
            Spacer()

            Text("Select a note")
                .foregroundColor(.secondary)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
}
