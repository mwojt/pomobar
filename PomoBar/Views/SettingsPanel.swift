//
//  SettingsPanel.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import SwiftUI

struct SettingsPanel: View {
    @ObservedObject var store: PomodoroStore

    @AppStorage("focusMinutes") private var focusMinutes = PomodoroSettings.standard.focusMinutes
    @AppStorage("shortBreakMinutes") private var shortBreakMinutes = PomodoroSettings.standard.shortBreakMinutes
    @AppStorage("longBreakMinutes") private var longBreakMinutes = PomodoroSettings.standard.longBreakMinutes
    @AppStorage("sessionsBeforeLongBreak")
    private var sessionsBeforeLongBreak = PomodoroSettings.standard.sessionsBeforeLongBreak

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Settings", systemImage: "slider.horizontal.3")
                .font(.headline)

            settingRow(
                title: "Focus duration",
                value: $focusMinutes,
                range: 1...90,
                suffix: "min"
            )

            settingRow(
                title: "Short break duration",
                value: $shortBreakMinutes,
                range: 1...30,
                suffix: "min"
            )

            settingRow(
                title: "Long break duration",
                value: $longBreakMinutes,
                range: 1...60,
                suffix: "min"
            )

            settingRow(
                title: "Long break after",
                value: $sessionsBeforeLongBreak,
                range: 2...8,
                suffix: "focus"
            )
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .onChange(of: focusMinutes) { _, _ in syncSettings() }
        .onChange(of: shortBreakMinutes) { _, _ in syncSettings() }
        .onChange(of: longBreakMinutes) { _, _ in syncSettings() }
        .onChange(of: sessionsBeforeLongBreak) { _, _ in syncSettings() }
        .onAppear(perform: syncSettings)
    }

    private func settingRow(
        title: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        suffix: String
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            Stepper(value: value, in: range) {
                Text("\(value.wrappedValue) \(suffix)")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 92, alignment: .trailing)
            }
        }
    }

    private func syncSettings() {
        store.updateSettings(
            PomodoroSettings(
                focusMinutes: focusMinutes,
                shortBreakMinutes: shortBreakMinutes,
                longBreakMinutes: longBreakMinutes,
                sessionsBeforeLongBreak: sessionsBeforeLongBreak
            )
        )
    }
}
