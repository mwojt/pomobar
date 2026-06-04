//
//  TimerStatus.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation

enum TimerStatus: Equatable, Sendable {
    case idle
    case running
    case paused
    case completed

    var title: String {
        switch self {
        case .idle:
            "Ready"
        case .running:
            "Running"
        case .paused:
            "Paused"
        case .completed:
            "Complete"
        }
    }
}
