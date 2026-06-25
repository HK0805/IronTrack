//
//  WorkoutViewModel.swift
//  5x5-ios
//

import Foundation
import Combine

final class WorkoutViewModel: ObservableObject {
    @Published private(set) var exercises: [Exercise]
    @Published private(set) var activeSession: WorkoutSession
    @Published private(set) var completionMessages: [String]
    @Published private(set) var warmupSetsByExercise: [String: [SetEntry]]
    @Published private(set) var skippedWarmups: Set<String>
    @Published private(set) var notesByExercise: [String: String]
    @Published private(set) var plateBreakdownByExercise: [String: PlateCalculationResult]
    @Published private(set) var restCountdownText: String
    @Published private(set) var isRestRunning: Bool

    private let workoutEngine: WorkoutEngine
    private let progressionEngine: ProgressionEngine
    private let settingsStore: AppSettingsStore
    private let warmupGenerator: WarmupGenerator
    private let plateCalculator: PlateCalculator
    private let restTimerManager: RestTimerManager
    private let historyStore: WorkoutHistoryStore
    private let notesStore: ExerciseNotesStore
    private let notificationManager: NotificationManager
    private var cancellables = Set<AnyCancellable>()

    init(
        workoutEngine: WorkoutEngine = .shared,
        progressionEngine: ProgressionEngine = .shared,
        settingsStore: AppSettingsStore = .shared,
        warmupGenerator: WarmupGenerator = WarmupGenerator(),
        plateCalculator: PlateCalculator = PlateCalculator(),
        restTimerManager: RestTimerManager = .shared,
        historyStore: WorkoutHistoryStore = .shared,
        notesStore: ExerciseNotesStore = .shared,
        notificationManager: NotificationManager = .shared
    ) {
        self.workoutEngine = workoutEngine
        self.progressionEngine = progressionEngine
        self.settingsStore = settingsStore
        self.warmupGenerator = warmupGenerator
        self.plateCalculator = plateCalculator
        self.restTimerManager = restTimerManager
        self.historyStore = historyStore
        self.notesStore = notesStore
        self.notificationManager = notificationManager

        let workout = workoutEngine.nextWorkout()
        self.exercises = workout.exercises
        self.activeSession = WorkoutViewModel.makeSession(
            for: workout,
            progressionEngine: progressionEngine
        )
        self.completionMessages = []
        self.warmupSetsByExercise = [:]
        self.skippedWarmups = []
        self.notesByExercise = [:]
        self.plateBreakdownByExercise = [:]
        self.restCountdownText = restTimerManager.countdownText
        self.isRestRunning = restTimerManager.isRunning

        rebuildDerivedState()

        settingsStore.$settings
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.rebuildDerivedState()
            }
            .store(in: &cancellables)

