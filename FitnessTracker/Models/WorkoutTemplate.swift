import Foundation
import SwiftData

@Model
final class WorkoutTemplate: Identifiable {
    @Attribute(.unique) var id: UUID
    var workoutType: String
    @Relationship(deleteRule: .cascade, inverse: \TemplateExerciseEntry.template) var exercises: [TemplateExerciseEntry]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        workoutType: String,
        exercises: [TemplateExerciseEntry] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.workoutType = workoutType
        self.exercises = exercises
        self.createdAt = createdAt
        self.updatedAt = updatedAt

        for exercise in exercises {
            exercise.template = self
        }
    }
}

extension WorkoutTemplate {
    var type: WorkoutType? { WorkoutType(rawValue: workoutType) }

    var orderedExercises: [TemplateExerciseEntry] {
        exercises.sorted { $0.order < $1.order }
    }
}
