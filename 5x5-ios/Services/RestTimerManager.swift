//
//  RestTimerManager.swift
//  5x5-ios
//

import Foundation
import Combine

final class RestTimerManager: ObservableObject {
    static let shared = RestTimerManager()

    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var isRunning = false

    private var timerCancellable: AnyCancellable?

    func start(after feedback: ExerciseFeedback) {
        let baseDuration: Int

        switch feedback {
        case .hard:
            baseDuration = 120
        case .failed:
            baseDuration = 180
        case .easy, .moderate:
            baseDuration = 90
        }

        start(seconds: baseDuration)
    }

    func start(seconds: Int) {
        remainingSeconds = seconds
        isRunning = true

        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }

                if remainingSeconds > 0 {
                    remainingSeconds -= 1
                } else {
                    stop()
                }
            }
    }

    func addThirtySeconds() {
        remainingSeconds += 30
    }

    func stop() {
        timerCancellable?.cancel()
        timerCancellable = nil
        isRunning = false
    }

    var countdownText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
