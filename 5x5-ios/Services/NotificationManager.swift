//
//  NotificationManager.swift
//  5x5-ios
//

import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()

    private let historyStore: WorkoutHistoryStore

    init(historyStore: WorkoutHistoryStore = .shared) {
        self.historyStore = historyStore
    }

    func requestAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
        }
    }

    func refreshNotifications(using settings: AppSettings) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["workout-reminder", "missed-workout-reminder"])

        if settings.workoutReminderEnabled {
            requestAuthorizationIfNeeded()
            let content = UNMutableNotificationContent()
            content.title = "Workout Reminder"
            content.body = "Time to keep your StrongLifts streak moving."
            content.sound = .default

            var date = DateComponents()
            date.hour = 18
            date.minute = 0

            let request = UNNotificationRequest(
                identifier: "workout-reminder",
                content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
            )

            center.add(request, withCompletionHandler: nil)
        }

        if settings.missedWorkoutReminderEnabled {
            requestAuthorizationIfNeeded()
            let content = UNMutableNotificationContent()
            content.title = "Missed Workout Reminder"
            content.body = "You are due for your next session. A short workout keeps momentum going."
            content.sound = .default

            let lastWorkoutDate = historyStore.records.first?.date ?? .now
            let reminderDate = Calendar.current.date(byAdding: .day, value: 3, to: lastWorkoutDate) ?? .now
            let components = Calendar.current.dateComponents([.year, .month, .day], from: reminderDate)
            var date = DateComponents()
            date.year = components.year
            date.month = components.month
            date.day = components.day
            date.hour = 20
            date.minute = 0

            let request = UNNotificationRequest(
                identifier: "missed-workout-reminder",
                content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: date, repeats: false)
            )

            center.add(request, withCompletionHandler: nil)
        }
    }
}
