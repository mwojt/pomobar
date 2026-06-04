//
//  SessionRecorder.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation
import SwiftData

enum SessionRecorder {
    static func recordFocusSession(
        task: TaskItem?,
        durationSeconds: Int,
        completedAt: Date,
        context: ModelContext
    ) throws {
        let session = FocusSession(
            completedAt: completedAt,
            durationSeconds: durationSeconds,
            task: task
        )

        task?.completedFocusCount += 1
        context.insert(session)
        try context.save()
    }
}
