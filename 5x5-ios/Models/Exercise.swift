//
//  Exercise.swift
//  5x5-ios
//

import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    let id: UUID
    let key: String
    let name: String
    let category: String

    init(id: UUID = UUID(), key: String? = nil, name: String, category: String) {
        self.id = id
        self.key = key ?? name.lowercased().replacingOccurrences(of: " ", with: "-")
        self.name = name
        self.category = category
    }
}

extension Exercise {
    var defaultIncrement: Double {
        switch key {
        case "squat", "deadlift":
            return 5
        default:
            return 2.5
        }
    }

    static let squat = Exercise(key: "squat", name: "Squat", category: "Lower Body")
    static let benchPress = Exercise(key: "bench-press", name: "Bench Press", category: "Upper Body")
    static let deadlift = Exercise(key: "deadlift", name: "Deadlift", category: "Posterior Chain")
    static let overheadPress = Exercise(key: "overhead-press", name: "Overhead Press", category: "Shoulders")
    static let barbellRow = Exercise(key: "barbell-row", name: "Barbell Row", category: "Back")

    static let defaultExercises: [Exercise] = [
        .squat,
        .benchPress,
        .deadlift,
        .overheadPress,
        .barbellRow
    ]
}
