import SwiftUI

struct ExerciseRowView: View {
    let index: Int
    let exerciseName: String
    let weightText: String
    let setsText: String
    let repsText: String
    let validation: ExerciseFieldValidation
    let suggestions: [String]
    let onExerciseNameChanged: (String) -> Void
    let onExerciseNameCommitted: () -> Void
    let onSuggestionSelected: (String) -> Void
    let onWeightChanged: (String) -> Void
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
                TextField("0,0 kg", text: Binding(get: { weightText }, set: onWeightChanged))
                    .keyboardType(.decimalPad)
                    .padding(12)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if let error = validation.weight {
                    validationText(error)
                }
            }

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("3", text: Binding(get: { setsText }, set: onSetsChanged))
                        .keyboardType(.numberPad)
                        .padding(12)
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    if let error = validation.sets {
                        validationText(error)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    TextField("8", text: Binding(get: { repsText }, set: onRepsChanged))
                        .keyboardType(.numberPad)
                        .padding(12)
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    if let error = validation.reps {
                        validationText(error)
                    }
                }
            }
        }
        .padding(16)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func validationText(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.red)
    }
}
