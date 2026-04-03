//
//  AppSettingsStore.swift
//  5x5-ios
//

import Foundation
import Combine

final class AppSettingsStore: ObservableObject {
    static let shared = AppSettingsStore()

    @Published private(set) var settings: AppSettings

    private let defaults: UserDefaults
    private let storageKey = "app_settings_store.snapshot"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode(AppSettings.self, from: data)
        {
            self.settings = decoded
        } else {
            self.settings = .default
        }
    }

    func update(_ mutate: (inout AppSettings) -> Void) {
        var updated = settings
        mutate(&updated)
        settings = updated
        persist()
    }

    func save(_ settings: AppSettings) {
        self.settings = settings
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(settings) else {
            return
        }

        defaults.set(data, forKey: storageKey)
        NotificationCenter.default.post(name: .trainingStateDidChange, object: nil)
    }
}
