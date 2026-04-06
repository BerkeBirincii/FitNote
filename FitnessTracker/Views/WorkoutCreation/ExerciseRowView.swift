import SwiftUI

struct ExerciseRowView: View {
    let exerciseID: UUID
    let index: Int
    let exerciseName: String
    let setsText: String
    let repsText: String
    let validation: ExerciseFieldValidation
    let suggestions: [String]
    let weight: Binding<Double>
    let showWeightError: Bool
    let showSetsError: Bool
    let showRepsError: Bool
    let weightShakeTrigger: Int
    let setsShakeTrigger: Int
    let repsShakeTrigger: Int
    let onExerciseNameChanged: (String) -> Void
    let onExerciseNameCommitted: () -> Void
    let onSuggestionSelected: (String) -> Void
    let onSetsChanged: (String) -> Void
    let onRepsChanged: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(index + 1). \(Strings.WorkoutCreation.exerciseName)")
                .font(.headline)

            ExerciseNameTextField(
                title: Strings.WorkoutCreation.exerciseName,
                text: Binding(get: { exerciseName }, set: onExerciseNameChanged),
                suggestions: suggestions,
                onSuggestionSelected: onSuggestionSelected,
                onCommit: onExerciseNameCommitted,
                accessibilityIdentifier: "exercise.name.\(index)"
            )

            if let error = validation.exerciseName {
                validationText(error)
            }

            ExerciseWeightField(
                weight: weight,
                showError: showWeightError,
                shakeTrigger: weightShakeTrigger,
                accessibilityIdentifier: "exercise.weight.\(index)"
            )

            HStack(alignment: .top, spacing: 12) {
                ExerciseCountField(
                    text: Binding(get: { setsText }, set: onSetsChanged),
                    placeholder: Strings.WorkoutCreation.setsPlaceholder,
                    showError: showSetsError,
                    errorText: Strings.Validation.setsZeroInline,
                    shakeTrigger: setsShakeTrigger,
                    accessibilityIdentifier: "exercise.sets.\(index)"
                )

                ExerciseCountField(
                    text: Binding(get: { repsText }, set: onRepsChanged),
                    placeholder: Strings.WorkoutCreation.repsPlaceholder,
                    showError: showRepsError,
                    errorText: Strings.Validation.repsZeroInline,
                    shakeTrigger: repsShakeTrigger,
                    accessibilityIdentifier: "exercise.reps.\(index)"
                )
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(uiColor: .systemBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .id(exerciseID)
    }

    private func validationText(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.red)
    }
}
