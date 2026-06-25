//
//  HistoryViewModel.swift
//  5x5-ios
//

import Foundation
import Combine

final class HistoryViewModel: ObservableObject {
    @Published private(set) var groupedHistory: [(exerciseName: String, records: [WorkoutRecord])] = []

    private let historyStore: WorkoutHistoryStore
    private var cancellables = Set<AnyCancellable>()

    init(historyStore: WorkoutHistoryStore = .shared) {
        self.historyStore = historyStore
        refresh()

        historyStore.$records
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)
    }

    private func refresh() {
        groupedHistory = historyStore.groupedByExercise()
    }
}
