//
//  ExerciseFeedback.swift
//  5x5-ios
//

import Foundation

enum ExerciseFeedback: String, Codable, CaseIterable, Identifiable {
    case easy = "Easy"
    case moderate = "Moderate"
    case hard = "Hard"
    case failed = "Failed"

    var id: String { rawValue }
}
