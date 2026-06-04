//
//  CollapsedTaskRailView.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import SwiftUI

struct CollapsedTaskRailView: View {
    let activeTask: TaskItem?
    let openTaskCount: Int
    let expand: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Button(action: expand) {
                Label("Expand tasks", systemImage: "sidebar.right")
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .accessibilityLabel("Expand tasks")
            .help("Expand tasks")

            VStack(spacing: 4) {
                Image(systemName: activeTask == nil ? "checklist" : "target")
                    .font(.title3)
                    .foregroundStyle(activeTask == nil ? Color.secondary : Color.orange)

                Text("\(openTaskCount)")
                    .font(.caption.bold())
                    .monospacedDigit()
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(openTaskCount) open tasks")

            Spacer()
        }
        .padding(.vertical, 18)
        .background(.regularMaterial)
    }
}
