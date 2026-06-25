//
//  HistoryView.swift
//  5x5-ios
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationStack {
            List {
                if viewModel.groupedHistory.isEmpty {
                    Section("Recent Sessions") {
                        Text("Complete a workout to build your log.")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    ForEach(viewModel.groupedHistory, id: \.exerciseName) { group in
                        Section(group.exerciseName) {
                            ForEach(group.records) { record in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("\(record.weight.formatted()) kg x \(record.reps) reps")
                                        .font(.headline)

                                    Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)

                                    Text("Feedback: \(record.feedback.rawValue)")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)

                                    if !record.notes.isEmpty {
                                        Text(record.notes)
                                            .font(.footnote)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }
}

#Preview {
    HistoryView()
}
