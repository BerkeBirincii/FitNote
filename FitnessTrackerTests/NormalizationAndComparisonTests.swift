import XCTest
@testable import FitnessTracker

@MainActor
final class NormalizationAndComparisonTests: XCTestCase {
    func testExerciseNormalizerMapsAliases() {
        XCTAssertEqual(ExerciseNormalizer.normalize("  lat   pull down "), "Lat Pulldown")
        XCTAssertEqual(ExerciseNormalizer.normalize("bb curl"), "Barbell Curl")
        XCTAssertEqual(ExerciseNormalizer.normalize("custom move"), "Custom Move")
    }

    func testComparisonUsesNearestPreviousRecord() throws {
        let saveDate = DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 17))!
        let previousDate = DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 10))!
        let olderDate = DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 1))!

        let saved = [
            ExerciseSnapshot(
                exerciseName: "Bench Press",
                normalizedName: "Bench Press",
                weightKg: 22.5,
                reps: 9,
                sets: 3,
                workoutDate: saveDate,
                workoutID: UUID()
            )
        ]

        let history = [
            ExerciseSnapshot(
                exerciseName: "Bench Press",
                normalizedName: "Bench Press",
                weightKg: 15,
                reps: 8,
                sets: 3,
                workoutDate: olderDate,
                workoutID: UUID()
            ),
            ExerciseSnapshot(
                exerciseName: "Bench Press",
                normalizedName: "Bench Press",
                weightKg: 20,
                reps: 8,
                sets: 3,
                workoutDate: previousDate,
                workoutID: UUID()
            )
        ]

        let comparison = try XCTUnwrap(ComparisonEngine.compare(savedExercises: saved, allHistoricalExercises: history).first)
        XCTAssertEqual(try XCTUnwrap(comparison.weightDelta), 2.5, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(comparison.repsDelta), 1)
        XCTAssertFalse(comparison.isNew)
    }

    func testComparisonMarksNewAndUnchangedEntries() {
        let date = DateHelpers.startOfDay(Date())
        let saved = [
            ExerciseSnapshot(
                exerciseName: "Plank",
                normalizedName: "Plank",
                weightKg: 0,
                reps: 1,
                sets: 3,
                workoutDate: date,
                workoutID: UUID()
            ),
            ExerciseSnapshot(
                exerciseName: "Row",
                normalizedName: "Row",
                weightKg: 25,
                reps: 10,
                sets: 3,
                workoutDate: date,
                workoutID: UUID()
            )
        ]

        let history = [
            ExerciseSnapshot(
                exerciseName: "Row",
                normalizedName: "Row",
                weightKg: 25,
                reps: 10,
                sets: 3,
                workoutDate: DateHelpers.calendar.date(byAdding: .day, value: -2, to: date)!,
                workoutID: UUID()
            )
        ]

        let comparisons = ComparisonEngine.compare(savedExercises: saved, allHistoricalExercises: history)
        XCTAssertTrue(comparisons.contains(where: { $0.exerciseName == "Plank" && $0.isNew }))
        XCTAssertTrue(comparisons.contains(where: { $0.exerciseName == "Row" && $0.summaryText.contains(Strings.Comparison.samePerformance) }))
    }

    func testComparisonSummaryCombinesWeightAndRepDeltas() {
        let comparison = ExerciseComparison(
            exerciseName: "Bench Press",
            weightDelta: 2.5,
            repsDelta: 1,
            isNew: false
        )

        XCTAssertEqual(comparison.summaryText, "Bench Press — +2,5 kg, +1 tekrar")
    }

    func testComparisonSummaryShowsOnlyChangedMetricWhenOtherIsZero() {
        let repsOnly = ExerciseComparison(
            exerciseName: "Row",
            weightDelta: 0,
            repsDelta: 2,
            isNew: false
        )
        let weightOnly = ExerciseComparison(
            exerciseName: "Row",
            weightDelta: -1.5,
            repsDelta: 0,
            isNew: false
        )

        XCTAssertEqual(repsOnly.summaryText, "Row — +2 tekrar")
        XCTAssertEqual(weightOnly.summaryText, "Row — -1,5 kg")
    }

    func testComparisonSummaryTreatsTinyWeightDeltaAsUnchanged() {
        let comparison = ExerciseComparison(
            exerciseName: "Deadlift",
            weightDelta: 0.00001,
            repsDelta: 0,
            isNew: false
        )

        XCTAssertEqual(comparison.summaryText, "Deadlift — \(Strings.Comparison.samePerformance)")
    }
}
