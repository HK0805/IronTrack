//
//  ProgressViewModel.swift
//  5x5-ios
//

import Foundation
import Combine

final class ProgressViewModel: ObservableObject {
    @Published private(set) var bodyweightEntries: [BodyweightEntry] = []
    @Published private(set) var weeklySummary: String = ""
    @Published private(set) var messages: [String] = []
    @Published var bodyweightInput: String = ""

    private let bodyweightStore: BodyweightStore
    private let insightsEngine: InsightsEngine
    private var cancellables = Set<AnyCancellable>()

    init(
        bodyweightStore: BodyweightStore = .shared,
        insightsEngine: InsightsEngine = .shared
    ) {
        self.bodyweightStore = bodyweightStore
        self.insightsEngine = insightsEngine
        refresh()

        bodyweightStore.$entries
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refresh()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .trainingStateDidChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshInsights()
            }
            .store(in: &cancellables)
    }

    func logBodyweight() {
        guard let weight = Double(bodyweightInput), weight > 0 else {
            return
        }

        bodyweightStore.log(weight: weight)
        bodyweightInput = ""
    }

    private func refresh() {
        bodyweightEntries = bodyweightStore.entries
        refreshInsights()
    }

    private func refreshInsights() {
        let insight = insightsEngine.generateInsights()
        weeklySummary = insight.weeklySummary
        messages = insight.progressMessages + insight.failureAlerts
    }
}
