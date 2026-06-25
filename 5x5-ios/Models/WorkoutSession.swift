//
//  WorkoutSession.swift
//  5x5-ios
//

import Foundation

struct WorkoutSession: Identifiable, Codable, Hashable {
    let id: UUID
    var workout: Workout
    var performedAt: Date
    var setsByExercise: [String: [SetEntry]]
    var feedbackByExercise: [String: ExerciseFeedback]

    init(
        id: UUID = UUID(),
        workout: Workout,
        performedAt: Date = .now,
        setsByExercise: [String: [SetEntry]] = [:],
        feedbackByExercise: [String: ExerciseFeedback] = [:]
    ) {
        self.id = id
        self.workout = workout
        self.performedAt = performedAt
        self.setsByExercise = setsByExercise
        self.feedbackByExercise = feedbackByExercise
    }
}
