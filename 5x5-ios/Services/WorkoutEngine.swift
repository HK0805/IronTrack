//
//  WorkoutEngine.swift
//  5x5-ios
//

import Foundation

extension Notification.Name {
    static let trainingStateDidChange = Notification.Name("trainingStateDidChange")
}

struct WorkoutCompletionSnapshot: Codable {
    let type: WorkoutType
    let completedAt: Date
}

final class WorkoutEngine {
    static let shared = WorkoutEngine()

    private let defaults: UserDefaults
    private let lastWorkoutKey = "workout_engine.last_completed_workout"
    private let historyStore: WorkoutHistoryStore

    init(defaults: UserDefaults = .standard, historyStore: WorkoutHistoryStore = .shared) {
        self.defaults = defaults
        self.historyStore = historyStore
    }

    var lastCompletedWorkout: WorkoutCompletionSnapshot? {
        guard let data = defaults.data(forKey: lastWorkoutKey) else {
            return nil
        }

        return try? JSONDecoder().decode(WorkoutCompletionSnapshot.self, from: data)
    }

    func nextWorkout() -> Workout {
        let nextType: WorkoutType

        if let lastCompletedWorkout {
            nextType = lastCompletedWorkout.type == .workoutA ? .workoutB : .workoutA
        } else {
            nextType = .workoutA
        }

        return workout(for: nextType)
    }

    func workout(for type: WorkoutType) -> Workout {
        let exercises: [Exercise]

        switch type {
        case .workoutA:
            exercises = [.squat, .benchPress, .barbellRow]
        case .workoutB:
            exercises = [.squat, .overheadPress, .deadlift]
        }

        return Workout(
            type: type,
            title: "Strong 5x5 \(type.rawValue)",
            exercises: exercises
        )
    }

    func complete(workout: Workout) {
        let snapshot = WorkoutCompletionSnapshot(type: workout.type, completedAt: .now)

        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: lastWorkoutKey)
        }

        NotificationCenter.default.post(name: .trainingStateDidChange, object: nil)
    }

    var currentStreak: Int {
        let distinctDays = Array(Set(historyStore.workoutDates.map { Calendar.current.startOfDay(for: $0) }))
            .sorted(by: >)

        guard let latestDay = distinctDays.first else {
            return 0
        }

        let daysSinceLatest = Calendar.current.dateComponents([.day], from: latestDay, to: Calendar.current.startOfDay(for: .now)).day ?? 0
        guard daysSinceLatest < 3 else {
            return 0
        }

        var streak = 1
        var previousDay = latestDay

        for day in distinctDays.dropFirst() {
            let gap = Calendar.current.dateComponents([.day], from: day, to: previousDay).day ?? 0

            if gap <= 2 {
                streak += 1
                previousDay = day
            } else {
                break
            }
        }

        return streak
    }
}
