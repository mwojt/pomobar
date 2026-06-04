//
//  TimerDashboardView.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import SwiftUI

struct TimerDashboardView: View {
    @ObservedObject var store: PomodoroStore
    let todaysFocusCount: Int
    let compact: Bool
    let toggleCompact: () -> Void
    let isAlwaysOnTop: Bool
    let toggleAlwaysOnTop: () -> Void

    init(
        store: PomodoroStore,
        todaysFocusCount: Int,
        compact: Bool = false,
        toggleCompact: @escaping () -> Void = {},
        isAlwaysOnTop: Bool = false,
        toggleAlwaysOnTop: @escaping () -> Void = {}
    ) {
        self.store = store
        self.todaysFocusCount = todaysFocusCount
        self.compact = compact
        self.toggleCompact = toggleCompact
        self.isAlwaysOnTop = isAlwaysOnTop
        self.toggleAlwaysOnTop = toggleAlwaysOnTop
    }

    var body: some View {
        if compact {
            compactBody
        } else {
            standardBody
        }
    }

    private var standardBody: some View {
        VStack(spacing: 24) {
            HStack {
                phasePicker
                Spacer()
                compactButton
                dailyCounter
            }

            Spacer(minLength: 0)

            timerFace

            controls

            if store.status == .completed {
                Button {
                    store.beginNextInterval()
                } label: {
                    Label("Prepare \(store.nextPhase.title)", systemImage: "arrow.right.circle.fill")
                        .frame(maxWidth: 320)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            } else {
                Color.clear
                    .frame(height: 34)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
    }

    private var compactBody: some View {
        ZStack {
            timerFace
            compactKeyboardShortcuts
        }
        .padding(16)
        .contentShape(Rectangle())
        .onTapGesture(count: 2, perform: toggleCompact)
    }

    private var phasePicker: some View {
        Picker("Phase", selection: Binding(
            get: { store.phase },
            set: { store.skip(to: $0) }
        )) {
            ForEach(TimerPhase.allCases) { phase in
                Label(phase.shortTitle, systemImage: phase.systemImage)
                    .tag(phase)
            }
        }
        .pickerStyle(.segmented)
        .frame(width: 250)
    }

    private var dailyCounter: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text("\(todaysFocusCount)")
                .font(.title3.bold())
                .monospacedDigit()
            Text("today")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var compactButton: some View {
        Button(action: toggleCompact) {
            Label(
                compact ? "Normal layout" : "Compact layout",
                systemImage: compact ? "arrow.up.left.and.arrow.down.right" : "arrow.down.right.and.arrow.up.left"
            )
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .accessibilityLabel(compact ? "Normal layout" : "Compact layout")
        .help(compact ? "Normal layout" : "Compact layout")
    }

    private var compactKeyboardShortcuts: some View {
        Group {
            Button {
                toggleCompact()
            } label: {
                EmptyView()
            }
            .keyboardShortcut("x", modifiers: [])

            Button {
                toggleAlwaysOnTop()
            } label: {
                EmptyView()
            }
            .keyboardShortcut("t", modifiers: [])

            Button {
                store.toggleRunning()
            } label: {
                EmptyView()
            }
            .keyboardShortcut(.space, modifiers: [])

            Button {
                store.reset()
            } label: {
                EmptyView()
            }
            .keyboardShortcut(.delete, modifiers: [])

            Button {
                store.skip()
            } label: {
                EmptyView()
            }
            .keyboardShortcut(.tab, modifiers: [])
        }
        .frame(width: 0, height: 0)
        .opacity(0)
        .accessibilityHidden(true)
    }

    private var timerFace: some View {
        ZStack {
            Circle()
                .stroke(.quaternary, lineWidth: 15)

            Circle()
                .trim(from: 0, to: max(0.01, store.progress))
                .stroke(
                    AngularGradient(
                        colors: [.orange, .red, .orange],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 15, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.snappy, value: store.progress)

            VStack(spacing: 8) {
                Label(store.phase.title, systemImage: store.phase.systemImage)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(store.formattedRemainingTime)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())

                Text(completionPrompt)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(height: 20)
            }
        }
        .frame(width: 268, height: 268)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(store.phase.title) timer")
        .accessibilityValue(store.formattedRemainingTime)
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button {
                store.toggleRunning()
            } label: {
                Label(store.primaryActionTitle, systemImage: store.primaryActionImage)
                    .frame(minWidth: 96)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.space, modifiers: [])
            .accessibilityLabel(store.primaryActionTitle)

            Button {
                store.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
            }
            .controlSize(.large)
            .accessibilityLabel("Reset")

            Button {
                store.skip()
            } label: {
                Label("Skip", systemImage: "forward.end.fill")
            }
            .controlSize(.large)
            .accessibilityLabel("Skip")
        }
    }

    private var completionPrompt: String {
        if store.status == .completed {
            return "Ready for \(store.nextPhase.title.lowercased())"
        }

        return store.status.title
    }
}

#Preview {
    TimerDashboardView(store: PomodoroStore(), todaysFocusCount: 3)
}
