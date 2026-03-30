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
    var allTimeCards: [AllTimeWorkoutAnalyticsCard] = []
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
        case .allTime:
            Strings.Analytics.allTimeRangeTitle
        case .weekly:
            "\(DateHelpers.shortDate(currentRange.start)) - \(DateHelpers.shortDate(currentRange.end))"
        case .monthly:
            DateHelpers.monthTitle(for: referenceDate)
        }
    }

    var currentPeriodSubtitle: String {
        switch selectedPeriod {
        case .allTime:
            return Strings.Analytics.allTimeSubtitle
        case .weekly:
            return Strings.Analytics.weeklySubtitle
        case .monthly:
            return Strings.Analytics.monthlySubtitle
        }
    }

    var currentPeriodTypeLabel: String {
        switch selectedPeriod {
        case .allTime:
            return Strings.Analytics.allTimeRangeTitle
        case .weekly:
            return Strings.Analytics.weeklyRangeTitle
        case .monthly:
            return Strings.Analytics.monthlyRangeTitle
        }
    }

    var canNavigateForward: Bool {
        selectedPeriod.showsPeriodNavigation && DateHelpers.canNavigateForward(period: selectedPeriod, from: referenceDate)
    }

    var isAllTimeSelected: Bool {
        selectedPeriod == .allTime
    }

    var hasVisibleCards: Bool {
        isAllTimeSelected ? !allTimeCards.isEmpty : !cards.isEmpty
    }

    func reload() async {
        reloadRequestID += 1
        let requestID = reloadRequestID
        errorMessage = nil

        do {
            let allWorkouts = try workoutStore.fetchAllWorkouts()
            let hasAnyWorkoutData = !allWorkouts.isEmpty
            let cards: [WorkoutTypeAnalyticsCard]
            let allTimeCards: [AllTimeWorkoutAnalyticsCard]

            switch selectedPeriod {
            case .allTime:
                cards = []
                allTimeCards = buildAllTimeCards(from: allWorkouts)
            case .weekly, .monthly:
                cards = try buildCards()
                allTimeCards = []
            }

            guard !Task.isCancelled, requestID == reloadRequestID else { return }
            self.hasAnyWorkoutData = hasAnyWorkoutData
            self.cards = cards
            self.allTimeCards = allTimeCards
            self.errorMessage = nil
        } catch {
            guard !Task.isCancelled, requestID == reloadRequestID else { return }
            hasAnyWorkoutData = false
            cards = []
            allTimeCards = []
            errorMessage = error.localizedDescription
        }
    }

    func selectPeriod(_ period: AnalyticsPeriod) {
        selectedPeriod = period
        referenceDate = DateHelpers.startOfDay(Date())
        scheduleReload()
    }

    func goToPreviousPeriod() {
        guard selectedPeriod.showsPeriodNavigation else { return }
        referenceDate = DateHelpers.previousReferenceDate(for: selectedPeriod, from: referenceDate)
        scheduleReload()
    }

    func goToNextPeriod() {
        guard selectedPeriod.showsPeriodNavigation else { return }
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
        let currentWorkouts = try workoutStore.fetchWorkouts(in: currentRange)

        return WorkoutType.allCases.compactMap { type in
            let typeWorkouts = currentWorkouts.filter { $0.workoutType == type.rawValue }
            guard !typeWorkouts.isEmpty else { return nil }

            let currentStats = stats(for: typeWorkouts)
            let periodDeltas = periodDeltas(for: typeWorkouts)

            let exerciseStats = currentStats.keys.sorted().compactMap { name -> ExerciseAnalyticsStat? in
                guard let aggregate = currentStats[name] else { return nil }
                let delta = periodDeltas[name]

                return ExerciseAnalyticsStat(
                    exerciseName: ExerciseNormalizer.displayName(for: name),
                    averageWeight: aggregate.averageWeight,
                    averageSets: aggregate.averageSets,
                    averageReps: aggregate.averageReps,
                    maxWeight: aggregate.maxWeight,
                    sessionCount: aggregate.sessionCount,
                    weightDelta: delta?.weightDelta,
                    repsDelta: delta?.repsDelta
                )
            }

            return WorkoutTypeAnalyticsCard(
                workoutType: type,
                sessionCount: typeWorkouts.count,
                exercises: exerciseStats
            )
        }
    }

    private func periodDeltas(for workouts: [Workout]) -> [String: ExercisePeriodDelta] {
        let groupedEntries = Dictionary(grouping: exerciseEntries(from: workouts), by: \.normalizedName)

        return groupedEntries.reduce(into: [:]) { partialResult, entry in
            let sortedEntries = entry.value.sorted(by: PeriodExerciseEntry.sortAscending)
            guard let first = sortedEntries.first, let last = sortedEntries.last, first.id != last.id else {
                return
            }

            partialResult[entry.key] = ExercisePeriodDelta(
                weightDelta: buildWeightDelta(current: last.weightKg, previous: first.weightKg),
                repsDelta: buildRepsDelta(current: last.reps, previous: first.reps)
            )
        }
    }

    private func buildAllTimeCards(from workouts: [Workout]) -> [AllTimeWorkoutAnalyticsCard] {
        WorkoutType.allCases.compactMap { type in
            let typeWorkouts = workouts.filter { $0.workoutType == type.rawValue }
            guard !typeWorkouts.isEmpty else { return nil }

            let groupedEntries = Dictionary(grouping: exerciseEntries(from: typeWorkouts), by: \.normalizedName)
            let exercises = groupedEntries.values.compactMap { entries -> AllTimeExerciseAnalyticsStat? in
                let sortedEntries = entries.sorted(by: PeriodExerciseEntry.sortAscending)
                guard let first = sortedEntries.first, let last = sortedEntries.last else {
                    return nil
                }

                return AllTimeExerciseAnalyticsStat(
                    id: "\(type.rawValue)|\(first.normalizedName)",
                    exerciseName: ExerciseNormalizer.displayName(for: last.displayName),
                    firstWeightKg: first.weightKg,
                    lastWeightKg: last.weightKg,
                    firstSets: first.sets,
                    lastSets: last.sets,
                    firstReps: first.reps,
                    lastReps: last.reps,
                    sessionCount: Set(sortedEntries.map(\.workoutID)).count,
                    weightDelta: buildWeightDelta(current: last.weightKg, previous: first.weightKg),
                    setsDelta: buildCountDelta(current: last.sets, previous: first.sets),
                    repsDelta: buildCountDelta(current: last.reps, previous: first.reps)
                )
            }
            .sorted { lhs, rhs in
                lhs.exerciseName.localizedCaseInsensitiveCompare(rhs.exerciseName) == .orderedAscending
            }

            return AllTimeWorkoutAnalyticsCard(
                workoutType: type,
                sessionCount: typeWorkouts.count,
                exercises: exercises
            )
        }
    }

    private func exerciseEntries(from workouts: [Workout]) -> [PeriodExerciseEntry] {
        workouts.flatMap { workout in
            workout.orderedExercises.map { exercise in
                PeriodExerciseEntry(
                    id: exercise.id,
                    workoutID: workout.id,
                    displayName: ExerciseNormalizer.displayName(for: exercise.exerciseName),
                    normalizedName: ExerciseNormalizer.normalize(exercise.exerciseName),
                    workoutDate: workout.date,
                    exerciseOrder: exercise.order,
                    weightKg: exercise.weightKg,
                    sets: exercise.sets,
                    reps: exercise.reps
                )
            }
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
        buildCountDelta(current: current, previous: previous)
    }

    private func buildCountDelta(current: Int, previous: Int?) -> Int? {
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

private struct ExercisePeriodDelta {
    let weightDelta: Double?
    let repsDelta: Int?
}

private struct PeriodExerciseEntry {
    let id: UUID
    let workoutID: UUID
    let displayName: String
    let normalizedName: String
    let workoutDate: Date
    let exerciseOrder: Int
    let weightKg: Double
    let sets: Int
    let reps: Int

    static func sortAscending(_ lhs: PeriodExerciseEntry, _ rhs: PeriodExerciseEntry) -> Bool {
        if lhs.workoutDate != rhs.workoutDate {
            return lhs.workoutDate < rhs.workoutDate
        }

        if lhs.exerciseOrder != rhs.exerciseOrder {
            return lhs.exerciseOrder < rhs.exerciseOrder
        }

        return lhs.id.uuidString < rhs.id.uuidString
    }
}