        restTimerManager.$remainingSeconds
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.restCountdownText = restTimerManager.countdownText
            }
            .store(in: &cancellables)

        restTimerManager.$isRunning
            .receive(on: RunLoop.main)
            .assign(to: &$isRestRunning)
    }

    var workoutTitle: String {
        activeSession.workout.title
    }

    var isWarmupsEnabled: Bool {
        settingsStore.settings.warmupsEnabled
    }

    var isQuickLoggingEnabled: Bool {
        settingsStore.settings.quickLoggingEnabled
    }

    func suggestedWeight(for exercise: Exercise) -> Double {
        activeSession.setsByExercise[exercise.key]?.first?.weight ?? 0
    }

    func suggestionNote(for exercise: Exercise) -> String {
        progressionEngine.suggestedWeight(for: exercise).note
    }

    func setEntries(for exercise: Exercise) -> [SetEntry] {
        activeSession.setsByExercise[exercise.key] ?? []
    }

    func feedback(for exercise: Exercise) -> ExerciseFeedback {
        activeSession.feedbackByExercise[exercise.key] ?? .moderate
    }

    func updateFeedback(_ feedback: ExerciseFeedback, for exercise: Exercise) {
        activeSession.feedbackByExercise[exercise.key] = feedback
    }

    func note(for exercise: Exercise) -> String {
        notesByExercise[exercise.key] ?? ""
    }

    func updateNote(_ note: String, for exercise: Exercise) {
        notesByExercise[exercise.key] = note
        notesStore.save(note: note, for: exercise)
    }

    func warmupSets(for exercise: Exercise) -> [SetEntry] {
        warmupSetsByExercise[exercise.key] ?? []
    }

    func skipWarmups(for exercise: Exercise) {
        skippedWarmups.insert(exercise.key)
    }

    func showsWarmups(for exercise: Exercise) -> Bool {
        isWarmupsEnabled && !skippedWarmups.contains(exercise.key)
    }

    func plateBreakdown(for exercise: Exercise) -> String {
        plateBreakdownByExercise[exercise.key]?.displayText ?? "No plates needed"
    }

    func toggleSetCompletion(for exercise: Exercise, setID: UUID) {
        guard var sets = activeSession.setsByExercise[exercise.key] else {
            return
        }

        guard let index = sets.firstIndex(where: { $0.id == setID }) else {
            return
        }

        sets[index].isCompleted.toggle()
        activeSession.setsByExercise[exercise.key] = sets

        if sets[index].isCompleted {
            restTimerManager.start(after: feedback(for: exercise))
        }
    }

    func addThirtySecondsToRest() {
        restTimerManager.addThirtySeconds()
    }

    func completeWorkout() {
        let results = exercises.map { exercise in
            progressionEngine.applyFeedback(
                feedback(for: exercise),
                for: exercise,
                completedWeight: suggestedWeight(for: exercise)
            )
        }

        let historyRecords = results.map { result in
            WorkoutRecord(
                workoutType: activeSession.workout.type,
                exerciseKey: result.exercise.key,
                exerciseName: result.exercise.name,
                weight: suggestedWeight(for: result.exercise),
                reps: setEntries(for: result.exercise).reduce(0) { $0 + $1.reps },
                feedback: feedback(for: result.exercise),
                notes: note(for: result.exercise),
                isPersonalRecord: result.didSetNewRecord,
                didDeload: result.didApplyDeload
            )
        }

        historyStore.append(historyRecords)

        workoutEngine.complete(workout: activeSession.workout)
        notificationManager.refreshNotifications(using: settingsStore.settings)

        completionMessages = results.compactMap { result in
            guard let message = result.message else {
                return nil
            }

            return "\(result.exercise.name): \(message)"
        }

        reloadWorkout()
    }

    private func reloadWorkout() {
        let workout = workoutEngine.nextWorkout()
        exercises = workout.exercises
        activeSession = Self.makeSession(for: workout, progressionEngine: progressionEngine)
        completionMessages = []
        skippedWarmups = []
        rebuildDerivedState()
    }

    private func rebuildDerivedState() {
        let settings = settingsStore.settings

        warmupSetsByExercise = Dictionary(
            uniqueKeysWithValues: exercises.map { exercise in
                (
                    exercise.key,
                    warmupGenerator.generateSets(
                        for: suggestedWeight(for: exercise),
                        barWeight: settings.barWeight
                    )
                )
            }
        )

        notesByExercise = Dictionary(
            uniqueKeysWithValues: exercises.map { exercise in
                (exercise.key, notesStore.note(for: exercise))
            }
        )

        plateBreakdownByExercise = Dictionary(
            uniqueKeysWithValues: exercises.map { exercise in
                (
                    exercise.key,
                    plateCalculator.calculate(
                        totalWeight: suggestedWeight(for: exercise),
                        barWeight: settings.barWeight,
                        availablePlates: settings.availablePlates
                    )
                )
            }
        )
    }

    private static func makeSession(
        for workout: Workout,
        progressionEngine: ProgressionEngine
    ) -> WorkoutSession {
        let setsByExercise = Dictionary(
            uniqueKeysWithValues: workout.exercises.map { exercise in
                let suggestedWeight = progressionEngine.suggestedWeight(for: exercise).weight

                return (
                    exercise.key,
                    Array(repeating: SetEntry(reps: 5, weight: suggestedWeight), count: 5)
                )
            }
        )

        let feedbackByExercise = Dictionary(
            uniqueKeysWithValues: workout.exercises.map { exercise in
                (exercise.key, ExerciseFeedback.moderate)
            }
        )

        return WorkoutSession(
            workout: workout,
            setsByExercise: setsByExercise,
            feedbackByExercise: feedbackByExercise
        )
    }
}
