import Observation
import SwiftUI
import UIKit

struct TemplateEditorView: View {
    @Bindable var viewModel: TemplateEditorViewModel
    @State private var editMode: EditMode = .inactive

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    TagBadgeView(text: viewModel.workoutType.rawValue, systemImage: viewModel.workoutType.iconName)
                    Text(viewModel.exerciseCountText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(viewModel.quickAddInfoText)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if viewModel.hasUnsavedChanges {
                        Text(Strings.Templates.unsavedChanges)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.accentColor)
                    }
                }
                .padding(.vertical, 4)
            }

            if viewModel.isLoading {
                Section {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .padding(.vertical, 12)
                }
            } else if viewModel.drafts.isEmpty {
                Section {
                    Text(Strings.Templates.emptyMessage)
                        .foregroundStyle(.secondary)
                }
            } else {
                Section {
                    ForEach(Array(viewModel.drafts.enumerated()), id: \.element.id) { index, draft in
                        let validation = viewModel.validation(at: index)

                        VStack(alignment: .leading, spacing: 12) {
                            ExerciseNameTextField(
                                title: Strings.WorkoutCreation.exerciseName,
                                text: Binding(get: { draft.exerciseName }, set: { viewModel.updateExerciseName(at: index, value: $0) }),
                                suggestions: viewModel.suggestions(for: draft.exerciseName),
                                onSuggestionSelected: { viewModel.updateExerciseName(at: index, value: $0) },
                                onCommit: { viewModel.commitExerciseName(at: index) }
                            )

                            if let error = validation.exerciseName {
                                validationText(error)
                            }

                            TextField("0,0 kg", text: Binding(get: { draft.weightText }, set: { viewModel.updateWeight(at: index, value: $0) }))
                                .keyboardType(.decimalPad)
                                .padding(12)
                                .background(Color(uiColor: .secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            if let error = validation.weight {
                                validationText(error)
                            }

                            HStack(spacing: 12) {
                                TextField("3", text: Binding(get: { draft.setsText }, set: { viewModel.updateSets(at: index, value: $0) }))
                                    .keyboardType(.numberPad)
                                    .padding(12)
                                    .background(Color(uiColor: .secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                TextField("8", text: Binding(get: { draft.repsText }, set: { viewModel.updateReps(at: index, value: $0) }))
                                    .keyboardType(.numberPad)
                                    .padding(12)
                                    .background(Color(uiColor: .secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }

                            if let setsError = validation.sets {
                                validationText(setsError)
                            }

                            if let repsError = validation.reps {
                                validationText(repsError)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .onDelete(perform: viewModel.delete)
                    .onMove(perform: viewModel.move)
                }
            }

            Section {
                Button(Strings.General.addExercise) {
                    viewModel.addExercise()
                }

                Button(Strings.WorkoutCreation.saveTemplate) {
                    viewModel.save()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canSave)

                Button(Strings.General.resetToDefault, role: .destructive) {
                    viewModel.resetToDefault()
                }
                .disabled(viewModel.isSaving)
            }
        }
        .navigationTitle(viewModel.workoutType.rawValue)
        .environment(\.editMode, $editMode)
        .refreshable {
            viewModel.load()
        }
        .toolbar {
            if !viewModel.drafts.isEmpty {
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
        .overlay(alignment: .bottom) {
            if let toast = viewModel.toastMessage {
                ToastOverlayView(message: toast)
                    .task {
                        try? await Task.sleep(for: .seconds(2))
                        viewModel.toastMessage = nil
                    }
            }
        }
        .overlay {
            if viewModel.isSaving {
                ZStack {
                    Color.black.opacity(0.12)
                        .ignoresSafeArea()
                    ProgressView(Strings.Templates.saving)
                        .padding(16)
                        .background(Color(uiColor: .systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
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

    private func validationText(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.red)
    }
}
