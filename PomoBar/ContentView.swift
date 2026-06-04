//
//  ContentView.swift
//  PomoBar
//
//  Created by Marek Wojtuszkiewicz on 04/06/2026.
//

import AppKit
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @ObservedObject var store: PomodoroStore
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @Query(sort: \FocusSession.completedAt, order: .reverse) private var sessions: [FocusSession]

    @SceneStorage("mainContentMode") private var contentModeValue = MainContentMode.timer.rawValue
    @SceneStorage("isTaskSidebarExpanded") private var isTaskSidebarExpanded = true
    @State private var isTimerCompact = false
    @State private var isTimerAlwaysOnTop = false

    private var contentMode: MainContentMode {
        get { MainContentMode(rawValue: contentModeValue) ?? .timer }
        nonmutating set { contentModeValue = newValue.rawValue }
    }

    private var activeTask: TaskItem? {
        tasks.first { $0.isActive && !$0.isDone } ?? tasks.first { !$0.isDone }
    }

    private var openTasks: [TaskItem] {
        tasks.filter { !$0.isDone }
    }

    private var todaysFocusCount: Int {
        sessions.filter { Calendar.current.isDateInToday($0.completedAt) }.count
    }

    private var isCompactTimerVisible: Bool {
        contentMode == .timer && isTimerCompact
    }

    var body: some View {
        VStack(spacing: 0) {
            if contentMode == .settings {
                settingsHeader
            }

            switch contentMode {
            case .timer:
                if isTimerCompact {
                    compactTimerContent
                } else {
                    timerContent
                }
            case .settings:
                SettingsScreenView(store: store)
            }
        }
        .background(.background)
        .background(
            WindowConfigurator(
                mode: windowMode,
                isAlwaysOnTop: isCompactTimerVisible && isTimerAlwaysOnTop
            )
        )
        .onReceive(NotificationCenter.default.publisher(for: .showSettings)) { _ in
            withAnimation(.snappy) {
                isTimerCompact = false
                isTimerAlwaysOnTop = false
                contentMode = .settings
            }
        }
    }

    private var settingsHeader: some View {
        HStack(spacing: 14) {
            Button {
                withAnimation(.snappy) {
                    contentMode = .timer
                }
            } label: {
                Label("Back", systemImage: "chevron.left")
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .accessibilityLabel("Back")
            .help("Back")

            VStack(alignment: .leading, spacing: 2) {
                Text("Settings")
                    .font(.headline)
                Text("Adjust focus rhythm and break cadence")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .background(.regularMaterial)
    }

    private var timerContent: some View {
        HStack(spacing: 0) {
            TimerDashboardView(
                store: store,
                todaysFocusCount: todaysFocusCount,
                compact: false,
                toggleCompact: {
                    isTimerAlwaysOnTop = true
                    isTimerCompact = true
                },
                isAlwaysOnTop: isTimerAlwaysOnTop,
                toggleAlwaysOnTop: {
                    isTimerAlwaysOnTop.toggle()
                }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider()

            if isTaskSidebarExpanded {
                TaskSidebarView(
                    tasks: openTasks,
                    activeTask: activeTask,
                    addTask: addTask,
                    activate: activate,
                    complete: complete,
                    remove: remove,
                    collapse: {
                        withAnimation(.snappy) {
                            isTaskSidebarExpanded = false
                        }
                    }
                )
                .frame(width: 288)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                CollapsedTaskRailView(
                    activeTask: activeTask,
                    openTaskCount: openTasks.count,
                    expand: {
                        withAnimation(.snappy) {
                            isTaskSidebarExpanded = true
                        }
                    }
                )
                .frame(width: 60)
                .transition(.opacity)
            }
        }
    }

    private var compactTimerContent: some View {
        TimerDashboardView(
            store: store,
            todaysFocusCount: todaysFocusCount,
            compact: true,
            toggleCompact: {
                isTimerCompact = false
                isTimerAlwaysOnTop = false
            },
            isAlwaysOnTop: isTimerAlwaysOnTop,
            toggleAlwaysOnTop: {
                isTimerAlwaysOnTop.toggle()
            }
        )
        .frame(width: 316, height: 316)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.quaternary.opacity(0.55), lineWidth: 1)
        }
    }

    private func addTask(_ title: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            return
        }

        let task = TaskItem(title: trimmedTitle, isActive: true)
        tasks.forEach { $0.isActive = false }
        modelContext.insert(task)
        try? modelContext.save()
    }

    private func activate(_ task: TaskItem) {
        tasks.forEach { $0.isActive = $0 === task }
        try? modelContext.save()
    }

    private func complete(_ task: TaskItem) {
        let wasActive = task.isActive
        task.isDone = true
        task.isActive = false
        if wasActive {
            tasks.first { $0 !== task && !$0.isDone }?.isActive = true
        }
        try? modelContext.save()
    }

    private func remove(_ task: TaskItem) {
        modelContext.delete(task)
        try? modelContext.save()
    }
}

