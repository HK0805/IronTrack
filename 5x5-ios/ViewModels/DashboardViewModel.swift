//
//  DashboardViewModel.swift
//  5x5-ios
//

import Foundation
import Combine

final class DashboardViewModel: ObservableObject {
    @Published private(set) var nextWorkout: Workout
    @Published private(set) var recentBodyweight: BodyweightEntry
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var insightMessages: [String] = []

    private let workoutEngine: WorkoutEngine
    private let bodyweightStore: BodyweightStore
    private let insightsEngine: InsightsEngine
    private var cancellables = Set<AnyCancellable>()

    init(
        nextWorkout: Workout = WorkoutEngine.shared.nextWorkout(),
        recentBodyweight: BodyweightEntry = BodyweightStore.shared.entries.last ?? BodyweightEntry(weight: 72.5),
        workoutEngine: WorkoutEngine = .shared,
        bodyweightStore: BodyweightStore = .shared,
        insightsEngine: InsightsEngine = .shared
    ) {
        self.nextWorkout = nextWorkout
        self.recentBodyweight = recentBodyweight
        self.workoutEngine = workoutEngine
        self.bodyweightStore = bodyweightStore
        self.insightsEngine = insightsEngine

        refresh()

        NotificationCenter.default.publisher(for: .trainingStateDidChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)
    }

    var welcomeTitle: String {
        "Ready for your next lift?"
    }

    var nextWorkoutSummary: String {
        nextWorkout.exercises.map(\.name).joined(separator: " • ")
    }

    var nextWorkoutLabel: String {
        "Today's focus: \(nextWorkout.title)"
    }

    var streakLabel: String {
        "\(streakCount) session streak"
    }

    private func refresh() {
        nextWorkout = workoutEngine.nextWorkout()
        recentBodyweight = bodyweightStore.entries.last ?? BodyweightEntry(weight: 72.5)
        streakCount = workoutEngine.currentStreak
        let insight = insightsEngine.generateInsights()
        insightMessages = Array((insight.progressMessages + insight.failureAlerts).prefix(3))
    }
}
