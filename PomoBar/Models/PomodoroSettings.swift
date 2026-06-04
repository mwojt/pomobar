//
//  PomodoroSettings.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation

struct PomodoroSettings: Equatable, Sendable {
    var focusMinutes: Int
    var shortBreakMinutes: Int
    var longBreakMinutes: Int
    var sessionsBeforeLongBreak: Int

    static let standard = PomodoroSettings(
        focusMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
        sessionsBeforeLongBreak: 4
    )

    private enum Key {
        static let focusMinutes = "focusMinutes"
        static let shortBreakMinutes = "shortBreakMinutes"
        static let longBreakMinutes = "longBreakMinutes"
        static let sessionsBeforeLongBreak = "sessionsBeforeLongBreak"
    }

    func durationSeconds(for phase: TimerPhase) -> Int {
        switch phase {
        case .focus:
            focusMinutes * 60
        case .shortBreak:
            shortBreakMinutes * 60
        case .longBreak:
            longBreakMinutes * 60
        }
    }

    func save(to defaults: UserDefaults = .standard) {
        defaults.set(focusMinutes, forKey: Key.focusMinutes)
        defaults.set(shortBreakMinutes, forKey: Key.shortBreakMinutes)
        defaults.set(longBreakMinutes, forKey: Key.longBreakMinutes)
        defaults.set(sessionsBeforeLongBreak, forKey: Key.sessionsBeforeLongBreak)
    }

    static func load(from defaults: UserDefaults = .standard) -> PomodoroSettings {
        PomodoroSettings(
            focusMinutes: positiveValue(forKey: Key.focusMinutes, in: defaults) ?? standard.focusMinutes,
            shortBreakMinutes: positiveValue(forKey: Key.shortBreakMinutes, in: defaults) ?? standard.shortBreakMinutes,
            longBreakMinutes: positiveValue(forKey: Key.longBreakMinutes, in: defaults) ?? standard.longBreakMinutes,
            sessionsBeforeLongBreak: positiveValue(forKey: Key.sessionsBeforeLongBreak, in: defaults)
                ?? standard.sessionsBeforeLongBreak
        )
    }

    private static func positiveValue(forKey key: String, in defaults: UserDefaults) -> Int? {
        guard defaults.object(forKey: key) != nil else {
            return nil
        }

        let value = defaults.integer(forKey: key)
        return value > 0 ? value : nil
    }
}
