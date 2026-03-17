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
            WorkoutModeSelectionView(date: viewModel.initialDate) { mode in
                viewModel.chooseMode(mode)
                path = [.typeSelection]
            }
            .navigationDestination(for: CreationRoute.self) { route in
                switch route {
                case .typeSelection:
                    WorkoutTypeSelectionView { type in
                        viewModel.prepareEditor(for: type)
                        path.append(.editor)
                    }
                case .editor:
                    if let editor = viewModel.editor {
                        ExerciseTableView(
                            editor: editor,
                            actionTitle: Strings.General.preview,
                            helperText: viewModel.quickAddSourceDescription
                        ) {
                            path.append(.preview)
                        }
                        .navigationTitle(viewModel.selectedType?.rawValue ?? Strings.General.customWorkout)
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
                    }
                case .comparison:
                    ComparisonSummaryView(comparisons: viewModel.comparisons) {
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
}