private extension ContentView {
    var windowMode: WindowMode {
        isCompactTimerVisible ? .compact : .normal
    }
}

private enum WindowMode: Equatable {
    case normal
    case compact

    var contentSize: NSSize {
        switch self {
        case .normal:
            return NSSize(width: 780, height: 620)
        case .compact:
            return NSSize(width: 316, height: 316)
        }
    }
}

enum MainWindow {
    static let identifier = NSUserInterfaceItemIdentifier("PomoBarMainWindow")

    static func mark(_ window: NSWindow) {
        window.identifier = identifier
        window.title = "PomoBar"
    }

    static func presentExisting() -> Bool {
        guard let window = NSApp.windows.first(where: { $0.identifier == identifier }) else {
            return false
        }

        present(window)
        return true
    }

    static func present(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.deminiaturize(nil)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }
}

private struct WindowConfigurator: NSViewRepresentable {
    let mode: WindowMode
    let isAlwaysOnTop: Bool

    func makeNSView(context: Context) -> NSView {
        NSView()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            guard let window = nsView.window else {
                return
            }

            MainWindow.mark(window)
            window.delegate = context.coordinator
            window.level = isAlwaysOnTop ? .floating : .normal
            var collectionBehavior = window.collectionBehavior
            if isAlwaysOnTop {
                collectionBehavior.insert(.canJoinAllSpaces)
                collectionBehavior.insert(.fullScreenAuxiliary)
            } else {
                collectionBehavior.remove(.canJoinAllSpaces)
                collectionBehavior.remove(.fullScreenAuxiliary)
            }
            window.collectionBehavior = collectionBehavior
            configureChrome(for: mode, in: window, coordinator: context.coordinator)

            guard context.coordinator.mode != mode else {
                return
            }

            context.coordinator.mode = mode
            resize(window, to: mode.contentSize)
        }
    }

    private func resize(_ window: NSWindow, to contentSize: NSSize) {
        guard !window.contentViewSize.isClose(to: contentSize) else {
            return
        }

        window.setContentSize(contentSize)
    }

    private func configureChrome(for mode: WindowMode, in window: NSWindow, coordinator: Coordinator) {
        let isCompact = mode == .compact
        if coordinator.normalStyleMask == nil {
            coordinator.normalStyleMask = window.styleMask
            coordinator.normalHasShadow = window.hasShadow
            coordinator.normalBackgroundColor = window.backgroundColor
            coordinator.normalIsOpaque = window.isOpaque
        }

        window.titleVisibility = isCompact ? .hidden : .visible
        window.isMovableByWindowBackground = isCompact

        if isCompact {
            window.styleMask = [.borderless]
            window.hasShadow = true
            window.isOpaque = false
            window.backgroundColor = .clear
        } else if let normalStyleMask = coordinator.normalStyleMask {
            window.styleMask = normalStyleMask
            window.hasShadow = coordinator.normalHasShadow
            window.isOpaque = coordinator.normalIsOpaque
            window.backgroundColor = coordinator.normalBackgroundColor ?? .windowBackgroundColor
        }

        window.titlebarAppearsTransparent = isCompact
        window.contentView?.wantsLayer = true
        window.contentView?.layer?.cornerRadius = isCompact ? 8 : 0
        window.contentView?.layer?.masksToBounds = isCompact

        [
            window.standardWindowButton(.closeButton),
            window.standardWindowButton(.miniaturizeButton),
            window.standardWindowButton(.zoomButton)
        ].forEach { button in
            button?.isHidden = isCompact
        }
    }

    final class Coordinator: NSObject, NSWindowDelegate {
        var mode: WindowMode?
        var normalStyleMask: NSWindow.StyleMask?
        var normalHasShadow = true
        var normalBackgroundColor: NSColor?
        var normalIsOpaque = true

        func windowShouldClose(_ sender: NSWindow) -> Bool {
            sender.orderOut(nil)
            return false
        }
    }
}

private extension NSWindow {
    var contentViewSize: NSSize {
        contentRect(forFrameRect: frame).size
    }
}

private extension NSSize {
    func isClose(to other: NSSize) -> Bool {
        abs(width - other.width) < 1 && abs(height - other.height) < 1
    }
}

extension Notification.Name {
    static let showSettings = Notification.Name("showSettings")
}

private enum MainContentMode: String {
    case timer
    case settings
}

#Preview {
    ContentView(store: PomodoroStore())
        .modelContainer(for: [TaskItem.self, FocusSession.self], inMemory: true)
}
