import Observation
import SwiftUI
import UIKit

struct ExerciseTableView: View {
    @Bindable var editor: WorkoutEditorState
    let actionTitle: String
    let helperText: String?
    let action: () -> Void

    @State private var editMode: EditMode = .inactive

    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Strings.WorkoutCreation.selectDate)
                            .font(.headline)

                        DatePicker(
                            Strings.WorkoutCreation.selectDate,
                            selection: Binding(
                                get: { editor.draft.date },
                                set: { editor.setDate($0) }
                            ),
                            in: editor.dateRange,
                            displayedComponents: .date
                        )
                        .labelsHidden()

                        if let dateError = editor.dateValidationMessage {
                            Text(dateError)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }

                        TagBadgeView(text: editor.draft.workoutType.rawValue, group: editor.draft.workoutType)

                        if let helperText, !helperText.isEmpty {
                            Text(helperText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if let workoutError = editor.workoutValidationMessage {
                    Section {
                        Text(workoutError)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    ForEach(Array(editor.draft.exercises.enumerated()), id: \.element.id) { index, exercise in
                        ExerciseRowView(
                            exerciseID: exercise.id,
                            index: index,
                            exerciseName: exercise.exerciseName,
                            setsText: exercise.setsText,
                            repsText: exercise.repsText,
                            validation: editor.exerciseValidation(at: index),
                            suggestions: editor.suggestions(for: exercise.exerciseName),
                            weight: Binding(
                                get: { editor.weightValue(at: index) },
                                set: { editor.updateWeight(at: index, value: $0) }
                            ),
                            showWeightError: editor.shouldShowWeightError(at: index),
                            showSetsError: editor.shouldShowSetsError(at: index),
                            showRepsError: editor.shouldShowRepsError(at: index),
                            weightShakeTrigger: editor.weightShakeTrigger(at: index),
                            setsShakeTrigger: editor.setsShakeTrigger(at: index),
                            repsShakeTrigger: editor.repsShakeTrigger(at: index),
                            onExerciseNameChanged: { editor.updateExerciseName(at: index, value: $0) },
                            onExerciseNameCommitted: { editor.commitExerciseName(at: index) },
                            onSuggestionSelected: { editor.updateExerciseName(at: index, value: $0) },
                            onSetsChanged: { editor.updateSets(at: index, value: $0) },
                            onRepsChanged: { editor.updateReps(at: index, value: $0) }
                        )
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: editor.deleteExercises)
                    .onMove(perform: editor.moveExercises)
                }

                Section {
                    Button(Strings.General.addExercise) {
                        editor.addExercise()
                    }
                    .frame(maxWidth: .infinity)

                    Button(actionTitle) {
                        handleSubmit(with: proxy)
                    }
                        .frame(maxWidth: .infinity)
                        .buttonStyle(.borderedProminent)
                        .disabled(editor.isBusy)
                }
            }
            .listStyle(.plain)
        }
        .environment(\.editMode, $editMode)
        .toolbar {
            if !editor.draft.exercises.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(editMode == .active ? Strings.General.done : Strings.General.reorder) {
                        withAnimation(.easeInOut) {
                            editMode = editMode == .active ? .inactive : .active
                        }
                    }
                }
            }

            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(Strings.General.done) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }

    private func handleSubmit(with proxy: ScrollViewProxy) {
        let scrollStartDelay = 0.2
        let scrollDuration = 0.4
        let scrollSettleDelay = 0.15

        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)

        guard !editor.prepareForSubmit() else {
            action()
            return
        }

        guard let firstInvalidExerciseID = editor.firstInvalidExerciseID else {
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + scrollStartDelay) {
            withAnimation(.easeInOut(duration: scrollDuration)) {
                proxy.scrollTo(firstInvalidExerciseID, anchor: .top)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + scrollStartDelay + scrollDuration + scrollSettleDelay) {
            editor.triggerShake(for: firstInvalidExerciseID)
        }
    }
}
