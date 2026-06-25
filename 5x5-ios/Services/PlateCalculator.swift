//
//  PlateCalculator.swift
//  5x5-ios
//

import Foundation

struct PlateCalculationResult {
    let totalWeight: Double
    let barWeight: Double
    let platesPerSide: [Double]

    var displayText: String {
        guard !platesPerSide.isEmpty else {
            return "No plates needed"
        }

        return platesPerSide
            .map { "\($0.formatted())kg" }
            .joined(separator: " + ")
    }
}

struct PlateCalculator {
    func calculate(totalWeight: Double, barWeight: Double, availablePlates: [Double]) -> PlateCalculationResult {
        let targetPerSide = max(0, (totalWeight - barWeight) / 2)
        var remainder = targetPerSide
        var perSide: [Double] = []

        for plate in availablePlates.sorted(by: >) {
            while remainder + 0.001 >= plate {
                perSide.append(plate)
                remainder -= plate
            }
        }

        return PlateCalculationResult(
            totalWeight: totalWeight,
            barWeight: barWeight,
            platesPerSide: perSide
        )
    }
}
