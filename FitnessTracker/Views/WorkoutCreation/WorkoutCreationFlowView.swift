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

    @State private var path: [CreationRoute] = []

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
                            actionTitle: Strings.General.preview
                        ) {
                            path.append(.preview)
                        }
                        .navigationTitle(viewModel.selectedType?.rawValue ?? Strings.General.customWorkout)
                    } else {
                        unavailableStateView(
                            title: "Workout editor unavailable",
                            message: "The workout editor could not be prepared for this flow.",
                            actionTitle: Strings.General.close,
                            action: dismiss.callAsFunction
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
                            await onCompleted()
                            dismiss()
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(Strings.General.close) {
                        dismiss()
                    }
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
}
