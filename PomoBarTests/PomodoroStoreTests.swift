//
//  PomodoroStoreTests.swift
//  PomoBarTests
//
//  Created by Codex on 31/05/2026.
//

import Testing
@testable import PomoBar

struct PomodoroStoreTests {
    private let settings = PomodoroSettings(
        focusMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
        sessionsBeforeLongBreak: 4
    )

    @Test func startPauseResumeAndResetKeepExpectedTime() {
        let store = PomodoroStore(settings: settings)

        store.start()
        store.advance(by: 90)
        #expect(store.status == .running)
        #expect(store.remainingSeconds == 1410)

        store.pause()
        store.advance(by: 60)
        #expect(store.status == .paused)
        #expect(store.remainingSeconds == 1410)

        store.start()
        store.advance(by: 10)
        #expect(store.remainingSeconds == 1400)

        store.reset()
        #expect(store.status == .idle)
        #expect(store.phase == .focus)
        #expect(store.remainingSeconds == 1500)
    }

    @Test func completingFocusStopsAndRecordsPromptForShortBreak() {
        let store = PomodoroStore(settings: settings)

        store.start()
        store.advance(by: 1500)

        #expect(store.status == .completed)
        #expect(store.phase == .focus)
        #expect(store.lastCompletedPhase == .focus)
        #expect(store.nextPhase == .shortBreak)
        #expect(store.completedFocusSessions == 1)
        #expect(store.focusStreak == 1)
        #expect(store.remainingSeconds == 0)
    }

    @Test func breaksDoNotIncrementCompletedFocusSessions() {
        let store = PomodoroStore(settings: settings)

        store.skip(to: .shortBreak)
        store.start()
        store.advance(by: 300)

        #expect(store.status == .completed)
        #expect(store.lastCompletedPhase == .shortBreak)
        #expect(store.nextPhase == .focus)
        #expect(store.completedFocusSessions == 0)
    }

    @Test func fourthFocusSessionPromptsLongBreak() {
        let store = PomodoroStore(settings: settings)

        for _ in 0..<4 {
            store.skip(to: .focus)
            store.start()
            store.advance(by: 1500)
            store.beginNextInterval()
        }

        #expect(store.phase == .longBreak)
        #expect(store.completedFocusSessions == 4)
        #expect(store.focusStreak == 4)
        #expect(store.remainingSeconds == 900)
    }
}
