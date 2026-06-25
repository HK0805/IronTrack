//
//  ExerciseNotesStore.swift
//  5x5-ios
//

import Foundation

final class ExerciseNotesStore {
    static let shared = ExerciseNotesStore()

    private let defaults: UserDefaults
    private let storageKey = "exercise_notes_store.notes"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func note(for exercise: Exercise) -> String {
        loadNotes()[exercise.key] ?? ""
    }

    func save(note: String, for exercise: Exercise) {
        var notes = loadNotes()
        notes[exercise.key] = note

        guard let data = try? JSONEncoder().encode(notes) else {
            return
        }

        defaults.set(data, forKey: storageKey)
    }

    private func loadNotes() -> [String: String] {
        guard
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([String: String].self, from: data)
        else {
            return [:]
        }

        return decoded
    }
}
