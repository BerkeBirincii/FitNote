import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class WorkoutCreationViewModel {
    private let templateService: TemplatePersistenceService
    private let workoutStore: WorkoutStore
    private let modelContext: ModelContext

    var selectedMode: WorkoutMode?
    var selectedType: WorkoutType?
    var editor: WorkoutEditorState?
    var comparisons: [ExerciseComparison] = []
    var errorMessage: String?
    var quickAddSourceDescription: String?

    init(modelContext: ModelContext, initialDate: Date) {
        self.modelContext = modelContext
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.workoutStore = WorkoutStore(modelContext: modelContext)
        self.initialDate = DateHelpers.startOfDay(initialDate)
    }

    let initialDate: Date

    func chooseMode(_ mode: WorkoutMode) {
        selectedMode = mode
    }

    func prepareEditor(for type: WorkoutType) {
        selectedType = type
        do {
            let exercises: [ExerciseDraft]
            switch selectedMode {
            case .quickAdd:
                try templateService.seedTemplatesIfNeeded()
                let templateDrafts = try templateService.templateDrafts(for: type)
                let safeDrafts = templateDrafts.isEmpty ? DefaultExerciseProvider.templateDrafts(for: type) : templateDrafts
                exercises = safeDrafts.enumerated().map { index, draft in
                    ExerciseDraft(
                        exerciseName: draft.exerciseName,
                        weightText: draft.weightText,
                        setsText: draft.setsText,
                        repsText: draft.repsText,
                        order: index
                    )
                }
                quickAddSourceDescription = Strings.WorkoutCreation.loadedSavedTemplate
            case .manualAdd, .none:
                exercises = []
                quickAddSourceDescription = nil
            }

            editor = WorkoutEditorState(
                modelContext: modelContext,
                draft: WorkoutDraft(date: initialDate, workoutType: type, exercises: exercises),
                excludedWorkoutID: nil
            )
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            quickAddSourceDescription = nil
        }
    }

    func saveWorkout() -> Bool {
        guard let editor else {
            errorMessage = "Unable to save workout because the editor is unavailable."
            return false
        }

        guard let normalizedDraft = editor.normalizedDraft() else {
            errorMessage = editor.supportingDataErrorMessage ?? "Please fix the highlighted workout details before saving."
            return false
        }

        do {
            let historical = try workoutStore.historicalSnapshots()
            let savedWorkout = try workoutStore.insertWorkout(from: normalizedDraft)
            let savedSnapshots = savedWorkout.orderedExercises.map { exercise in
                ExerciseSnapshot(
                    exerciseName: exercise.exerciseName,
                    normalizedName: ExerciseNormalizer.normalize(exercise.exerciseName),
                    weightKg: exercise.weightKg,
                    reps: exercise.reps,
                    sets: exercise.sets,
                    workoutDate: savedWorkout.date,
                    workoutID: savedWorkout.id
                )
            }
            comparisons = ComparisonEngine.compare(savedExercises: savedSnapshots, allHistoricalExercises: historical)
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
