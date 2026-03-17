import Foundation

enum ExerciseNormalizer {
    private static let aliasMap: [String: String] = [
        "lat pull down": "Lat Pulldown",
        "lat pulldown": "Lat Pulldown",
        "latpulldown": "Lat Pulldown",
        "barbell row": "Barbell Row",
        "bb row": "Barbell Row",
        "bench": "Bench Press",
        "bench press": "Bench Press",
        "incline db press": "Incline Dumbbell Press",
        "incline dumbbell press": "Incline Dumbbell Press",
        "shoulder press": "Shoulder Press",
        "ohp": "Shoulder Press",
        "overhead press": "Shoulder Press",
        "lateral raise": "Lateral Raise",
        "lat raise": "Lateral Raise",
        "tricep pushdown": "Tricep Pushdown",
        "triceps pushdown": "Tricep Pushdown",
        "tricep push down": "Tricep Pushdown",
        "cable row": "Seated Cable Row",
        "seated cable row": "Seated Cable Row",
        "face pull": "Face Pull",
        "dumbbell curl": "Dumbbell Curl",
        "db curl": "Dumbbell Curl",
        "squat": "Squat",
        "back squat": "Squat",
        "leg press": "Leg Press",
        "leg extension": "Leg Extension",
        "leg curl": "Leg Curl",
        "calf raise": "Calf Raise",
        "deadlift": "Deadlift",
        "rdl": "Romanian Deadlift",
        "romanian deadlift": "Romanian Deadlift",
        "rear delt fly": "Rear Delt Fly",
        "rear delt raise": "Rear Delt Fly",
        "upright row": "Upright Row",
        "barbell curl": "Barbell Curl",
        "bb curl": "Barbell Curl",
        "hammer curl": "Hammer Curl",
        "overhead tricep extension": "Overhead Tricep Extension",
        "skull crusher": "Skull Crusher",
        "crunch": "Crunch",
        "leg raise": "Leg Raise",
        "cable crunch": "Cable Crunch",
        "plank": "Plank",
        "chest fly": "Chest Fly",
        "cable crossover": "Cable Crossover",
        "incline bench press": "Incline Bench Press",
        "incline bench": "Incline Bench Press"
    ]

    static func normalize(_ input: String) -> String {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let collapsed = trimmed.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        let lowercased = collapsed.lowercased()

        if let alias = aliasMap[lowercased] {
            return alias
        }

        let canonical = lowercased
            .split(separator: " ")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
        return canonical
    }

    static var canonicalExercises: [String] {
        Array(Set(aliasMap.values).union(DefaultExerciseProvider.allExercises)).sorted()
    }
}
