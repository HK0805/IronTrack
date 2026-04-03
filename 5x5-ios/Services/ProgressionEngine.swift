//
//  ProgressionEngine.swift
//  5x5-ios
//

import Foundation

struct WeightSuggestion {
    let weight: Double
    let note: String
}

struct ExerciseUpdateResult {
    let exercise: Exercise
    let suggestedWeight: Double
    let didSetNewRecord: Bool
    let didApplyDeload: Bool
    let message: String?
}

private struct ExerciseProgressState: Codable {
    var currentWorkingWeight: Double
    var failureCount: Int
    var personalRecord: Double
    var lastCompletedWeight: Double?
    var lastFeedback: ExerciseFeedback?
}

private struct ProgressionSnapshot: Codable {
    var exercises: [String: ExerciseProgressState]
}

final class ProgressionEngine {
    static let shared = ProgressionEngine()

    private let defaults: UserDefaults
    private let storageKey = "progression_engine.snapshot"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func suggestedWeight(for exercise: Exercise) -> WeightSuggestion {
        let state = progressState(for: exercise)
        let note: String

        switch state.lastFeedback {
        case .hard:
            note = "Hard last time, using a smaller bump."
        case .failed:
            note = "Failed last time, holding weight steady."
        case .easy, .moderate:
            note = "Progressing from your last successful session."
        case nil:
            note = "Starting weight."
        }

        return WeightSuggestion(weight: state.currentWorkingWeight, note: note)
    }

    func personalRecord(for exercise: Exercise) -> Double {
        progressState(for: exercise).personalRecord
    }

    func failureCount(for exercise: Exercise) -> Int {
        progressState(for: exercise).failureCount
    }

    @discardableResult
    func applyFeedback(
        _ feedback: ExerciseFeedback,
        for exercise: Exercise,
        completedWeight: Double
    ) -> ExerciseUpdateResult {
        var snapshot = loadSnapshot()
        var state = snapshot.exercises[exercise.key] ?? defaultState(for: exercise)
        let normalizedWeight = roundWeight(completedWeight)
        let previousPR = state.personalRecord

        if normalizedWeight > state.personalRecord {
            state.personalRecord = normalizedWeight
        }

        var didApplyDeload = false
        var message: String?

        switch feedback {
        case .easy, .moderate:
            state.failureCount = 0
            state.currentWorkingWeight = roundWeight(normalizedWeight + exercise.defaultIncrement)
        case .hard:
            state.failureCount = 0
            state.currentWorkingWeight = roundWeight(normalizedWeight + (exercise.defaultIncrement / 2))
        case .failed:
            state.failureCount += 1

            if state.failureCount >= 2 {
                state.currentWorkingWeight = roundWeight(normalizedWeight * 0.9)
                state.failureCount = 0
                didApplyDeload = true
                message = "Deload applied to help recovery and progression"
            } else {
                state.currentWorkingWeight = normalizedWeight
            }
        }

        state.lastCompletedWeight = normalizedWeight
        state.lastFeedback = feedback
        snapshot.exercises[exercise.key] = state
        save(snapshot)

        let didSetNewRecord = normalizedWeight > previousPR
        if didSetNewRecord && message == nil {
            message = "New Record!"
        } else if didSetNewRecord, let existingMessage = message {
            message = "New Record! \(existingMessage)"
        }

        return ExerciseUpdateResult(
            exercise: exercise,
            suggestedWeight: state.currentWorkingWeight,
            didSetNewRecord: didSetNewRecord,
            didApplyDeload: didApplyDeload,
            message: message
        )
    }

    private func progressState(for exercise: Exercise) -> ExerciseProgressState {
        let snapshot = loadSnapshot()
        return snapshot.exercises[exercise.key] ?? defaultState(for: exercise)
    }

    private func defaultState(for exercise: Exercise) -> ExerciseProgressState {
        ExerciseProgressState(
            currentWorkingWeight: 20,
            failureCount: 0,
            personalRecord: 0,
            lastCompletedWeight: nil,
            lastFeedback: nil
        )
    }

    private func loadSnapshot() -> ProgressionSnapshot {
        guard
            let data = defaults.data(forKey: storageKey),
            let snapshot = try? JSONDecoder().decode(ProgressionSnapshot.self, from: data)
        else {
            return ProgressionSnapshot(exercises: [:])
        }

        return snapshot
    }

    private func save(_ snapshot: ProgressionSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else {
            return
        }

        defaults.set(data, forKey: storageKey)
    }

    private func roundWeight(_ weight: Double) -> Double {
        (weight * 2).rounded() / 2
    }
}
