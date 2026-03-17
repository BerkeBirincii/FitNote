import Foundation
import SwiftData

@Model
final class Workout: Identifiable {
    @Attribute(.unique) var id: UUID
    var date: Date
    var workoutType: String
    @Relationship(deleteRule: .cascade, inverse: \ExerciseEntry.workout) var exercises: [ExerciseEntry]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        workoutType: String,
        exercises: [ExerciseEntry] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.date = DateHelpers.startOfDay(date)
        self.workoutType = workoutType
        self.exercises = exercises
        self.createdAt = createdAt
        self.updatedAt = updatedAt

        for exercise in exercises {
            exercise.workout = self
        }
    }
}

extension Workout {
    var type: WorkoutType? { WorkoutType(rawValue: workoutType) }

    var orderedExercises: [ExerciseEntry] {
        exercises.sorted { $0.order < $1.order }
    }
}
