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

struct WorkoutDraft {
    var date: Date
    var workoutType: WorkoutType
    var exercises: [ExerciseDraft]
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

struct CalendarDayState: Identifiable, Hashable {
    let id: String
    let date: Date?
    let dayNumber: String
    let isToday: Bool
    let isFuture: Bool
    let hasWorkout: Bool
}
