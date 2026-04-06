import Observation
import SwiftUI

struct DayDetailPopupView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: WorkoutDetailViewModel
    let onChanged: () async -> Void
    let onDeleted: (UUID) -> Void

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isEditing, let editor = viewModel.editor {
                    ExerciseTableView(editor: editor, actionTitle: Strings.General.saveChanges, action: {
                        if viewModel.saveChanges() {
                            Task { await onChanged() }
                        }
                    }, onClose: nil)
                } else {
                    List {
                        Section {
                            VStack(alignment: .leading, spacing: 8) {
                                TagBadgeView(
                                    text: viewModel.workout.type?.rawValue ?? viewModel.workout.workoutType,
                                    group: viewModel.workout.type
                                )
                                Text(DateHelpers.shortDate(viewModel.workout.date))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }

                        Section(Strings.WorkoutCreation.detailExercisesTitle) {
                            ForEach(viewModel.workout.orderedExercises) { exercise in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(ExerciseNormalizer.displayName(for: exercise.exerciseName))
                                        .font(.headline)
                                    Text(FormatHelpers.exerciseSummary(sets: exercise.sets, reps: exercise.reps, weightKg: exercise.weightKg))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        Section {
                            Button(Strings.WorkoutCreation.deleteWorkout, role: .destructive) {
                                viewModel.isDeleteConfirmationPresented = true
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background {
                        Color.white.ignoresSafeArea()
                    }
                }
            }
            .navigationTitle(Strings.WorkoutCreation.detailTitle)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(viewModel.isEditing ? Strings.General.cancel : Strings.General.close) {
                        if viewModel.isEditing {
                            viewModel.cancelEditing()
                        } else {
                            dismiss()
                        }
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    if !viewModel.isEditing {
                        Button(Strings.General.edit) {
                            viewModel.startEditing()
                        }
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if let toast = viewModel.toastMessage {
                ToastOverlayView(message: toast)
                    .task(id: toast) {
                        do {
                            try await Task.sleep(for: .seconds(2))
                        } catch {
                            return
                        }

                        guard !Task.isCancelled, viewModel.toastMessage == toast else { return }
                        viewModel.toastMessage = nil
                    }
            }
        }
        .alert(
            Strings.WorkoutCreation.deleteWorkoutConfirmationTitle,
            isPresented: $viewModel.isDeleteConfirmationPresented
        ) {
            Button(Strings.General.cancel, role: .cancel) { }
            Button(Strings.General.delete, role: .destructive) {
                let deletedWorkoutID = viewModel.workout.id
                if viewModel.deleteWorkout() {
                    onDeleted(deletedWorkoutID)
                }
            }
        } message: {
            Text(Strings.WorkoutCreation.deleteWorkoutConfirmationMessage)
        }
        .alert(
            Strings.General.errorTitle,
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            actions: {
                Button(Strings.General.done) {
                    viewModel.errorMessage = nil
                }
            },
            message: {
                Text(viewModel.errorMessage ?? "")
            }
        )
    }
}
