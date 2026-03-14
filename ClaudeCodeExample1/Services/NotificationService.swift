//
//  NotificationService.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import Foundation
import UserNotifications

// MARK: - NotificationService

final class NotificationService {

    static let shared = NotificationService()
    private init() {}

    // MARK: Permission

    @discardableResult
    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    // MARK: Schedule

    /// Schedule (or reschedule) a reminder notification for the given item.
    /// Stores the notification identifier back on the item so it can be cancelled later.
    @MainActor
    func scheduleReminder(for item: TodoItem) async {
        guard let reminderDate = item.reminderDate, reminderDate > Date() else { return }

        // Cancel any previous notification for this item first
        if let existingID = item.reminderNotificationID {
            await cancelReminder(id: existingID)
        }

        let content = UNMutableNotificationContent()
        content.title = item.title
        content.body = item.notes.isEmpty ? "Reminder" : item.notes
        content.sound = .default
        content.badge = 1

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminderDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let identifier = "todo-\(item.id.uuidString)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        do {
            try await UNUserNotificationCenter.current().add(request)
            item.reminderNotificationID = identifier
        } catch {
            // Silently fail — notification permission may have been denied
        }
    }

    // MARK: Cancel

    func cancelReminder(id: String) async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    @MainActor
    func cancelReminderForItem(_ item: TodoItem) async {
        guard let id = item.reminderNotificationID else { return }
        await cancelReminder(id: id)
        item.reminderNotificationID = nil
    }
}
