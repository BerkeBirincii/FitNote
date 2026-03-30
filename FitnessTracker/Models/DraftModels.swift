import Foundation

enum WorkoutMode: String, CaseIterable, Identifiable {
    case quickAdd
    case manualAdd

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quickAdd: Strings.WorkoutCreation.quickAdd
        case .manualAdd: Strings.WorkoutCreation.manualAdd
        }
    }

    var subtitle: String {
        switch self {
        case .quickAdd: Strings.WorkoutCreation.quickAddSubtitle
        case .manualAdd: Strings.WorkoutCreation.manualAddSubtitle
        }
    }

    var automationID: String {
        switch self {
        case .quickAdd:
            "quickAdd"
        case .manualAdd:
            "manualAdd"
        }
    }
}

struct ExerciseDraft: Identifiable, Hashable {
    let id: UUID
    var exerciseName: String
    var weightText: String
    var setsText: String
    var repsText: String
    var order: Int

    init(
        id: UUID = UUID(),
        exerciseName: String = "",
        weightText: String = "",
        setsText: String = "3",
        repsText: String = "8",
        order: Int
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.weightText = weightText
        self.setsText = setsText
        self.repsText = repsText
        self.order = order
    }
}

struct TemplateExerciseDraft: Identifiable, Hashable {
    let id: UUID
    var exerciseName: String
    var weightText: String
    var setsText: String
    var repsText: String
    var order: Int

    init(
        id: UUID = UUID(),
        exerciseName: String = "",
        weightText: String = "",
        setsText: String = "3",
        repsText: String = "8",
        order: Int
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.weightText = weightText
        self.setsText = setsText
        self.repsText = repsText
        self.order = order
    }
}

struct WorkoutDraft: Equatable {
    var date: Date
    var workoutType: WorkoutType
    var exercises: [ExerciseDraft]
}

struct WorkoutCreationRecoverySnapshot: Equatable {
    let initialDate: Date
    let selectedMode: WorkoutMode
    let selectedType: WorkoutType?
    let draft: WorkoutDraft?

    func matches(initialDate: Date) -> Bool {
        DateHelpers.startOfDay(self.initialDate) == DateHelpers.startOfDay(initialDate)
    }
}

enum ExerciseNumericField: Hashable {
    case weight
    case sets
    case reps
}

struct ExerciseFieldValidation {
    var exerciseName: String?
    var weight: String?
    var sets: String?
    var reps: String?
}

struct TemplateFieldValidation {
    var exerciseName: String?
    var weight: String?
    var sets: String?
    var reps: String?
}

enum ExerciseInputValidation {
    static func weightError(for input: String) -> String? {
        if isZeroWeight(input) {
            return Strings.Validation.weightZeroNotAllowed
        }

        guard let weight = FormatHelpers.parseWeight(input) else {
            return Strings.Validation.weightNonNegative
        }

        return weight < 0 ? Strings.Validation.weightNonNegative : nil
    }

    static func setsError(for input: String) -> String? {
        if isZeroCount(input) {
            return Strings.Validation.setOrRepZeroNotAllowed
        }

        guard let sets = FormatHelpers.parsePositiveInt(input), sets >= 1 else {
            return Strings.Validation.setsMinimum
        }

        return nil
    }

    static func repsError(for input: String) -> String? {
        if isZeroCount(input) {
            return Strings.Validation.setOrRepZeroNotAllowed
        }

        guard let reps = FormatHelpers.parsePositiveInt(input), reps >= 1 else {
            return Strings.Validation.repsMinimum
        }

        return nil
    }

    private static func isZeroWeight(_ input: String) -> Bool {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        if trimmed == "0" {
            return true
        }
        return FormatHelpers.parseWeight(trimmed) == 0
    }

    private static func isZeroCount(_ input: String) -> Bool {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        if trimmed == "0" {
            return true
        }
        return FormatHelpers.parsePositiveInt(trimmed) == 0
    }
}

struct CalendarDayState: Identifiable, Hashable {
    let id: String
    let date: Date?
    let dayNumber: String
    let isToday: Bool
    let isFuture: Bool
    let hasWorkout: Bool
}
