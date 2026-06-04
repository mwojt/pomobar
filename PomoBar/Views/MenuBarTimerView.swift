//
//  MenuBarTimerView.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import AppKit
import SwiftUI

struct MenuBarTimerView: View {
    @ObservedObject var store: PomodoroStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            timerSummary
            controlRow
            Divider()
            actionButtons
        }
        .padding(16)
        .frame(width: 260)
        .font(.body)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: store.phase.systemImage)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 28, height: 28)
                .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text("PomoBar")
                    .font(.headline)
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var timerSummary: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(store.formattedRemainingTime)
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())

                Spacer()

                Text(store.phase.shortTitle)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.thinMaterial, in: Capsule())
            }

            ProgressView(value: store.progress)
                .tint(.accentColor)
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var controlRow: some View {
        HStack(spacing: 8) {
            Button {
                store.toggleRunning()
            } label: {
                Label(store.primaryActionTitle, systemImage: store.primaryActionImage)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.accentColor)

            Button {
                store.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
            }
            .labelStyle(.iconOnly)
            .help("Reset")

            Button {
                store.skip()
            } label: {
                Label("Skip", systemImage: "forward.end.fill")
            }
            .labelStyle(.iconOnly)
            .help("Skip")
        }
    }

    private var actionButtons: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                openPomoBarWindow()
            } label: {
                Label("Open PomoBar", systemImage: "macwindow")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(role: .destructive) {
                NSApp.terminate(nil)
            } label: {
                Label("Quit", systemImage: "power")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func openPomoBarWindow() {
        guard !MainWindow.presentExisting() else {
            return
        }

        openWindow(id: "main")
        DispatchQueue.main.async {
            _ = MainWindow.presentExisting()
        }
    }

    private var statusText: String {
        if store.status == .completed {
            "Ready for \(store.nextPhase.title.lowercased())"
        } else {
            "\(store.phase.title) - \(store.status.title)"
        }
    }
}
