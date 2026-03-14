//
//  PriorityBadge.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI

// MARK: - PriorityBadge

struct PriorityBadge: View {
    let priority: Priority

    var body: some View {
        Label(priority.label, systemImage: priority.systemImage)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Color(hex: priority.colorHex))
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Color(hex: priority.colorHex).opacity(0.12), in: Capsule())
    }
}

#Preview {
    HStack {
        PriorityBadge(priority: .low)
        PriorityBadge(priority: .medium)
        PriorityBadge(priority: .high)
    }
    .padding()
}
