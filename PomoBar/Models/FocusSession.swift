//
//  FocusSession.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation
import SwiftData

@Model
final class FocusSession {
    var completedAt: Date
    var durationSeconds: Int
    var task: TaskItem?

    init(completedAt: Date = .now, durationSeconds: Int, task: TaskItem? = nil) {
        self.completedAt = completedAt
        self.durationSeconds = durationSeconds
        self.task = task
    }
}
