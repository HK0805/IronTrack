//
//  WorkoutHistoryStore.swift
//  5x5-ios
//

import Foundation
import Combine

final class WorkoutHistoryStore: ObservableObject {
    static let shared = WorkoutHistoryStore()

    @Published private(set) var records: [WorkoutRecord]

    private let defaults: UserDefaults
    private let storageKey = "workout_history_store.records"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([WorkoutRecord].self, from: data)
        {
            self.records = decoded.sorted { $0.date > $1.date }
        } else {
            self.records = []
        }
    }

    func append(_ newRecords: [WorkoutRecord]) {
        records.insert(contentsOf: newRecords.sorted { $0.date > $1.date }, at: 0)
        persist()
    }

    func groupedByExercise() -> [(exerciseName: String, records: [WorkoutRecord])] {
        let grouped = Dictionary(grouping: records, by: \.exerciseName)

        return grouped
            .map { key, value in
                (exerciseName: key, records: value.sorted { $0.date > $1.date })
            }
            .sorted { $0.exerciseName < $1.exerciseName }
    }

    var workoutDates: [Date] {
        records.map(\.date)
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(records) else {
            return
        }

        defaults.set(data, forKey: storageKey)
        NotificationCenter.default.post(name: .trainingStateDidChange, object: nil)
    }
}
