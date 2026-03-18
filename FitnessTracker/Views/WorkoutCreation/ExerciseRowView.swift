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
                onCommit: onExerciseNameCommitted
            )

            if let error = validation.exerciseName {
                validationText(error)
            }

            VStack(alignment: .leading, spacing: 8) {
                ExerciseWeightField(weight: weight, showError: showWeightError, shakeTrigger: weightShakeTrigger)
            }

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    ExerciseCountField(
                        text: Binding(get: { setsText }, set: onSetsChanged),
                        placeholder: "3",
                        showError: showSetsError,
                        errorText: Strings.Validation.setsZeroInline,
                        shakeTrigger: setsShakeTrigger
                    )
                }

                VStack(alignment: .leading, spacing: 8) {
                    ExerciseCountField(
                        text: Binding(get: { repsText }, set: onRepsChanged),
                        placeholder: "8",
                        showError: showRepsError,
                        errorText: Strings.Validation.repsZeroInline,
                        shakeTrigger: repsShakeTrigger
                    )
                }
            }
        }
        .padding(16)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .id(exerciseID)
    }

    private func validationText(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.red)
    }
}
