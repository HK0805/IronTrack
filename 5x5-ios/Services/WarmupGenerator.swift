//
//  WarmupGenerator.swift
//  5x5-ios
//

import Foundation

struct WarmupGenerator {
    func generateSets(for workingWeight: Double, barWeight: Double) -> [SetEntry] {
        let percentages: [(Double, Int)] = [(0.4, 10), (0.6, 5), (0.8, 3)]

        return percentages.map { percentage, reps in
            let rawWeight = max(barWeight, workingWeight * percentage)
            let weight = roundToNearestTwoPointFive(rawWeight)
            return SetEntry(reps: reps, weight: weight)
        }
    }

    private func roundToNearestTwoPointFive(_ value: Double) -> Double {
        (value / 2.5).rounded() * 2.5
    }
}
