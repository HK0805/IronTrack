//
//  InsightsEngine.swift
//  5x5-ios
//

import Foundation

struct WeeklyInsightSummary {
    let weeklySummary: String
    let progressMessages: [String]
    let failureAlerts: [String]
}

final class InsightsEngine {
    static let shared = InsightsEngine()

    private let historyStore: WorkoutHistoryStore
    private let workoutEngine: WorkoutEngine

    init(
        historyStore: WorkoutHistoryStore = .shared,
        workoutEngine: WorkoutEngine = .shared
    ) {
        self.historyStore = historyStore
        self.workoutEngine = workoutEngine
    }

    func generateInsights() -> WeeklyInsightSummary {
        let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        let weeklyRecords = historyStore.records.filter { $0.date >= oneWeekAgo }

        let progressedExerciseCount = Set(weeklyRecords.filter(\.isPersonalRecord).map(\.exerciseKey)).count
        let failedExercises = Dictionary(grouping: weeklyRecords.filter { $0.feedback == .failed }, by: \.exerciseName)
            .filter { $0.value.count >= 2 }
            .map(\.key)
            .sorted()

        let summary = "You progressed \(progressedExerciseCount) exercises this week"

        var progressMessages: [String] = []
        if progressedExerciseCount > 0 {
            progressMessages.append(summary)
        }

        if workoutEngine.currentStreak >= 2 {
            progressMessages.append("Consistency is improving")
        }

        let failureAlerts = failedExercises.map {
            "You failed \($0.lowercased()) twice — consider deload"
        }

        let weeklySummary: String
        if weeklyRecords.isEmpty {
            weeklySummary = "No workouts logged this week yet."
        } else {
            weeklySummary = summary
        }

        return WeeklyInsightSummary(
            weeklySummary: weeklySummary,
            progressMessages: progressMessages,
            failureAlerts: failureAlerts
        )
    }
}
