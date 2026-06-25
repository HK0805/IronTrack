//
//  Workout.swift
//  5x5-ios
//

import Foundation

struct Workout: Identifiable, Codable, Hashable {
    let id: UUID
    var type: WorkoutType
    var title: String
    var exercises: [Exercise]
    var scheduledDate: Date

    init(
        id: UUID = UUID(),
        type: WorkoutType,
        title: String,
        exercises: [Exercise],
        scheduledDate: Date = .now
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.exercises = exercises
        self.scheduledDate = scheduledDate
    }
}

extension Workout {
    static let sample = Workout(
        type: .workoutA,
        title: "Strong 5x5 A",
        exercises: [
            .squat,
            .benchPress,
            .barbellRow
        ]
    )
}
