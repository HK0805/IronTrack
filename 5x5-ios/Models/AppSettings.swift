//
//  AppSettings.swift
//  5x5-ios
//

import Foundation

struct AppSettings: Codable, Hashable {
    var warmupsEnabled: Bool
    var workoutReminderEnabled: Bool
    var missedWorkoutReminderEnabled: Bool
    var quickLoggingEnabled: Bool
    var barWeight: Double
    var availablePlates: [Double]

    static let `default` = AppSettings(
        warmupsEnabled: true,
        workoutReminderEnabled: false,
        missedWorkoutReminderEnabled: false,
        quickLoggingEnabled: true,
        barWeight: 20,
        availablePlates: [25, 20, 15, 10, 5, 2.5, 1.25]
    )
}
