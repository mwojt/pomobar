//
//  PomodoroCompletionEvent.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation

struct PomodoroCompletionEvent: Identifiable, Equatable {
    let id = UUID()
    let completedPhase: TimerPhase
    let nextPhase: TimerPhase
    let durationSeconds: Int
    let completedAt: Date
}
