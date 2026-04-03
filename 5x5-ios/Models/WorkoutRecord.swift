//
//  WorkoutRecord.swift
//  5x5-ios
//

import Foundation

struct WorkoutRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    let workoutType: WorkoutType
    let exerciseKey: String
    let exerciseName: String
    let weight: Double
    let reps: Int
    let feedback: ExerciseFeedback
    let notes: String
    let isPersonalRecord: Bool
    let didDeload: Bool

    init(
        id: UUID = UUID(),
        date: Date = .now,
        workoutType: WorkoutType,
        exerciseKey: String,
        exerciseName: String,
        weight: Double,
        reps: Int,
        feedback: ExerciseFeedback,
        notes: String,
        isPersonalRecord: Bool,
        didDeload: Bool
    ) {
        self.id = id
        self.date = date
        self.workoutType = workoutType
        self.exerciseKey = exerciseKey
        self.exerciseName = exerciseName
        self.weight = weight
        self.reps = reps
        self.feedback = feedback
        self.notes = notes
        self.isPersonalRecord = isPersonalRecord
        self.didDeload = didDeload
    }
}
