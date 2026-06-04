//
//  NotificationService.swift
//  PomoBar
//
//  Created by Codex on 31/05/2026.
//

import Foundation
import UserNotifications

enum NotificationService {
    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func notifyCompletion(phase: TimerPhase, nextPhase: TimerPhase) {
        let content = UNMutableNotificationContent()
        content.title = "\(phase.title) complete"
        content.body = "Ready for \(nextPhase.title.lowercased())."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "pomodoro-complete-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
