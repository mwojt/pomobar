//
//  TaskItem.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation
import SwiftData

@Model
final class TaskItem {
    var title: String
    var createdAt: Date
    var isActive: Bool
    var isDone: Bool
    var completedFocusCount: Int

    @Relationship(deleteRule: .nullify, inverse: \FocusSession.task)
    var sessions: [FocusSession]

    init(
        title: String,
        createdAt: Date = .now,
        isActive: Bool = false,
        isDone: Bool = false,
        completedFocusCount: Int = 0,
        sessions: [FocusSession] = []
    ) {
        self.title = title
        self.createdAt = createdAt
        self.isActive = isActive
        self.isDone = isDone
        self.completedFocusCount = completedFocusCount
        self.sessions = sessions
    }
}
