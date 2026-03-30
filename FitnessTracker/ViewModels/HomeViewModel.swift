import Foundation
import Observation
import SwiftData

struct RecentWorkoutCard: Identifiable {
    private static let maxVisibleComparisonCount = 3

    let workout: Workout
    let comparisons: [ExerciseComparison]

    var id: UUID { workout.id }

    var visibleComparisons: [ExerciseComparison] {
        Array(comparisons.prefix(Self.maxVisibleComparisonCount))
    }

    var hiddenComparisonCount: Int {
        max(0, comparisons.count - Self.maxVisibleComparisonCount)
    }
}

@MainActor
@Observable
final class HomeViewModel {
    private let templateService: TemplatePersistenceService
    private let workoutStore: WorkoutStore

    var displayedMonth: Date
    var allWorkouts: [Workout] = []
    var recentWorkouts: [Workout] = []
    var recentWorkoutCards: [RecentWorkoutCard] = []
    var selectedCreationDate: Date?
    var selectedWorkout: Workout?
    var isCreationPresented = false
    var errorMessage: String?

    init(modelContext: ModelContext) {
        self.displayedMonth = DateHelpers.monthStart(for: Date())
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.workoutStore = WorkoutStore(modelContext: modelContext)
    }

    var calendarDays: [CalendarDayState] {
        let workoutDates = Set(allWorkouts.map(\.date))
        return DateHelpers.monthDays(for: displayedMonth, workoutDates: workoutDates)
    }

    var monthTitle: String {
        DateHelpers.monthTitle(for: displayedMonth)
    }

    var primaryWorkoutActionTitle: String {
        todaysWorkout == nil ? Strings.WorkoutCreation.newWorkout : Strings.Home.openTodayWorkout
    }

    var primaryWorkoutActionSubtitle: String {
        todaysWorkout == nil ? Strings.Home.newWorkoutSubtitle : Strings.Home.openTodayWorkoutSubtitle
    }

    var primaryWorkoutActionSymbol: String {
        todaysWorkout == nil ? "plus.circle.fill" : "doc.text.fill"
    }

    func bootstrap() async {
        do {
            try templateService.seedTemplatesIfNeeded()
            try await refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refresh() async throws {
        allWorkouts = try workoutStore.fetchAllWorkouts()
        recentWorkouts = try workoutStore.fetchRecentWorkouts(limit: 5)
        recentWorkoutCards = buildRecentWorkoutCards()
    }

    func previousMonth() {
        displayedMonth = DateHelpers.monthDate(byAdding: -1, to: displayedMonth)
    }

    func nextMonth() {
        displayedMonth = DateHelpers.monthDate(byAdding: 1, to: displayedMonth)
    }

    func tapDay(_ day: CalendarDayState) {
        guard let date = day.date, !day.isFuture else { return }
        if let workout = allWorkouts.first(where: { $0.date == date }) {
            selectedCreationDate = nil
            isCreationPresented = false
            selectedWorkout = workout
        } else {
            selectedCreationDate = date
            isCreationPresented = true
        }
    }

    func tapFAB() {
        let today = DateHelpers.startOfDay(Date())
        if let workout = allWorkouts.first(where: { $0.date == today }) {
            selectedCreationDate = nil
            isCreationPresented = false
            selectedWorkout = workout
        } else {
            selectedCreationDate = today
            isCreationPresented = true
        }
    }

    func handleDeletedWorkout(id: UUID) {
        allWorkouts.removeAll { $0.id == id }
        recentWorkouts.removeAll { $0.id == id }
        recentWorkoutCards = buildRecentWorkoutCards()

        if selectedWorkout?.id == id {
            selectedWorkout = nil
        }
    }

    private var todaysWorkout: Workout? {
        let today = DateHelpers.startOfDay(Date())
        return allWorkouts.first(where: { $0.date == today })
    }

    private func buildRecentWorkoutCards() -> [RecentWorkoutCard] {
        let historicalSnapshots = allWorkouts.flatMap { exerciseSnapshots(for: $0) }

        return recentWorkouts.map { workout in
            let comparisons = ComparisonEngine.compare(
                savedExercises: exerciseSnapshots(for: workout),
                allHistoricalExercises: historicalSnapshots
            )
            .filter { !$0.isNew }

            return RecentWorkoutCard(workout: workout, comparisons: comparisons)
        }
    }

    private func exerciseSnapshots(for workout: Workout) -> [ExerciseSnapshot] {
        workout.orderedExercises.map { exercise in
            ExerciseSnapshot(
                exerciseName: exercise.exerciseName,
                normalizedName: ExerciseNormalizer.normalize(exercise.exerciseName),
                weightKg: exercise.weightKg,
                reps: exercise.reps,
                sets: exercise.sets,
                workoutDate: workout.date,
                workoutID: workout.id
            )
        }
    }
}
