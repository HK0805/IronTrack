//
//  SettingsView.swift
//  5x5-ios
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Workout") {
                    Toggle("Enable Warm-Up Sets", isOn: binding(\.warmupsEnabled))
                    Toggle("Quick Logging Mode", isOn: binding(\.quickLoggingEnabled))
                }

                Section("Barbell") {
                    Stepper(
                        "Bar Weight: \(viewModel.settings.barWeight.formatted()) kg",
                        value: binding(\.barWeight),
                        in: 5...25,
                        step: 2.5
                    )
                }

                Section("Available Plates") {
                    ForEach(viewModel.commonPlateOptions, id: \.self) { plate in
                        Toggle(
                            "\(plate.formatted()) kg",
                            isOn: Binding(
                                get: { viewModel.isPlateEnabled(plate) },
                                set: { viewModel.setPlate(plate, enabled: $0) }
                            )
                        )
                    }
                }

                Section("Notifications") {
                    Toggle("Workout Reminder", isOn: binding(\.workoutReminderEnabled))
                    Toggle("Missed Workout Reminder", isOn: binding(\.missedWorkoutReminderEnabled))
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func binding<Value>(_ keyPath: WritableKeyPath<AppSettings, Value>) -> Binding<Value> {
        Binding(
            get: { viewModel.settings[keyPath: keyPath] },
            set: { viewModel.settings[keyPath: keyPath] = $0 }
        )
    }
}

#Preview {
    SettingsView()
}
