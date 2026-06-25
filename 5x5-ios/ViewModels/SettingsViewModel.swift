//
//  SettingsViewModel.swift
//  5x5-ios
//

import Foundation
import Combine

final class SettingsViewModel: ObservableObject {
    @Published var settings: AppSettings

    let commonPlateOptions: [Double] = [25, 20, 15, 10, 5, 2.5, 1.25]

    private let settingsStore: AppSettingsStore
    private let notificationManager: NotificationManager
    private var cancellables = Set<AnyCancellable>()

    init(
        settingsStore: AppSettingsStore = .shared,
        notificationManager: NotificationManager = .shared
    ) {
        self.settingsStore = settingsStore
        self.notificationManager = notificationManager
        self.settings = settingsStore.settings

        $settings
            .dropFirst()
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] updatedSettings in
                self?.settingsStore.save(updatedSettings)
                self?.notificationManager.refreshNotifications(using: updatedSettings)
            }
            .store(in: &cancellables)

        settingsStore.$settings
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] stored in
                self?.settings = stored
            }
            .store(in: &cancellables)
    }

    func isPlateEnabled(_ plate: Double) -> Bool {
        settings.availablePlates.contains(plate)
    }

    func setPlate(_ plate: Double, enabled: Bool) {
        var next = settings

        if enabled {
            if !next.availablePlates.contains(plate) {
                next.availablePlates.append(plate)
            }
        } else {
            next.availablePlates.removeAll { $0 == plate }
        }

        next.availablePlates.sort(by: >)
        settings = next
    }
}
