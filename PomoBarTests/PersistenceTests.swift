//
//  PersistenceTests.swift
//  PomoBarTests
//
//  Created by Codex on 31/05/2026.
//

import Foundation
import SwiftData
import Testing
@testable import PomoBar

struct PersistenceTests {
    @Test func tasksSurviveModelReload() throws {
        let container = try inMemoryContainer()
        let context = ModelContext(container)
        context.insert(TaskItem(title: "Draft launch notes"))
        try context.save()

        let reloadedContext = ModelContext(container)
        let tasks = try reloadedContext.fetch(FetchDescriptor<TaskItem>())

        #expect(tasks.count == 1)
        #expect(tasks.first?.title == "Draft launch notes")
    }

    @Test func completedSessionStaysLinkedToTask() throws {
        let container = try inMemoryContainer()
        let context = ModelContext(container)
        let task = TaskItem(title: "Build timer")
        context.insert(task)
        try context.save()

        try SessionRecorder.recordFocusSession(
            task: task,
            durationSeconds: 1500,
            completedAt: Date(timeIntervalSince1970: 1_800_000_000),
            context: context
        )

        let sessions = try context.fetch(FetchDescriptor<FocusSession>())

        #expect(sessions.count == 1)
        #expect(sessions.first?.task?.title == "Build timer")
        #expect(task.completedFocusCount == 1)
    }

    @Test func settingsPersistToUserDefaults() {
        let suiteName = "PomoBar.tests.settings.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)

        let settings = PomodoroSettings(
            focusMinutes: 35,
            shortBreakMinutes: 7,
            longBreakMinutes: 20,
            sessionsBeforeLongBreak: 3
        )
        settings.save(to: defaults)

        #expect(PomodoroSettings.load(from: defaults) == settings)
    }

    private func inMemoryContainer() throws -> ModelContainer {
        let schema = Schema([TaskItem.self, FocusSession.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
