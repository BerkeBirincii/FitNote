import XCTest
@testable import FitnessTracker

@MainActor
final class AnalyticsViewModelTests: XCTestCase {
    func testAnalyticsAggregatesCurrentAndPreviousPeriods() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let referenceDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 24))
        )
        let firstCurrentDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 23))
        )
        let lastCurrentDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 24))
        )
        let previousWeekDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 16))
        )

        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: firstCurrentDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "10", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: lastCurrentDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "4", repsText: "10", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: previousWeekDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "5", setsText: "3", repsText: "7", order: 0)]
            )
        )

        let viewModel = AnalyticsViewModel(modelContext: context)
        viewModel.referenceDate = DateHelpers.startOfDay(referenceDate)
        await viewModel.reload()

        let pushCard = try XCTUnwrap(viewModel.cards.first(where: { $0.workoutType == .push }))
        let benchPress = try XCTUnwrap(pushCard.exercises.first(where: {
            ExerciseNormalizer.normalize($0.exerciseName) == "Bench Press"
        }))

        XCTAssertEqual(pushCard.sessionCount, 2)
        XCTAssertEqual(benchPress.averageWeight, 15, accuracy: 0.001)
        XCTAssertEqual(benchPress.averageSets, 4)
        XCTAssertEqual(benchPress.averageReps, 9)
        XCTAssertEqual(benchPress.maxWeight, 20, accuracy: 0.001)
        XCTAssertEqual(benchPress.sessionCount, 2)
        XCTAssertEqual(try XCTUnwrap(benchPress.weightDelta), 10, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(benchPress.repsDelta), 2)
        XCTAssertEqual(benchPress.changeChipText, "İlk kayda göre: +10 kg · +2 tekrar")
    }

    func testAnalyticsShowsNoDeltaWhenExerciseHasSingleCurrentPeriodEntry() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let currentWeekDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 24))
        )
        let previousWeekPushDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 18))
        )

        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: currentWeekDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "30", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: previousWeekPushDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "25", setsText: "3", repsText: "7", order: 0)]
            )
        )

        let viewModel = AnalyticsViewModel(modelContext: context)
        viewModel.referenceDate = DateHelpers.startOfDay(currentWeekDate)
        await viewModel.reload()

        let pushCard = try XCTUnwrap(viewModel.cards.first(where: { $0.workoutType == .push }))
        let benchPress = try XCTUnwrap(pushCard.exercises.first(where: {
            ExerciseNormalizer.normalize($0.exerciseName) == "Bench Press"
        }))

        XCTAssertNil(benchPress.weightDelta)
        XCTAssertNil(benchPress.repsDelta)
        XCTAssertEqual(benchPress.changeChipText, Strings.Analytics.singleSessionOnly)
    }

    func testAnalyticsMonthlyDeltaUsesFirstAndLastEntriesWithinMonth() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let monthReferenceDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 24))
        )
        let firstMonthDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 3))
        )
        let middleMonthDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 14))
        )
        let lastMonthDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 28))
        )
        let previousMonthDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 2, day: 27))
        )

        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: firstMonthDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: middleMonthDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "25", setsText: "3", repsText: "9", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: lastMonthDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "30", setsText: "4", repsText: "10", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: previousMonthDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "15", setsText: "3", repsText: "7", order: 0)]
            )
        )

        await Task.yield()

        let viewModel = AnalyticsViewModel(modelContext: context)
        viewModel.selectedPeriod = .monthly
        viewModel.referenceDate = DateHelpers.startOfDay(monthReferenceDate)
        await viewModel.reload()

        let pushCard = try XCTUnwrap(viewModel.cards.first(where: { $0.workoutType == .push }))
        let benchPress = try XCTUnwrap(pushCard.exercises.first(where: {
            ExerciseNormalizer.normalize($0.exerciseName) == "Bench Press"
        }))

        XCTAssertEqual(pushCard.sessionCount, 3)
        XCTAssertEqual(benchPress.averageWeight, 25, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(benchPress.weightDelta), 10, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(benchPress.repsDelta), 2)
        XCTAssertEqual(benchPress.changeChipText, "İlk kayda göre: +10 kg · +2 tekrar")
    }

    func testAllTimeAnalyticsSummary() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let firstPushDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 5))
        )
        let lastPushDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 25))
        )

        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: firstPushDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: lastPushDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "32.5", setsText: "4", repsText: "10", order: 0)]
            )
        )

        await Task.yield()

        let viewModel = AnalyticsViewModel(modelContext: context)
        viewModel.selectPeriod(.allTime)
        await viewModel.reload()

        let pushCard = try XCTUnwrap(viewModel.allTimeCards.first(where: { $0.workoutType == .push }))
        let benchPress = try XCTUnwrap(pushCard.exercises.first(where: {
            ExerciseNormalizer.normalize($0.exerciseName) == "Bench Press"
        }))

        XCTAssertTrue(viewModel.isAllTimeSelected)
        XCTAssertEqual(pushCard.sessionCount, 2)
        XCTAssertEqual(benchPress.firstWeightKg, 20, accuracy: 0.001)
        XCTAssertEqual(benchPress.lastWeightKg, 32.5, accuracy: 0.001)
        XCTAssertEqual(benchPress.firstSets, 3)
        XCTAssertEqual(benchPress.lastSets, 4)
        XCTAssertEqual(benchPress.firstReps, 8)
        XCTAssertEqual(benchPress.lastReps, 10)
        XCTAssertEqual(try XCTUnwrap(benchPress.weightDelta), 12.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(benchPress.setsDelta), 1)
        XCTAssertEqual(try XCTUnwrap(benchPress.repsDelta), 2)
        XCTAssertEqual(benchPress.firstRecordSummary, "20 kg · 3 set · 8 tekrar")
        XCTAssertEqual(benchPress.lastRecordSummary, "32,5 kg · 4 set · 10 tekrar")
        XCTAssertEqual(benchPress.changeSummaryText, "+12,5 kg · +1 set · +2 tekrar")
        XCTAssertFalse(viewModel.canNavigateForward)
    }

    func testAnalyticsUsesSteadyLabelWhenCurrentPeriodEntriesDoNotChange() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let firstCurrentDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 23))
        )
        let secondCurrentDate = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 24))
        )

        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: firstCurrentDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: secondCurrentDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )

        let viewModel = AnalyticsViewModel(modelContext: context)
        viewModel.referenceDate = DateHelpers.startOfDay(secondCurrentDate)
        await viewModel.reload()

        let pushCard = try XCTUnwrap(viewModel.cards.first(where: { $0.workoutType == .push }))
        let benchPress = try XCTUnwrap(pushCard.exercises.first(where: {
            ExerciseNormalizer.normalize($0.exerciseName) == "Bench Press"
        }))

        XCTAssertNil(benchPress.weightDelta)
        XCTAssertNil(benchPress.repsDelta)
        XCTAssertEqual(benchPress.changeChipText, Strings.Analytics.steadyWithinPeriod)
    }

    func testGoToNextPeriodDoesNothingWhenForwardNavigationIsNotAllowed() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let viewModel = AnalyticsViewModel(modelContext: context)
        let initialReferenceDate = viewModel.referenceDate

        XCTAssertFalse(viewModel.canNavigateForward)
        viewModel.goToNextPeriod()
        XCTAssertEqual(viewModel.referenceDate, initialReferenceDate)
    }

    func testSelectPeriodResetsReferenceDateToTodayAndMonthlyBlocksForwardNavigation() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let viewModel = AnalyticsViewModel(modelContext: context)

        let initialReferenceDate = viewModel.referenceDate
        viewModel.goToPreviousPeriod()
        XCTAssertNotEqual(viewModel.referenceDate, initialReferenceDate)

        let expectedCurrentDate = DateHelpers.startOfDay(Date())
        viewModel.selectPeriod(.monthly)
        XCTAssertEqual(viewModel.referenceDate, expectedCurrentDate)
        XCTAssertFalse(viewModel.canNavigateForward)

        viewModel.selectPeriod(.allTime)
        XCTAssertEqual(viewModel.referenceDate, expectedCurrentDate)
        XCTAssertFalse(viewModel.canNavigateForward)
    }

    func testGoPreviousThenForwardReturnsToOriginalReferenceDate() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let viewModel = AnalyticsViewModel(modelContext: context)
        let initialReferenceDate = viewModel.referenceDate

        viewModel.goToPreviousPeriod()
        XCTAssertNotEqual(viewModel.referenceDate, initialReferenceDate)
        XCTAssertTrue(viewModel.canNavigateForward)

        viewModel.goToNextPeriod()
        XCTAssertEqual(viewModel.referenceDate, initialReferenceDate)
    }
}
