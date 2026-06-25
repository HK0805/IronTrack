//
//  BodyweightEntry.swift
//  5x5-ios
//

import Foundation

struct BodyweightEntry: Identifiable, Codable, Hashable {
    let id: UUID
    var date: Date
    var weight: Double

    init(id: UUID = UUID(), date: Date = .now, weight: Double) {
        self.id = id
        self.date = date
        self.weight = weight
    }
}
