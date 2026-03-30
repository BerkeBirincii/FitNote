import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class WorkoutCreationViewModel {
    private let workoutStore: WorkoutStore
    private let templateService: TemplatePersistenceService
    private let modelContext: ModelContext

    var selectedMode: WorkoutMode?
    var selectedType: WorkoutType?
    var editor: WorkoutEditorState?
    var comparisons: [ExerciseComparison] = []
    var errorMessage: String?
    private(set) var didRestoreDraft = false
    private(set) var didSaveWorkout = false

    init(
        modelContext: ModelContext,
        initialDate: Date,
        restoredSnapshot: WorkoutCreationRecoverySnapshot? = nil
    ) {
        self.modelContext = modelContext
        self.workoutStore = WorkoutStore(modelContext: modelContext)
        self.templateService = TemplatePersistenceService(modelContext: modelContext)
        self.initialDate = DateHelpers.startOfDay(initialDate)

        if let restoredSnapshot, restoredSnapshot.matches(initialDate: self.initialDate) {
            restore(from: restoredSnapshot)
        }
    }

    let initialDate: Date

    var recoverySnapshot: WorkoutCreationRecoverySnapshot? {
        guard !didSaveWorkout, let selectedMode else { return nil }

        return WorkoutCreationRecoverySnapshot(
            initialDate: initialDate,
            selectedMode: selectedMode,
            selectedType: selectedType,
            draft: editor?.draft
        )
    }

    var hasRecoverableProgress: Bool {
        recoverySnapshot != nil
    }

    func chooseMode(_ mode: WorkoutMode) {
        selectedMode = mode
        selectedType = nil
        editor = nil
        comparisons = []
        errorMessage = nil
        didSaveWorkout = false
    }

    func prepareEditor(for type: WorkoutType) {
        selectedType = type
        didSaveWorkout = false
        let exercises: [ExerciseDraft]
        do {
            switch selectedMode {
            case .quickAdd:
                exercises = try templateService.quickAddDrafts(for: type)
            case .manualAdd, .none:
                exercises = []
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            exercises = []
        }

        editor = WorkoutEditorState(
            modelContext: modelContext,
            draft: WorkoutDraft(date: initialDate, workoutType: type, exercises: exercises),
            excludedWorkoutID: nil
        )
    }

    func saveWorkout() -> Bool {
        guard let editor else {
            errorMessage = "Düzenleyici açılamadığı için antrenman kaydedilemedi."
            return false
        }

        guard let normalizedDraft = editor.normalizedDraft() else {
            errorMessage = editor.supportingDataErrorMessage ?? "Kaydetmeden önce vurgulanan antrenman alanlarını düzelt."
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
            didSaveWorkout = true
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func restore(from snapshot: WorkoutCreationRecoverySnapshot) {
        selectedMode = snapshot.selectedMode
        selectedType = snapshot.selectedType
        didRestoreDraft = true

        guard let draft = snapshot.draft else { return }
        editor = WorkoutEditorState(modelContext: modelContext, draft: draft, excludedWorkoutID: nil)
    }
}
