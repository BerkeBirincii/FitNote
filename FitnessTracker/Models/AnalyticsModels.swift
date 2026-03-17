import Foundation

enum AnalyticsPeriod: String, CaseIterable, Identifiable {
    case weekly
    case monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weekly: Strings.Analytics.weekly
        case .monthly: Strings.Analytics.monthly
        }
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

    var previousPeriodText: String {
        let weightText = weightDelta.flatMap(FormatHelpers.signedKilogramText)
        let repsText = repsDelta.flatMap(FormatHelpers.signedRepsText)
        let parts = [weightText, repsText].compactMap { $0 }
        return parts.isEmpty ? "—" : parts.joined(separator: " · ")
    }
}

struct WorkoutTypeAnalyticsCard: Identifiable, Hashable {
    let id = UUID()
    let workoutType: WorkoutType
    let sessionCount: Int
    let exercises: [ExerciseAnalyticsStat]
}
