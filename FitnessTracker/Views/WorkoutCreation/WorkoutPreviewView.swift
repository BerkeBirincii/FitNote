import SwiftUI

struct WorkoutPreviewView: View {
    let workoutType: WorkoutType
    let date: Date
    let rows: [(id: UUID, text: String)]
    let onEdit: () -> Void
    let onSave: () -> Void
    let isSaving: Bool

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    TagBadgeView(text: workoutType.rawValue, group: workoutType)
                    Text(DateHelpers.shortDate(date))
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section(Strings.WorkoutCreation.previewSectionTitle) {
                if rows.isEmpty {
                    Text(Strings.WorkoutCreation.noExercisesPreview)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(rows, id: \.id) { row in
                        Text(row.text)
                    }
                }
            }

            Section {
                Button(Strings.WorkoutCreation.editDraft, action: onEdit)
                Button(Strings.General.saveWorkout, action: onSave)
                    .buttonStyle(.borderedProminent)
                    .disabled(isSaving)
            }
        }
        .scrollContentBackground(.hidden)
        .background {
            Color.white.ignoresSafeArea()
        }
        .navigationTitle(Strings.WorkoutCreation.previewTitle)
    }
}
