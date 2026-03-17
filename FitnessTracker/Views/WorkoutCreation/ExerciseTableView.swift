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

                    TagBadgeView(text: editor.draft.workoutType.rawValue, systemImage: editor.draft.workoutType.iconName)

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
                        index: index,
                        exerciseName: exercise.exerciseName,
                        weightText: exercise.weightText,
                        setsText: exercise.setsText,
                        repsText: exercise.repsText,
                        validation: editor.exerciseValidation(at: index),
                        suggestions: editor.suggestions(for: exercise.exerciseName),
                        onExerciseNameChanged: { editor.updateExerciseName(at: index, value: $0) },
                        onExerciseNameCommitted: { editor.commitExerciseName(at: index) },
                        onSuggestionSelected: { editor.updateExerciseName(at: index, value: $0) },
                        onWeightChanged: { editor.updateWeight(at: index, value: $0) },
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

                Button(actionTitle, action: action)
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                    .disabled(!editor.isValid || editor.isBusy)
            }
        }
        .listStyle(.plain)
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
}
