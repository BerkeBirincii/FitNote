import Observation
import SwiftUI

private enum CreationRoute: Hashable {
    case typeSelection
    case editor
    case preview
    case comparison
}

struct WorkoutCreationFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: WorkoutCreationViewModel
    let onCompleted: () async -> Void
    let onClose: (WorkoutCreationRecoverySnapshot?) -> Void

    @State private var path: [CreationRoute] = []
    @State private var isCloseConfirmationPresented = false
    @State private var toastMessage: String?
    @State private var hasConfiguredInitialState = false

    var body: some View {
        NavigationStack(path: $path) {
            WorkoutModeSelectionView { mode in
                viewModel.chooseMode(mode)
                path = [.typeSelection]
            }
            .navigationDestination(for: CreationRoute.self) { route in
                switch route {
                case .typeSelection:
                    WorkoutTypeSelectionView { type in
                        viewModel.prepareEditor(for: type)
                        if viewModel.editor != nil {
                            path.append(.editor)
                        }
                    }
                case .editor:
                    if let editor = viewModel.editor {
                        ExerciseTableView(
                            editor: editor,
                            actionTitle: Strings.General.preview,
                            action: { path.append(.preview) },
                            onClose: handleCloseTapped
                        )
                        .navigationTitle(viewModel.selectedType?.rawValue ?? Strings.General.customWorkout)
                    } else {
                        unavailableStateView(
                            title: "Workout editor unavailable",
                            message: "The workout editor could not be prepared for this flow.",
                            actionTitle: Strings.General.close,
                            action: handleCloseTapped
                        )
                    }
                case .preview:
                    if let editor = viewModel.editor {
                        WorkoutPreviewView(
                            workoutType: editor.draft.workoutType,
                            date: editor.draft.date,
                            rows: editor.previewRows(),
                            onEdit: { path.removeLast() },
                            onSave: {
                                if viewModel.saveWorkout() {
                                    path.append(.comparison)
                                }
                            },
                            isSaving: false
                        )
                    } else {
                        unavailableStateView(
                            title: "Workout preview unavailable",
                            message: "Return to workout setup and try again.",
                            actionTitle: "Choose Type Again",
                            action: { path = [.typeSelection] }
                        )
                    }
                case .comparison:
                    WorkoutDeltaView(comparisons: viewModel.comparisons) {
                        Task {
                            onClose(nil)
                            await onCompleted()
                            dismiss()
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Strings.General.close) {
                        handleCloseTapped()
                    }
                    .accessibilityIdentifier("creation.close")
                }
            }
        }
        .interactiveDismissDisabled(viewModel.hasRecoverableProgress)
        .task {
            configureInitialStateIfNeeded()
        }
        .overlay(alignment: .bottom) {
            if let toastMessage {
                ToastOverlayView(message: toastMessage)
                    .task(id: toastMessage) {
                        do {
                            try await Task.sleep(for: .seconds(2))
                        } catch {
                            return
                        }

                        guard !Task.isCancelled, self.toastMessage == toastMessage else { return }
                        self.toastMessage = nil
                    }
            }
        }
        .confirmationDialog(
            Strings.WorkoutCreation.discardDraftTitle,
            isPresented: $isCloseConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button(Strings.WorkoutCreation.saveDraftAndClose) {
                onClose(viewModel.recoverySnapshot)
                dismiss()
            }

            Button(Strings.WorkoutCreation.discardDraft, role: .destructive) {
                onClose(nil)
                dismiss()
            }

            Button(Strings.General.cancel, role: .cancel) { }
        } message: {
            Text(Strings.WorkoutCreation.discardDraftMessage)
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

    @ViewBuilder
    private func unavailableStateView(
        title: String,
        message: String,
        actionTitle: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 20) {
            ContentUnavailableView(title, systemImage: "exclamationmark.triangle", description: Text(message))

            Button(actionTitle, action: action)
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func configureInitialStateIfNeeded() {
        guard !hasConfiguredInitialState else { return }
        hasConfiguredInitialState = true
        guard viewModel.didRestoreDraft else { return }

        if viewModel.editor != nil {
            path = [.typeSelection, .editor]
        } else if viewModel.selectedMode != nil {
            path = [.typeSelection]
        }

        toastMessage = Strings.WorkoutCreation.restoredDraftNotice
    }

    private func handleCloseTapped() {
        guard viewModel.hasRecoverableProgress else {
            onClose(nil)
            dismiss()
            return
        }

        isCloseConfirmationPresented = true
    }
}
