import Foundation

enum ComparisonEngine {
    static func compare(savedExercises: [ExerciseSnapshot], allHistoricalExercises: [ExerciseSnapshot]) -> [ExerciseComparison] {
        savedExercises.map { saved in
            let previous = allHistoricalExercises
                .filter { $0.normalizedName == saved.normalizedName && $0.workoutDate < saved.workoutDate }
                .sorted { $0.workoutDate > $1.workoutDate }
                .first

            guard let previous else {
                return ExerciseComparison(
                    exerciseName: ExerciseNormalizer.displayName(for: saved.exerciseName),
                    weightDelta: nil,
                    repsDelta: nil,
                    isNew: true,
                    previousWeightKg: nil
                )
            }

            let weightDelta = saved.weightKg - previous.weightKg
            let repsDelta = saved.reps - previous.reps

            return ExerciseComparison(
                exerciseName: ExerciseNormalizer.displayName(for: saved.exerciseName),
                weightDelta: weightDelta,
                repsDelta: repsDelta,
                isNew: false,
                previousWeightKg: previous.weightKg
            )
        }
    }
}
