import Foundation
import SwiftData

@Model
final class WorkoutTemplate: Identifiable {
    @Attribute(.unique) var id: UUID
    var workoutType: String {
        didSet {
            let validatedType = Self.validatedWorkoutType(rawValue: workoutType, fallback: oldValue)
            if workoutType != validatedType {
                workoutType = validatedType
                return
            }
            touchUpdatedAt()
        }
    }
    @Relationship(deleteRule: .cascade, inverse: \TemplateExerciseEntry.template) var exercises: [TemplateExerciseEntry] {
        didSet {
            touchUpdatedAt()
        }
    }
    var createdAt: Date {
        didSet {
            touchUpdatedAt()
        }
    }
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        workoutType: String,
        exercises: [TemplateExerciseEntry] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.workoutType = Self.validatedWorkoutType(rawValue: workoutType, fallback: workoutType)
        self.exercises = exercises
        self.createdAt = createdAt
        self.updatedAt = updatedAt

        for exercise in exercises {
            exercise.template = self
        }
    }
}

extension WorkoutTemplate {
    var type: WorkoutType? {
        get { WorkoutType(rawValue: workoutType) }
        set {
            guard let newValue else { return }
            workoutType = newValue.rawValue
        }
    }

    var orderedExercises: [TemplateExerciseEntry] {
        exercises.sorted { $0.order < $1.order }
    }

    private static func validatedWorkoutType(rawValue: String, fallback: String) -> String {
        let normalizedRawValue = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let workoutType = WorkoutType(rawValue: normalizedRawValue) else {
            return fallback
        }
        return workoutType.rawValue
    }

    private func touchUpdatedAt() {
        updatedAt = .now
    }
}
