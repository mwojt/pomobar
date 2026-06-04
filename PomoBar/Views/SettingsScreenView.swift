//
//  SettingsScreenView.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import SwiftUI

struct SettingsScreenView: View {
    @ObservedObject var store: PomodoroStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SettingsPanel(store: store)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Session flow", systemImage: "arrow.triangle.2.circlepath")
                        .font(.headline)
                    Text("Intervals pause at completion and wait for you to prepare the next focus or break session.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .padding(18)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .padding(24)
            .frame(maxWidth: 620, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
