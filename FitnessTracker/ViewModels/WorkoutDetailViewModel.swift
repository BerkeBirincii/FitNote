import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class WorkoutDetailViewModel {
    private let workoutStore: WorkoutStore
    private let modelContext: ModelContext

    let workout: Workout
    var editor: WorkoutEditorState?
    var isEditing = false
    var toastMessage: String?
    var errorMessage: String?
    var isDeleteConfirmationPresented = false

    init(modelContext: ModelContext, workout: Workout) {
        self.modelContext = modelContext
        self.workout = workout
        self.workoutStore = WorkoutStore(modelContext: modelContext)
    }

    func startEditing() {
        guard let workoutType = workout.type else {
            editor = nil
            isEditing = false
            errorMessage = "This workout is missing a type and cannot be edited until a workout type is selected."
            return
        }

        let draft = WorkoutDraft(
            date: workout.date,
            workoutType: workoutType,
            exercises: workout.orderedExercises.enumerated().map { index, exercise in
                ExerciseDraft(
                    id: exercise.id,
                    exerciseName: ExerciseNormalizer.displayName(for: exercise.exerciseName),
                    weightText: FormatHelpers.decimalString(exercise.weightKg),
                    setsText: "\(exercise.sets)",
                    repsText: "\(exercise.reps)",
                    order: index
                )
            }
        )
        editor = WorkoutEditorState(modelContext: modelContext, draft: draft, excludedWorkoutID: workout.id)
        errorMessage = nil
        isEditing = true
    }

    func cancelEditing() {
        editor = nil
        isEditing = false
    }

    func saveChanges() -> Bool {
        guard let editor, let normalizedDraft = editor.normalizedDraft() else { return false }
        do {
            try workoutStore.updateWorkout(workout, with: normalizedDraft)
            toastMessage = Strings.WorkoutCreation.changeSaved
            isEditing = false
            self.editor = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteWorkout() -> Bool {
        do {
            try workoutStore.deleteWorkout(workout)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
