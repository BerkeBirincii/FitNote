import Foundation

enum DefaultExerciseProvider {
    private static let defaults: [WorkoutType: [String]] = [
        .push: [
            "Bench Press",
            "Incline Dumbbell Press",
            "Incline Bench Press",
            "Chest Press",
            "Chest Dip",
            "Shoulder Press",
            "Arnold Press",
            "Lateral Raise",
            "Front Raise",
            "Close Grip Bench Press",
            "Tricep Pushdown",
            "Overhead Tricep Extension",
            "Triceps Dip"
        ],
        .pull: [
            "Lat Pulldown",
            "Close Grip Pulldown",
            "Pull-up",
            "Chin-up",
            "Barbell Row",
            "Seated Cable Row",
            "T-Bar Row",
            "Inverted Row",
            "Face Pull",
            "Pullover",
            "Dumbbell Curl",
            "Hammer Curl",
            "Preacher Curl"
        ],
        .legs: [
            "Squat",
            "Front Squat",
            "Leg Press",
            "Leg Extension",
            "Leg Curl",
            "Walking Lunge",
            "Split Squat",
            "Step-up",
            "Hack Squat",
            "Glute-Ham Raise",
            "Romanian Deadlift",
            "Calf Raise"
        ],
        .chest: [
            "Bench Press",
            "Incline Bench Press",
            "Decline Bench Press",
            "Chest Press",
            "Chest Dip",
            "Chest Fly",
            "Incline Fly",
            "Cable Crossover"
        ],
        .back: [
            "Lat Pulldown",
            "Close Grip Pulldown",
            "Pull-up",
            "Chin-up",
            "Barbell Row",
            "Seated Cable Row",
            "T-Bar Row",
            "Inverted Row",
            "Pullover",
            "Deadlift",
            "Shrug"
        ],
        .shoulders: [
            "Shoulder Press",
            "Arnold Press",
            "Lateral Raise",
            "Front Raise",
            "Rear Delt Fly",
            "Rear Delt Row",
            "Upright Row",
            "Y Raise"
        ],
        .arms: [
            "Barbell Curl",
            "Hammer Curl",
            "Preacher Curl",
            "Concentration Curl",
            "Incline Curl",
            "Tricep Pushdown",
            "Overhead Tricep Extension",
            "Close Grip Bench Press",
            "Skull Crusher",
            "Triceps Dip"
        ],
        .abs: [
            "Crunch",
            "Kneeling Crunch",
            "Cable Crunch",
            "Hanging Leg Raise",
            "Sit-up",
            "Twisting Crunch",
            "Side Crunch",
            "Plank",
            "Side Plank"
        ]
    ]

    static var allExercises: [String] {
        ExerciseNormalizer.canonicalExerciseNames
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
