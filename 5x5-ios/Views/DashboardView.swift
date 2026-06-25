//
//  DashboardView.swift
//  5x5-ios
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    let onStartWorkout: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(viewModel.welcomeTitle)
                        .font(.largeTitle.bold())

                    Text(viewModel.nextWorkoutLabel)
                        .foregroundStyle(.secondary)

                    dashboardCard(
                        title: "Current Streak",
                        value: viewModel.streakLabel,
                        detail: "Missing 1 day keeps the streak alive"
                    )

                    dashboardCard(
                        title: "Next Workout",
                        value: viewModel.nextWorkout.title,
                        detail: viewModel.nextWorkoutSummary
                    )

                    dashboardCard(
                        title: "Latest Bodyweight",
                        value: "\(viewModel.recentBodyweight.weight.formatted()) kg",
                        detail: "Logged today"
                    )

                    Button(action: onStartWorkout) {
                        Label("Start Workout", systemImage: "figure.strengthtraining.traditional")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    if !viewModel.insightMessages.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Insights")
                                .font(.headline)

                            ForEach(viewModel.insightMessages, id: \.self) { message in
                                Text(message)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
        }
    }

    private func dashboardCard(title: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.title2.weight(.semibold))

            Text(detail)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    DashboardView(onStartWorkout: {})
}
