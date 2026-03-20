import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class AnalyticsViewModel {
    private let workoutStore: WorkoutStore
    private let deltaTolerance = 0.0001
    private var reloadTask: Task<Void, Never>?
    private var reloadRequestID = 0

    var selectedPeriod: AnalyticsPeriod = .weekly
    var referenceDate = DateHelpers.startOfDay(Date())
    var cards: [WorkoutTypeAnalyticsCard] = []
    var hasAnyWorkoutData = false
    var errorMessage: String?

    init(modelContext: ModelContext) {
        self.workoutStore = WorkoutStore(modelContext: modelContext)
    }

    var currentRange: DateRange {
        DateHelpers.range(for: selectedPeriod, referenceDate: referenceDate)
    }

    var currentPeriodTitle: String {
        switch selectedPeriod {
        case .weekly:
            "\(DateHelpers.shortDate(currentRange.start)) - \(DateHelpers.shortDate(currentRange.end))"
        case .monthly:
            DateHelpers.monthTitle(for: referenceDate)
        }
    }

    var currentPeriodSubtitle: String {
        switch selectedPeriod {
        case .weekly:
            return Strings.Analytics.weeklySubtitle
        case .monthly:
            return Strings.Analytics.monthlySubtitle
        }
    }

    var currentPeriodTypeLabel: String {
        switch selectedPeriod {
        case .weekly:
            return Strings.Analytics.weeklyRangeTitle
        case .monthly:
            return Strings.Analytics.monthlyRangeTitle
        }
    }

    var canNavigateForward: Bool {
        DateHelpers.canNavigateForward(period: selectedPeriod, from: referenceDate)
    }

    func reload() async {
        reloadRequestID += 1
        let requestID = reloadRequestID
        errorMessage = nil

        do {
            let hasAnyWorkoutData = !(try workoutStore.fetchAllWorkouts().isEmpty)
            let cards = try buildCards()

            guard !Task.isCancelled, requestID == reloadRequestID else { return }
            self.hasAnyWorkoutData = hasAnyWorkoutData
            self.cards = cards
            self.errorMessage = nil
        } catch {
            guard !Task.isCancelled, requestID == reloadRequestID else { return }
            hasAnyWorkoutData = false
            cards = []
            errorMessage = error.localizedDescription
        }
    }

    func selectPeriod(_ period: AnalyticsPeriod) {
        selectedPeriod = period
        referenceDate = DateHelpers.startOfDay(Date())
        scheduleReload()
    }

    func goToPreviousPeriod() {
        referenceDate = DateHelpers.previousReferenceDate(for: selectedPeriod, from: referenceDate)
        scheduleReload()
    }

    func goToNextPeriod() {
        guard canNavigateForward else { return }
        referenceDate = DateHelpers.nextReferenceDate(for: selectedPeriod, from: referenceDate)
        scheduleReload()
    }

    private func scheduleReload() {
        reloadTask?.cancel()
        reloadTask = Task { [weak self] in
            await self?.reload()
        }
    }

    private func buildCards() throws -> [WorkoutTypeAnalyticsCard] {
        let currentRange = DateHelpers.range(for: selectedPeriod, referenceDate: referenceDate)
        let previousRange = DateHelpers.range(
            for: selectedPeriod,
            referenceDate: DateHelpers.previousReferenceDate(for: selectedPeriod, from: referenceDate)
        )

        let currentWorkouts = try workoutStore.fetchWorkouts(in: currentRange)
        let previousWorkouts = try workoutStore.fetchWorkouts(in: previousRange)

        return WorkoutType.allCases.compactMap { type in
            let typeWorkouts = currentWorkouts.filter { $0.workoutType == type.rawValue }
            guard !typeWorkouts.isEmpty else { return nil }

            let previousTypeWorkouts = previousWorkouts.filter { $0.workoutType == type.rawValue }
            let currentStats = stats(for: typeWorkouts)
            let previousStats = stats(for: previousTypeWorkouts)

            let exerciseStats = currentStats.keys.sorted().compactMap { name -> ExerciseAnalyticsStat? in
                guard let aggregate = currentStats[name] else { return nil }
                let previous = previousStats[name]

                return ExerciseAnalyticsStat(
                    exerciseName: name,
                    averageWeight: aggregate.averageWeight,
                    averageSets: aggregate.averageSets,
                    averageReps: aggregate.averageReps,
                    maxWeight: aggregate.maxWeight,
                    sessionCount: aggregate.sessionCount,
                    weightDelta: buildWeightDelta(current: aggregate.averageWeight, previous: previous?.averageWeight),
                    repsDelta: buildRepsDelta(current: aggregate.averageReps, previous: previous?.averageReps)
                )
            }

            return WorkoutTypeAnalyticsCard(
                workoutType: type,
                sessionCount: typeWorkouts.count,
                exercises: exerciseStats
            )
        }
    }

    private func stats(for workouts: [Workout]) -> [String: AggregateStat] {
        let grouped = Dictionary(grouping: workouts.flatMap { workout in
            workout.orderedExercises.map { (workout.id, $0) }
        }, by: { ExerciseNormalizer.normalize($0.1.exerciseName) })

        return grouped.reduce(into: [:]) { partialResult, entry in
            let exercises = entry.value.map(\.1)
            let averageWeight = exercises.map(\.weightKg).reduce(0, +) / Double(exercises.count)
            let averageSetsDouble = Double(exercises.map(\.sets).reduce(0, +)) / Double(exercises.count)
            let averageRepsDouble = Double(exercises.map(\.reps).reduce(0, +)) / Double(exercises.count)
            let sessionCount = Set(entry.value.map(\.0)).count
            partialResult[entry.key] = AggregateStat(
                averageWeight: averageWeight,
                averageSets: Int(averageSetsDouble.rounded()),
                averageReps: Int(averageRepsDouble.rounded()),
                maxWeight: exercises.map(\.weightKg).max() ?? 0,
                sessionCount: sessionCount
            )
        }
    }

    private func buildWeightDelta(current: Double, previous: Double?) -> Double? {
        guard let previous else { return nil }
        let delta = current - previous
        return abs(delta) < deltaTolerance ? nil : delta
    }

    private func buildRepsDelta(current: Int, previous: Int?) -> Int? {
        guard let previous else { return nil }
        let delta = current - previous
        return delta == 0 ? nil : delta
    }
}

private struct AggregateStat {
    let averageWeight: Double
    let averageSets: Int
    let averageReps: Int
    let maxWeight: Double
    let sessionCount: Int
}
