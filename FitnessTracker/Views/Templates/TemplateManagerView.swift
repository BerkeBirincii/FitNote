import SwiftData
import SwiftUI

struct TemplateManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var templates: [WorkoutTemplate]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(WorkoutType.allCases) { type in
                        NavigationLink {
                            TemplateEditorView(viewModel: TemplateEditorViewModel(modelContext: modelContext, workoutType: type))
                        } label: {
                            HStack(spacing: 12) {
                                MuscleIcon(group: type, size: 24)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(type.rawValue)
                                    Text(Strings.Templates.exerciseCount(exerciseCount(for: type)))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } footer: {
                    Text(Strings.Templates.quickAddUsesAllTemplates)
                }
            }
            .scrollContentBackground(.hidden)
            .background {
                Color.white.ignoresSafeArea()
            }
            .navigationTitle(Strings.Templates.title)
        }
    }

    private func exerciseCount(for type: WorkoutType) -> Int {
        if let template = templates.first(where: { $0.workoutType == type.rawValue }) {
            return template.orderedExercises.count
        }
        return DefaultExerciseProvider.exercises(for: type).count
    }
}

#Preview {
    TemplateManagerView()
        .modelContainer(PreviewData.previewContainer)
}
