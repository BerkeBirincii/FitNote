import Foundation

struct ExerciseSnapshot: Hashable {
    let exerciseName: String
    let normalizedName: String
    let weightKg: Double
    let reps: Int
    let sets: Int
    let workoutDate: Date
    let workoutID: UUID?
}

struct ExerciseComparison: Identifiable, Hashable {
    let id = UUID()
    let exerciseName: String
    let weightDelta: Double?
    let repsDelta: Int?
    let isNew: Bool

    var summaryText: String {
        if isNew {
            return "\(exerciseName) — \(Strings.Comparison.firstEntry)"
        }

        let weightText = weightDelta.flatMap { abs($0) > 0.0001 ? FormatHelpers.signedKilogramText($0) : nil }
        let repsText = repsDelta.flatMap { $0 != 0 ? FormatHelpers.signedRepsText($0) : nil }

        let segments = [weightText, repsText].compactMap { $0 }
        if segments.isEmpty {
            return "\(exerciseName) — \(Strings.Comparison.samePerformance)"
        }

        return "\(exerciseName) — \(segments.joined(separator: ", "))"
    }
}
