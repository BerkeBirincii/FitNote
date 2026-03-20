import SwiftData
import XCTest
@testable import FitnessTracker

@MainActor
final class TemplateAndValidationTests: XCTestCase {
    func testTemplateSaveAndQuickAddUsePersistedTemplate() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try templateService.seedTemplatesIfNeeded()

        try templateService.saveTemplate(
            type: .push,
            drafts: [
                TemplateExerciseDraft(exerciseName: "Custom Press", weightText: "42,5", setsText: "4", repsText: "10", order: 0)
            ]
        )

        let viewModel = WorkoutCreationViewModel(modelContext: context, initialDate: Date())
        viewModel.chooseMode(.quickAdd)
        viewModel.prepareEditor(for: .push)

        let editor = try XCTUnwrap(viewModel.editor)
        XCTAssertEqual(editor.draft.exercises.first?.exerciseName, "Custom Press")
        XCTAssertEqual(editor.draft.exercises.first?.weightText, "42,5")
    }

    func testQuickAddLeavesNumericFieldsBlankForSeededDefaultTemplate() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try templateService.seedTemplatesIfNeeded()

        let viewModel = WorkoutCreationViewModel(modelContext: context, initialDate: Date())
        viewModel.chooseMode(.quickAdd)
        viewModel.prepareEditor(for: .push)

        let editor = try XCTUnwrap(viewModel.editor)
        let firstExercise = try XCTUnwrap(editor.draft.exercises.first)
        XCTAssertEqual(firstExercise.exerciseName, DefaultExerciseProvider.exercises(for: .push).first)
        XCTAssertEqual(firstExercise.weightText, "")
        XCTAssertEqual(firstExercise.setsText, "")
        XCTAssertEqual(firstExercise.repsText, "")
    }

    func testResetTemplateRestoresDefaultExercises() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try templateService.seedTemplatesIfNeeded()

        try templateService.saveTemplate(
            type: .arms,
            drafts: [TemplateExerciseDraft(exerciseName: "Only One", weightText: "10", setsText: "3", repsText: "8", order: 0)]
        )
        try templateService.resetTemplate(for: .arms)

        let drafts = try templateService.templateDrafts(for: .arms)
        XCTAssertEqual(drafts.first?.exerciseName, DefaultExerciseProvider.exercises(for: .arms).first)
        XCTAssertGreaterThan(drafts.count, 1)
    }

    func testTemplateEditorAddExerciseAppendsNewDraftWithDefaults() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try templateService.seedTemplatesIfNeeded()

        let viewModel = TemplateEditorViewModel(modelContext: context, workoutType: .push)
        let initialCount = viewModel.drafts.count

        viewModel.addExercise()

        let newDraft = try XCTUnwrap(viewModel.drafts.last)
        XCTAssertEqual(viewModel.drafts.count, initialCount + 1)
        XCTAssertEqual(newDraft.exerciseName, "")
        XCTAssertEqual(newDraft.weightText, "0")
        XCTAssertEqual(newDraft.setsText, "3")
        XCTAssertEqual(newDraft.repsText, "8")
        XCTAssertEqual(newDraft.order, initialCount)
        XCTAssertTrue(viewModel.hasUnsavedChanges)
    }

    func testDuplicateDayValidationBlocksDraft() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )

        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .pull,
                exercises: [ExerciseDraft(exerciseName: "Lat Pulldown", weightText: "30", setsText: "3", repsText: "10", order: 0)]
            )
        )

        XCTAssertEqual(editor.dateValidationMessage, Strings.Validation.duplicateWorkoutDate)
        XCTAssertFalse(editor.isValid)
    }

    func testFutureDateValidationBlocksCreateAndEdit() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let futureDate = DateHelpers.calendar.date(byAdding: .day, value: 1, to: Date())!

        let createEditor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: futureDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )

        XCTAssertEqual(createEditor.dateValidationMessage, Strings.Validation.futureDate)
        XCTAssertFalse(createEditor.isValid)

        let store = WorkoutStore(modelContext: context)
        let workout = try store.insertWorkout(
            from: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        let editEditor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: futureDate,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            ),
            excludedWorkoutID: workout.id
        )

        XCTAssertEqual(editEditor.dateValidationMessage, Strings.Validation.futureDate)
        XCTAssertFalse(editEditor.isValid)
    }

    func testEditModeAllowsKeepingSameDateForExcludedWorkout() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let workout = try store.insertWorkout(
            from: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )

        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: workout.date,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            ),
            excludedWorkoutID: workout.id
        )

        XCTAssertNil(editor.dateValidationMessage)
        XCTAssertTrue(editor.isValid)
    }

    func testEditDateChangeToExistingWorkoutDateIsBlockedImmediately() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let store = WorkoutStore(modelContext: context)
        let today = DateHelpers.startOfDay(Date())
        let yesterday = DateHelpers.calendar.date(byAdding: .day, value: -1, to: today)!

        let firstWorkout = try store.insertWorkout(
            from: WorkoutDraft(
                date: today,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            )
        )
        _ = try store.insertWorkout(
            from: WorkoutDraft(
                date: yesterday,
                workoutType: .pull,
                exercises: [ExerciseDraft(exerciseName: "Lat Pulldown", weightText: "30", setsText: "3", repsText: "10", order: 0)]
            )
        )

        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: firstWorkout.date,
                workoutType: .push,
                exercises: [ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "3", repsText: "8", order: 0)]
            ),
            excludedWorkoutID: firstWorkout.id
        )

        XCTAssertNil(editor.dateValidationMessage)
        editor.setDate(yesterday)
        XCTAssertEqual(editor.dateValidationMessage, Strings.Validation.duplicateWorkoutDate)
        XCTAssertFalse(editor.isValid)
    }

    func testTemplateSaveWithInvalidNumericValuesFallsBackToDefaults() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try templateService.seedTemplatesIfNeeded()

        try templateService.saveTemplate(
            type: .legs,
            drafts: [
                TemplateExerciseDraft(exerciseName: "Custom Leg Move", weightText: "abc", setsText: "x", repsText: "", order: 0)
            ]
        )

        let drafts = try templateService.templateDrafts(for: .legs)
        let first = try XCTUnwrap(drafts.first)
        XCTAssertEqual(first.exerciseName, "Custom Leg Move")
        XCTAssertEqual(first.weightText, "0")
        XCTAssertEqual(first.setsText, "3")
        XCTAssertEqual(first.repsText, "8")
    }

    func testQuickAddUsesLatestTemplateAfterMultipleSaves() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try templateService.seedTemplatesIfNeeded()

        try templateService.saveTemplate(
            type: .push,
            drafts: [TemplateExerciseDraft(exerciseName: "Old Press", weightText: "10", setsText: "3", repsText: "8", order: 0)]
        )
        try templateService.saveTemplate(
            type: .push,
            drafts: [TemplateExerciseDraft(exerciseName: "Latest Press", weightText: "15", setsText: "4", repsText: "9", order: 0)]
        )

        let viewModel = WorkoutCreationViewModel(modelContext: context, initialDate: Date())
        viewModel.chooseMode(.quickAdd)
        viewModel.prepareEditor(for: .push)

        let editor = try XCTUnwrap(viewModel.editor)
        let firstExercise = try XCTUnwrap(editor.draft.exercises.first)
        XCTAssertEqual(firstExercise.exerciseName, "Latest Press")
        XCTAssertEqual(firstExercise.weightText, "15")
        XCTAssertEqual(firstExercise.setsText, "4")
        XCTAssertEqual(firstExercise.repsText, "9")
    }

    func testZeroInputValidationUsesDedicatedMessages() {
        XCTAssertEqual(
            ExerciseInputValidation.weightError(for: "0"),
            Strings.Validation.weightZeroNotAllowed
        )
        XCTAssertEqual(
            ExerciseInputValidation.weightError(for: "0,0"),
            Strings.Validation.weightZeroNotAllowed
        )
        XCTAssertEqual(
            ExerciseInputValidation.setsError(for: "0"),
            Strings.Validation.setOrRepZeroNotAllowed
        )
        XCTAssertEqual(
            ExerciseInputValidation.repsError(for: "0"),
            Strings.Validation.setOrRepZeroNotAllowed
        )
    }

    func testWorkoutEditorRevealsZeroValidationOnBlurAndSubmitAttempt() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    ExerciseDraft(
                        exerciseName: "Bench Press",
                        weightText: "0",
                        setsText: "0",
                        repsText: "0",
                        order: 0
                    )
                ]
            )
        )

        XCTAssertFalse(editor.isValid)
        XCTAssertNil(editor.exerciseValidation(at: 0).weight)
        XCTAssertNil(editor.exerciseValidation(at: 0).sets)
        XCTAssertNil(editor.exerciseValidation(at: 0).reps)

        editor.markNumericFieldBlurred(at: 0, field: .weight)
        XCTAssertEqual(editor.exerciseValidation(at: 0).weight, Strings.Validation.weightZeroNotAllowed)
        XCTAssertNil(editor.exerciseValidation(at: 0).sets)
        XCTAssertNil(editor.exerciseValidation(at: 0).reps)

        XCTAssertFalse(editor.prepareForSubmit())
        XCTAssertEqual(editor.exerciseValidation(at: 0).weight, Strings.Validation.weightZeroNotAllowed)
        XCTAssertEqual(editor.exerciseValidation(at: 0).sets, Strings.Validation.setOrRepZeroNotAllowed)
        XCTAssertEqual(editor.exerciseValidation(at: 0).reps, Strings.Validation.setOrRepZeroNotAllowed)
        XCTAssertNil(editor.normalizedDraft())
    }

    func testTemplateSaveAttemptRevealsZeroValidationAndBlocksPersistence() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let viewModel = TemplateEditorViewModel(modelContext: context, workoutType: .push)
        viewModel.drafts = [
            TemplateExerciseDraft(
                exerciseName: "Bench Press",
                weightText: "0",
                setsText: "0",
                repsText: "0",
                order: 0
            )
        ]

        XCTAssertTrue(viewModel.canAttemptSave)
        XCTAssertFalse(viewModel.isValid)
        XCTAssertNil(viewModel.validation(at: 0).weight)
        XCTAssertNil(viewModel.validation(at: 0).sets)
        XCTAssertNil(viewModel.validation(at: 0).reps)

        viewModel.save()

        XCTAssertEqual(viewModel.validation(at: 0).weight, Strings.Validation.weightZeroNotAllowed)
        XCTAssertEqual(viewModel.validation(at: 0).sets, Strings.Validation.setOrRepZeroNotAllowed)
        XCTAssertEqual(viewModel.validation(at: 0).reps, Strings.Validation.setOrRepZeroNotAllowed)
    }

    func testSubmitAttemptFlagsAllInvalidWeightFieldsForDisplay() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    ExerciseDraft(exerciseName: "Bench Press", weightText: "0", setsText: "3", repsText: "8", order: 0),
                    ExerciseDraft(exerciseName: "Incline Press", weightText: "", setsText: "3", repsText: "8", order: 1),
                    ExerciseDraft(exerciseName: "Shoulder Press", weightText: "12,5", setsText: "3", repsText: "8", order: 2)
                ]
            )
        )

        XCTAssertFalse(editor.shouldShowWeightError(at: 0))
        XCTAssertFalse(editor.shouldShowWeightError(at: 1))
        XCTAssertFalse(editor.shouldShowWeightError(at: 2))

        XCTAssertFalse(editor.prepareForSubmit())
        XCTAssertTrue(editor.shouldShowWeightError(at: 0))
        XCTAssertTrue(editor.shouldShowWeightError(at: 1))
        XCTAssertFalse(editor.shouldShowWeightError(at: 2))
    }

    func testWeightErrorClearsImmediatelyAfterEnteringValidValue() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    ExerciseDraft(exerciseName: "Bench Press", weightText: "0", setsText: "3", repsText: "8", order: 0)
                ]
            )
        )

        XCTAssertFalse(editor.prepareForSubmit())
        XCTAssertTrue(editor.shouldShowWeightError(at: 0))

        editor.updateWeight(at: 0, value: 15)

        XCTAssertEqual(editor.weightValue(at: 0), 15)
        XCTAssertFalse(editor.shouldShowWeightError(at: 0))
    }

    func testSubmitAttemptFlagsInvalidSetAndRepFieldsForDisplay() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "0", repsText: "8", order: 0),
                    ExerciseDraft(exerciseName: "Incline Press", weightText: "25", setsText: "3", repsText: "", order: 1),
                    ExerciseDraft(exerciseName: "Shoulder Press", weightText: "12,5", setsText: "4", repsText: "10", order: 2)
                ]
            )
        )

        XCTAssertFalse(editor.shouldShowSetsError(at: 0))
        XCTAssertFalse(editor.shouldShowRepsError(at: 1))

        XCTAssertFalse(editor.prepareForSubmit())
        XCTAssertTrue(editor.shouldShowSetsError(at: 0))
        XCTAssertFalse(editor.shouldShowSetsError(at: 1))
        XCTAssertTrue(editor.shouldShowRepsError(at: 1))
        XCTAssertFalse(editor.shouldShowRepsError(at: 2))
    }

    func testSetAndRepErrorsClearImmediatelyAfterEnteringValidValues() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "0", repsText: "0", order: 0)
                ]
            )
        )

        XCTAssertFalse(editor.prepareForSubmit())
        XCTAssertTrue(editor.shouldShowSetsError(at: 0))
        XCTAssertTrue(editor.shouldShowRepsError(at: 0))

        editor.updateSets(at: 0, value: "4")
        editor.updateReps(at: 0, value: "10")

        XCTAssertFalse(editor.shouldShowSetsError(at: 0))
        XCTAssertFalse(editor.shouldShowRepsError(at: 0))
    }

    func testPrepareForSubmitStoresFirstInvalidExerciseIDForScrollTarget() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let firstInvalid = ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "0", repsText: "8", order: 0)
        let secondInvalid = ExerciseDraft(exerciseName: "Incline Press", weightText: "0", setsText: "3", repsText: "8", order: 1)
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    firstInvalid,
                    secondInvalid
                ]
            )
        )

        XCTAssertFalse(editor.prepareForSubmit())
        XCTAssertEqual(editor.firstInvalidExerciseID, firstInvalid.id)
    }

    func testTriggerShakeTargetsOnlyInvalidFieldsOnSelectedExercise() throws {
        let container = try TestContainerFactory.makeContainer()
        let context = container.mainContext
        let firstInvalid = ExerciseDraft(exerciseName: "Bench Press", weightText: "20", setsText: "0", repsText: "8", order: 0)
        let secondInvalid = ExerciseDraft(exerciseName: "Incline Press", weightText: "0", setsText: "3", repsText: "8", order: 1)
        let editor = WorkoutEditorState(
            modelContext: context,
            draft: WorkoutDraft(
                date: Date(),
                workoutType: .push,
                exercises: [
                    firstInvalid,
                    secondInvalid
                ]
            )
        )

        XCTAssertFalse(editor.prepareForSubmit())
        editor.triggerShake(for: firstInvalid.id)

        XCTAssertEqual(editor.weightShakeTrigger(at: 0), 0)
        XCTAssertEqual(editor.setsShakeTrigger(at: 0), 1)
        XCTAssertEqual(editor.repsShakeTrigger(at: 0), 0)
        XCTAssertEqual(editor.weightShakeTrigger(at: 1), 0)
        XCTAssertEqual(editor.setsShakeTrigger(at: 1), 0)
        XCTAssertEqual(editor.repsShakeTrigger(at: 1), 0)
    }
}
