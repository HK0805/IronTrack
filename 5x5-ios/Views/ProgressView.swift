//
//  ProgressView.swift
//  5x5-ios
//

import SwiftUI
import Charts

struct ProgressView: View {
    @StateObject private var viewModel = ProgressViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Bodyweight")
                            .font(.title3.bold())

                        HStack {
                            TextField("Log bodyweight", text: $viewModel.bodyweightInput)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)

                            Button("Save") {
                                viewModel.logBodyweight()
                            }
                            .buttonStyle(.borderedProminent)
                        }

                        if !viewModel.bodyweightEntries.isEmpty {
                            Chart(viewModel.bodyweightEntries) { entry in
                                LineMark(
                                    x: .value("Date", entry.date),
                                    y: .value("Weight", entry.weight)
                                )

                                PointMark(
                                    x: .value("Date", entry.date),
                                    y: .value("Weight", entry.weight)
                                )
                            }
                            .frame(height: 220)
                        } else {
                            Text("Add your first bodyweight entry to see the trend.")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Weekly Summary")
                            .font(.title3.bold())

                        Text(viewModel.weeklySummary)
                            .foregroundStyle(.secondary)

                        ForEach(viewModel.messages, id: \.self) { message in
                            Text(message)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .padding()
            }
            .navigationTitle("Progress")
        }
    }
}

#Preview {
    ProgressView()
}
