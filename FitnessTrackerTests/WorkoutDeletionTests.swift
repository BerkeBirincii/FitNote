import SwiftData
import XCTest
@testable import FitnessTracker

@MainActor
final class WorkoutDeletionTests: XCTestCase {
    func testDeleteWorkoutRemovesWorkoutAndExercisesFromStore() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)

        let workout = try store.insertWorkout(
            from: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    ExerciseDraft(exerciseName: "Bench Press", weightText: "80", setsText: "4", repsText: "6", order: 0),
                    ExerciseDraft(exerciseName: "Incline Press", weightText: "60", setsText: "3", repsText: "8", order: 1)
                ]
            )
        )

        XCTAssertEqual(try store.fetchAllWorkouts().count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<ExerciseEntry>()).count, 2)

        try store.deleteWorkout(workout)

        XCTAssertTrue(try store.fetchAllWorkouts().isEmpty)
        XCTAssertTrue(try context.fetch(FetchDescriptor<ExerciseEntry>()).isEmpty)
    }

    func testHandleDeletedWorkoutClearsSelectionAndCachedLists() async throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let today = DateHelpers.startOfDay(Date())
        let yesterday = try XCTUnwrap(DateHelpers.calendar.date(byAdding: .day, value: -1, to: today))

        let todayWorkout = try store.insertWorkout(
            from: WorkoutDraft(
                date: today,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "80", setsText: "4", repsText: "6", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: yesterday,
                workoutType: .pull,
                exercises: [ExerciseDraft(exerciseName: "Barbell Row", weightText: "70", setsText: "4", repsText: "8", order: 0)]
            )
        )

        let viewModel = HomeViewModel(modelContext: context)
        try await viewModel.refresh()
        viewModel.selectedWorkout = todayWorkout

        viewModel.handleDeletedWorkout(id: todayWorkout.id)

        XCTAssertNil(viewModel.selectedWorkout)
        XCTAssertEqual(viewModel.allWorkouts.count, 1)
        XCTAssertEqual(viewModel.recentWorkouts.count, 1)
        XCTAssertFalse(viewModel.allWorkouts.contains(where: { $0.id == todayWorkout.id }))
        XCTAssertFalse(viewModel.recentWorkouts.contains(where: { $0.id == todayWorkout.id }))
    }
}
