import Observation
import SwiftUI
import UIKit

struct TemplateEditorView: View {
    private enum NumericField: Hashable {
        case weight(UUID)
        case sets(UUID)
        case reps(UUID)

        var exerciseID: UUID {
            switch self {
            case .weight(let id), .sets(let id), .reps(let id):
                id
            }
        }

        var validationField: ExerciseNumericField {
            switch self {
            case .weight:
                .weight
            case .sets:
                .sets
            case .reps:
                .reps
            }
        }
    }

    @Bindable var viewModel: TemplateEditorViewModel
    @State private var editMode: EditMode = .inactive
    @FocusState private var focusedField: NumericField?
    @State private var previousFocusedField: NumericField?

    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        TagBadgeView(text: viewModel.workoutType.rawValue, group: viewModel.workoutType)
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

                                VStack(alignment: .leading, spacing: 8) {
                                    TextField("0,0 kg", text: Binding(get: { draft.weightText }, set: { viewModel.updateWeight(at: index, value: $0) }))
                                        .keyboardType(.decimalPad)
                                        .focused($focusedField, equals: .weight(draft.id))
                                        .padding(12)
                                        .background(Color(uiColor: .secondarySystemBackground))
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                    if let error = validation.weight {
                                        validationText(error)
                                    }
                                }

                                HStack(alignment: .top, spacing: 12) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        TextField(Strings.WorkoutCreation.setsPlaceholder, text: Binding(get: { draft.setsText }, set: { viewModel.updateSets(at: index, value: $0) }))
                                            .keyboardType(.numberPad)
                                            .focused($focusedField, equals: .sets(draft.id))
                                            .padding(12)
                                            .background(Color(uiColor: .secondarySystemBackground))
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                        if let error = validation.sets {
                                            validationText(error)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 8) {
                                        TextField(Strings.WorkoutCreation.repsPlaceholder, text: Binding(get: { draft.repsText }, set: { viewModel.updateReps(at: index, value: $0) }))
                                            .keyboardType(.numberPad)
                                            .focused($focusedField, equals: .reps(draft.id))
                                            .padding(12)
                                            .background(Color(uiColor: .secondarySystemBackground))
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                        if let error = validation.reps {
                                            validationText(error)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 8)
                            .id(draft.id)
                        }
                        .onDelete(perform: viewModel.delete)
                        .onMove(perform: viewModel.move)
                    }
                }

                Section {
                    Button(Strings.General.addExercise) {
                        handleAddExercise(with: proxy)
                    }

                    Button(Strings.WorkoutCreation.saveTemplate) {
                        dismissKeyboard()
                        viewModel.save()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.canAttemptSave)

                    Button(Strings.General.resetToDefault, role: .destructive) {
                        dismissKeyboard()
                        viewModel.resetToDefault()
                    }
                    .disabled(viewModel.isSaving)
                }
            }
        }
        .navigationTitle(viewModel.workoutType.rawValue)
        .environment(\.editMode, $editMode)
        .onChange(of: focusedField) { newValue in
            defer { previousFocusedField = newValue }
            guard let oldValue = previousFocusedField, oldValue != newValue else { return }
            viewModel.markNumericFieldBlurred(exerciseID: oldValue.exerciseID, field: oldValue.validationField)
        }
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

    private func handleAddExercise(with proxy: ScrollViewProxy) {
        dismissKeyboard()
        if editMode == .active {
            withAnimation(.easeInOut) {
                editMode = .inactive
            }
        }

        viewModel.addExercise()

        guard let newExerciseID = viewModel.drafts.last?.id else { return }
        DispatchQueue.main.async {
            withAnimation(.easeInOut) {
                proxy.scrollTo(newExerciseID, anchor: .bottom)
            }
        }
    }

    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
