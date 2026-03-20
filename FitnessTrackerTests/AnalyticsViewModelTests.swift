import XCTest
@testable import FitnessTracker

@MainActor
final class AnalyticsViewModelTests: XCTestCase {
    func testAnalyticsAggregatesCurrentAndPreviousPeriods() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let today = DateHelpers.startOfDay(Date())
        let currentWeekDate = today
        let currentWeekRange = DateHelpers.weekRange(containing: today)
        let anotherCurrentDate = try XCTUnwrap(
            [-1, 1, -2, 2, -3, 3]
                .compactMap { DateHelpers.calendar.date(byAdding: .day, value: $0, to: today) }
                .map(DateHelpers.startOfDay)
                .first { DateHelpers.contains($0, in: currentWeekRange) }
        )
        let previousWeekDate = try XCTUnwrap(DateHelpers.calendar.date(byAdding: .day, value: -7, to: today))

        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: currentWeekDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "10", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: anotherCurrentDate,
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
        await viewModel.reload()

        let pushCard = try XCTUnwrap(viewModel.cards.first(where: { $0.workoutType == .push }))
        let benchPress = try XCTUnwrap(pushCard.exercises.first(where: { $0.exerciseName == "Bench Press" }))

        XCTAssertEqual(pushCard.sessionCount, 2)
        XCTAssertEqual(benchPress.averageWeight, 15, accuracy: 0.001)
        XCTAssertEqual(benchPress.averageSets, 4)
        XCTAssertEqual(benchPress.averageReps, 9)
        XCTAssertEqual(benchPress.maxWeight, 20, accuracy: 0.001)
        XCTAssertEqual(benchPress.sessionCount, 2)
        XCTAssertEqual(try XCTUnwrap(benchPress.weightDelta), 10, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(benchPress.repsDelta), 2)
        XCTAssertFalse(viewModel.canNavigateForward)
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
