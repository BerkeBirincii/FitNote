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
    var id: String {
        let weightComponent = weightDelta.map { String($0.bitPattern) } ?? "nil"
        let repsComponent = repsDelta.map(String.init) ?? "nil"
        let previousWeightComponent = previousWeightKg.map { String($0.bitPattern) } ?? "nil"
        return "\(exerciseName)|\(weightComponent)|\(repsComponent)|\(previousWeightComponent)|\(isNew)"
    }
    let exerciseName: String
    let weightDelta: Double?
    let repsDelta: Int?
    let isNew: Bool
    let previousWeightKg: Double?

    init(
        exerciseName: String,
        weightDelta: Double?,
        repsDelta: Int?,
        isNew: Bool,
        previousWeightKg: Double? = nil
    ) {
        self.exerciseName = exerciseName
        self.weightDelta = weightDelta
        self.repsDelta = repsDelta
        self.isNew = isNew
        self.previousWeightKg = previousWeightKg
    }

    init(
        exerciseName: String,
        weightDelta: Double?,
        repsDelta: Int?,
        isNew: Bool
    ) {
        self.init(
            exerciseName: exerciseName,
            weightDelta: weightDelta,
            repsDelta: repsDelta,
            isNew: isNew,
            previousWeightKg: nil
        )
    }

    var displayWeightDelta: Double? {
        weightDelta.flatMap { abs($0) > 0.0001 ? $0 : nil }
    }

    var displayRepsDelta: Int? {
        repsDelta.flatMap { $0 != 0 ? $0 : nil }
    }

    var compactChangeText: String {
        changeText(separator: " · ")
    }

    static func == (lhs: ExerciseComparison, rhs: ExerciseComparison) -> Bool {
        lhs.exerciseName == rhs.exerciseName &&
        lhs.weightDelta?.bitPattern == rhs.weightDelta?.bitPattern &&
        lhs.repsDelta == rhs.repsDelta &&
        lhs.previousWeightKg?.bitPattern == rhs.previousWeightKg?.bitPattern &&
        lhs.isNew == rhs.isNew
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(exerciseName)
        hasher.combine(weightDelta?.bitPattern)
        hasher.combine(repsDelta)
        hasher.combine(previousWeightKg?.bitPattern)
        hasher.combine(isNew)
    }

    var summaryText: String {
        if isNew {
            return "\(exerciseName) — \(Strings.Comparison.firstEntry)"
        }

        return "\(exerciseName) — \(changeText(separator: ", "))"
    }

    private func changeText(separator: String) -> String {
        let weightText = displayWeightDelta.map(FormatHelpers.signedKilogramText)
        let repsText = displayRepsDelta.map(FormatHelpers.signedRepsText)
        let segments = [weightText, repsText].compactMap { $0 }

        guard !segments.isEmpty else {
            return Strings.Comparison.samePerformance
        }

        return segments.joined(separator: separator)
    }
}
