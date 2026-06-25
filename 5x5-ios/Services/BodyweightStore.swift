//
//  BodyweightStore.swift
//  5x5-ios
//

import Foundation
import Combine

final class BodyweightStore: ObservableObject {
    static let shared = BodyweightStore()

    @Published private(set) var entries: [BodyweightEntry]

    private let defaults: UserDefaults
    private let storageKey = "bodyweight_store.entries"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([BodyweightEntry].self, from: data)
        {
            self.entries = decoded.sorted { $0.date < $1.date }
        } else {
            self.entries = []
        }
    }

    func log(weight: Double, date: Date = .now) {
        entries.append(BodyweightEntry(date: date, weight: weight))
        entries.sort { $0.date < $1.date }
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(entries) else {
            return
        }

        defaults.set(data, forKey: storageKey)
        NotificationCenter.default.post(name: .trainingStateDidChange, object: nil)
    }
}
