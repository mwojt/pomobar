//
//  TimerPhase.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation

enum TimerPhase: String, CaseIterable, Identifiable, Sendable {
    case focus
    case shortBreak
    case longBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus:
            "Focus"
        case .shortBreak:
            "Short Break"
        case .longBreak:
            "Long Break"
        }
    }

    var shortTitle: String {
        switch self {
        case .focus:
            "Focus"
        case .shortBreak:
            "Break"
        case .longBreak:
            "Long"
        }
    }

    var systemImage: String {
        switch self {
        case .focus:
            "target"
        case .shortBreak:
            "cup.and.saucer"
        case .longBreak:
            "sparkles"
        }
    }
}
