import Foundation

enum AnalyticsPeriod: String, CaseIterable, Identifiable {
    case allTime
    case weekly
    case monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .allTime: Strings.Analytics.allTime
        case .weekly: Strings.Analytics.weekly
        case .monthly: Strings.Analytics.monthly
        }
    }

    var showsPeriodNavigation: Bool {
        self != .allTime
    }
}

struct DateRange: Hashable {
    let start: Date
    let end: Date
}

struct ExerciseAnalyticsStat: Identifiable, Hashable {
    let id = UUID()
    let exerciseName: String
    let averageWeight: Double
    let averageSets: Int
    let averageReps: Int
    let maxWeight: Double
    let sessionCount: Int
    let weightDelta: Double?
    let repsDelta: Int?

    var changeChipText: String {
        guard sessionCount > 1 else {
            return Strings.Analytics.singleSessionOnly
        }

        let weightText = weightDelta.flatMap(FormatHelpers.signedKilogramText)
        let repsText = repsDelta.flatMap(FormatHelpers.signedRepsText)
        let parts = [weightText, repsText].compactMap { $0 }
        guard !parts.isEmpty else {
            return Strings.Analytics.steadyWithinPeriod
        }

        return "\(Strings.Analytics.firstEntryReference): \(parts.joined(separator: " · "))"
    }
}

struct WorkoutTypeAnalyticsCard: Identifiable, Hashable {
    let id = UUID()
    let workoutType: WorkoutType
    let sessionCount: Int
    let exercises: [ExerciseAnalyticsStat]
}

struct AllTimeExerciseAnalyticsStat: Identifiable, Hashable {
    let id: String
    let exerciseName: String
    let firstWeightKg: Double
    let lastWeightKg: Double
    let firstSets: Int
    let lastSets: Int
    let firstReps: Int
    let lastReps: Int
    let sessionCount: Int
    let weightDelta: Double?
    let setsDelta: Int?
    let repsDelta: Int?

    var firstRecordSummary: String {
        recordSummary(weightKg: firstWeightKg, sets: firstSets, reps: firstReps)
    }

    var lastRecordSummary: String {
        recordSummary(weightKg: lastWeightKg, sets: lastSets, reps: lastReps)
    }

    var changeSummaryText: String {
        guard sessionCount > 1 else {
            return Strings.Analytics.singleSessionOnly
        }

        let weightText = weightDelta.flatMap(FormatHelpers.signedKilogramText)
        let setText = setsDelta.flatMap(FormatHelpers.signedSetsText)
        let repsText = repsDelta.flatMap(FormatHelpers.signedRepsText)
        let parts = [weightText, setText, repsText].compactMap { $0 }

        guard !parts.isEmpty else {
            return Strings.Analytics.allTimeSteady
        }

        return parts.joined(separator: " · ")
    }

    private func recordSummary(weightKg: Double, sets: Int, reps: Int) -> String {
        "\(FormatHelpers.kilogramText(weightKg)) · \(sets) set · \(reps) tekrar"
    }
}

struct AllTimeWorkoutAnalyticsCard: Identifiable, Hashable {
    var id: String { workoutType.id }
    let workoutType: WorkoutType
    let sessionCount: Int
    let exercises: [AllTimeExerciseAnalyticsStat]
}
