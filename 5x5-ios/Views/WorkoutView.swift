//
//  WorkoutView.swift
//  5x5-ios
//

import SwiftUI

struct WorkoutView: View {
    @StateObject private var viewModel = WorkoutViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.isRestRunning {
                        VStack(spacing: 12) {
                            Text("Rest Timer")
                                .font(.headline)

                            Text(viewModel.restCountdownText)
                                .font(.system(size: 34, weight: .bold, design: .rounded))

                            Button("+30 sec") {
                                viewModel.addThirtySecondsToRest()
                            }
                            .buttonStyle(.bordered)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    if !viewModel.completionMessages.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Session Updates")
                                .font(.headline)

                            ForEach(viewModel.completionMessages, id: \.self) { message in
                                Text(message)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    ForEach(viewModel.exercises) { exercise in
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(exercise.name)
                                        .font(.title3.bold())

                                    Text(exercise.category)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Picker(
                                    "Feedback",
                                    selection: Binding(
                                        get: { viewModel.feedback(for: exercise) },
                                        set: { viewModel.updateFeedback($0, for: exercise) }
                                    )
                                ) {
                                    ForEach(ExerciseFeedback.allCases) { feedback in
                                        Text(feedback.rawValue).tag(feedback)
                                    }
                                }
                                .pickerStyle(.menu)
                            }

                            Text("Suggested Weight: \(viewModel.suggestedWeight(for: exercise).formatted()) kg")
                                .font(.headline)

                            Text(viewModel.suggestionNote(for: exercise))
                                .font(.footnote)
                                .foregroundStyle(.secondary)

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Working Sets")
                                    .font(.subheadline.weight(.semibold))

                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 10) {
                                    ForEach(Array(viewModel.setEntries(for: exercise).enumerated()), id: \.element.id) { index, set in
                                        Button {
                                            viewModel.toggleSetCompletion(for: exercise, setID: set.id)
                                        } label: {
                                            VStack(spacing: 4) {
                                                Text(viewModel.isQuickLoggingEnabled ? "\(set.reps)" : "Set \(index + 1)")
                                                    .font(.headline)
                                                Text(set.isCompleted ? "Done" : (viewModel.isQuickLoggingEnabled ? "Tap" : "Complete"))
                                                    .font(.caption)
                                            }
                                            .frame(maxWidth: .infinity, minHeight: 64)
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .tint(set.isCompleted ? .green : .accentColor)
                                    }
                                }

                                if viewModel.isQuickLoggingEnabled {
                                    Text("Quick logging is on: tap each set as you finish it.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            if viewModel.showsWarmups(for: exercise) {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("Warm-Up Sets")
                                            .font(.subheadline.weight(.semibold))

                                        Spacer()

                                        Button("Skip Warm-Ups") {
                                            viewModel.skipWarmups(for: exercise)
                                        }
                                        .font(.caption.weight(.semibold))
                                    }

                                    ForEach(Array(viewModel.warmupSets(for: exercise).enumerated()), id: \.offset) { _, set in
                                        Text("\(set.weight.formatted()) kg x \(set.reps)")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Plate Calculator")
                                    .font(.subheadline.weight(.semibold))

                                Text("Per side: \(viewModel.plateBreakdown(for: exercise))")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Exercise Notes")
                                    .font(.subheadline.weight(.semibold))

                                TextField(
                                    "How did this feel? Any cues?",
                                    text: Binding(
                                        get: { viewModel.note(for: exercise) },
                                        set: { viewModel.updateNote($0, for: exercise) }
                                    ),
                                    axis: .vertical
                                )
                                .textFieldStyle(.roundedBorder)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }

                    Button("Complete Workout") {
                        viewModel.completeWorkout()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding()
            }
            .navigationTitle(viewModel.workoutTitle)
        }
    }
}

#Preview {
    WorkoutView()
}
