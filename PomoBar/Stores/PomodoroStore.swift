//
//  PomodoroStore.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation
import Combine

final class PomodoroStore: ObservableObject {
    @Published private(set) var phase: TimerPhase
    @Published private(set) var status: TimerStatus
    @Published private(set) var remainingSeconds: Int
    @Published private(set) var completedFocusSessions: Int
    @Published private(set) var focusStreak: Int
    @Published private(set) var nextPhase: TimerPhase
    @Published private(set) var lastCompletedPhase: TimerPhase?
    @Published private(set) var completionEvent: PomodoroCompletionEvent?

    private(set) var settings: PomodoroSettings
    var completionHandler: ((PomodoroCompletionEvent) -> Void)?

    private let usesAutomaticTicker: Bool
    private var ticker: AnyCancellable?

    init(settings: PomodoroSettings = .standard, usesAutomaticTicker: Bool = false) {
        self.settings = settings
        self.usesAutomaticTicker = usesAutomaticTicker
        self.phase = .focus
        self.status = .idle
        self.remainingSeconds = settings.durationSeconds(for: .focus)
        self.completedFocusSessions = 0
        self.focusStreak = 0
        self.nextPhase = .shortBreak
    }

    var durationSeconds: Int {
        settings.durationSeconds(for: phase)
    }

    var progress: Double {
        guard durationSeconds > 0 else {
            return 0
        }

        return 1 - (Double(remainingSeconds) / Double(durationSeconds))
    }

    var formattedRemainingTime: String {
        Self.format(seconds: remainingSeconds)
    }

    var menuBarTitle: String {
        switch status {
        case .idle, .running, .paused:
            formattedRemainingTime
        case .completed:
            "Done"
        }
    }

    var primaryActionTitle: String {
        status == .running ? "Pause" : "Start"
    }

    var primaryActionImage: String {
        status == .running ? "pause.fill" : "play.fill"
    }

    func updateSettings(_ settings: PomodoroSettings) {
        self.settings = settings
        settings.save()

        if status == .idle || status == .completed {
            remainingSeconds = settings.durationSeconds(for: phase)
        } else {
            remainingSeconds = min(remainingSeconds, settings.durationSeconds(for: phase))
        }
    }

    func start() {
        if status == .completed {
            beginNextInterval()
        }

        status = .running
        startTickerIfNeeded()
    }

    func pause() {
        guard status == .running else {
            return
        }

        status = .paused
        stopTicker()
    }

    func toggleRunning() {
        if status == .running {
            pause()
        } else {
            start()
        }
    }

    func reset() {
        status = .idle
        lastCompletedPhase = nil
        completionEvent = nil
        remainingSeconds = settings.durationSeconds(for: phase)
        stopTicker()
    }

    func skip() {
        let destination: TimerPhase = status == .completed ? nextPhase : suggestedNextPhase(after: phase)
        skip(to: destination)
    }

    func skip(to phase: TimerPhase) {
        self.phase = phase
        status = .idle
        lastCompletedPhase = nil
        completionEvent = nil
        nextPhase = suggestedNextPhase(after: phase)
        remainingSeconds = settings.durationSeconds(for: phase)
        stopTicker()
    }

    func beginNextInterval() {
        phase = nextPhase
        status = .idle
        lastCompletedPhase = nil
        completionEvent = nil
        nextPhase = suggestedNextPhase(after: phase)
        remainingSeconds = settings.durationSeconds(for: phase)
        stopTicker()
    }

    func advance(by seconds: Int, now: Date = .now) {
        guard status == .running, seconds > 0 else {
            return
        }

        remainingSeconds = max(0, remainingSeconds - seconds)

        if remainingSeconds == 0 {
            completeCurrentInterval(now: now)
        }
    }

    static func format(seconds: Int) -> String {
        let clampedSeconds = max(0, seconds)
        return String(format: "%02d:%02d", clampedSeconds / 60, clampedSeconds % 60)
    }

    private func completeCurrentInterval(now: Date) {
        let completedPhase = phase
        let completedDuration = settings.durationSeconds(for: completedPhase)

        if completedPhase == .focus {
            completedFocusSessions += 1
            focusStreak += 1
        } else if completedPhase == .longBreak {
            focusStreak = 0
        }

        status = .completed
        lastCompletedPhase = completedPhase
        nextPhase = suggestedNextPhase(after: completedPhase)
        let event = PomodoroCompletionEvent(
            completedPhase: completedPhase,
            nextPhase: nextPhase,
            durationSeconds: completedDuration,
            completedAt: now
        )
        completionEvent = event
        completionHandler?(event)
        stopTicker()
    }

    private func suggestedNextPhase(after completedPhase: TimerPhase) -> TimerPhase {
        switch completedPhase {
        case .focus:
            focusStreak > 0 && focusStreak.isMultiple(of: settings.sessionsBeforeLongBreak) ? .longBreak : .shortBreak
        case .shortBreak, .longBreak:
            .focus
        }
    }

    private func startTickerIfNeeded() {
        guard usesAutomaticTicker, ticker == nil else {
            return
        }

        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.advance(by: 1)
            }
    }

    private func stopTicker() {
        ticker?.cancel()
        ticker = nil
    }
}
