//
//  PomoBarApp.swift
//  PomoBar
//
//  Created by Marek Wojtuszkiewicz on 04/06/2026.
//

import AppKit
import SwiftData
import SwiftUI

@main
struct PomoBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var pomodoroStore: PomodoroStore

    private let sharedModelContainer: ModelContainer

    init() {
        let container = Self.makeModelContainer()
        let store = PomodoroStore(
            settings: PomodoroSettings.load(),
            usesAutomaticTicker: true
        )

        store.completionHandler = { event in
            Self.handleCompletion(event, container: container)
        }

        self.sharedModelContainer = container
        _pomodoroStore = StateObject(wrappedValue: store)
    }

    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([
            TaskItem.self,
            FocusSession.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    private static func handleCompletion(_ event: PomodoroCompletionEvent, container: ModelContainer) {
        NotificationService.notifyCompletion(phase: event.completedPhase, nextPhase: event.nextPhase)

        guard event.completedPhase == .focus else {
            return
        }

        let context = ModelContext(container)
        let tasks = (try? context.fetch(FetchDescriptor<TaskItem>())) ?? []
        let activeTask = tasks.first { $0.isActive && !$0.isDone } ?? tasks.first { !$0.isDone }

        try? SessionRecorder.recordFocusSession(
            task: activeTask,
            durationSeconds: event.durationSeconds,
            completedAt: event.completedAt,
            context: context
        )
    }

    var body: some Scene {
        WindowGroup(id: "main") {
            ContentView(store: pomodoroStore)
                .modelContainer(sharedModelContainer)
        }
        .commands {
            CommandGroup(after: .newItem) {
                Button("Settings") {
                    NotificationCenter.default.post(name: .showSettings, object: nil)
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }

        MenuBarExtra {
            MenuBarTimerView(store: pomodoroStore)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: pomodoroStore.status == .running ? "timer.circle.fill" : "timer")
                    .foregroundColor(.primary)
                if pomodoroStore.status == .running {
                    Text(pomodoroStore.menuBarTitle)
                        .monospacedDigit()
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.activate(ignoringOtherApps: true)
        NotificationService.requestAuthorization()
    }
}
