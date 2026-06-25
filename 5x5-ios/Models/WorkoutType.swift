//
//  WorkoutType.swift
//  5x5-ios
//

import Foundation

enum WorkoutType: String, Codable, CaseIterable, Identifiable {
    case workoutA = "A"
    case workoutB = "B"

    var id: String { rawValue }

    var title: String {
        "Workout \(rawValue)"
    }
}
