import Foundation

enum DefaultExerciseProvider {
    private static let defaults: [WorkoutType: [String]] = [
        .push: ["Bench Press", "Incline Dumbbell Press", "Shoulder Press", "Lateral Raise", "Tricep Pushdown"],
        .pull: ["Lat Pulldown", "Barbell Row", "Seated Cable Row", "Face Pull", "Dumbbell Curl"],
        .legs: ["Squat", "Leg Press", "Leg Extension", "Leg Curl", "Calf Raise"],
        .chest: ["Bench Press", "Incline Bench Press", "Chest Fly", "Cable Crossover"],
        .back: ["Lat Pulldown", "Barbell Row", "Seated Cable Row", "Deadlift"],
        .shoulders: ["Shoulder Press", "Lateral Raise", "Rear Delt Fly", "Upright Row"],
        .arms: ["Barbell Curl", "Hammer Curl", "Tricep Pushdown", "Overhead Tricep Extension"],
        .abs: ["Crunch", "Leg Raise", "Cable Crunch", "Plank"]
    ]

    static var allExercises: [String] {
        Array(Set(defaults.values.flatMap { $0 })).sorted()
    }

    static func exercises(for type: WorkoutType) -> [String] {
        defaults[type] ?? []
    }

    static func templateDrafts(for type: WorkoutType) -> [TemplateExerciseDraft] {
        exercises(for: type).enumerated().map { index, name in
            TemplateExerciseDraft(
                exerciseName: name,
                weightText: "0",
                setsText: "3",
                repsText: "8",
                order: index
            )
        }
    }
}
