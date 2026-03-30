import XCTest
@testable import FitnessTracker

@MainActor
final class AutocompleteTests: XCTestCase {
    func testSuggestionsRequireAtLeastTwoCharacters() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        editor.suggestionPool = ["Bench Press", "Barbell Row"]

        XCTAssertEqual(editor.suggestions(for: "b"), [])
    }

    func testSuggestionsPrioritizePrefixThenContainsThenFuzzyAndLimitToFive() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )

        editor.suggestionPool = [
            "Press Machine",
            "Preacher Curl",
            "Bench Press",
            "Shoulder Press",
            "Sprint",
            "Power Rack"
        ]

        let suggestions = editor.suggestions(for: "pr")
        XCTAssertEqual(
            suggestions,
            [
                "Preacher Curl",   // prefix group (alphabetical)
                "Press Machine",   // prefix group (alphabetical)
                "Bench Press",     // contains group (alphabetical)
                "Shoulder Press",  // contains group (alphabetical)
                "Sprint"           // contains group (alphabetical), fuzzy "Power Rack" truncated by max 5
            ]
        )
    }

    func testSuggestionsDeduplicateRepeatedValues() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        editor.suggestionPool = ["Bench Press", "Bench Press", "Bench Press Alt"]

        let suggestions = editor.suggestions(for: "be")
        XCTAssertEqual(suggestions, ["Bench Press", "Bench Press Alt"])
    }

    func testSuggestionsMatchTurkishAliasesAgainstBilingualOptions() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )

        let chestPress = ExerciseNormalizer.displayName(for: "Chest Press")
        let latPulldown = ExerciseNormalizer.displayName(for: "Lat Pulldown")
        editor.suggestionPool = [chestPress, latPulldown]

        XCTAssertEqual(editor.suggestions(for: "gogus"), [chestPress])
        XCTAssertEqual(editor.suggestions(for: "cekis"), [latPulldown])
    }
}
