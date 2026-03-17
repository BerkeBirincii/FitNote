import Foundation
import SwiftData

@Model
final class TemplateExerciseEntry: Identifiable {
    @Attribute(.unique) var id: UUID
    var exerciseName: String
    var defaultWeightKg: Double
    var defaultSets: Int
    var defaultReps: Int
    var order: Int
    var template: WorkoutTemplate?

    init(
        id: UUID = UUID(),
        exerciseName: String,
        defaultWeightKg: Double,
        defaultSets: Int,
        defaultReps: Int,
        order: Int,
        template: WorkoutTemplate? = nil
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.defaultWeightKg = defaultWeightKg
        self.defaultSets = defaultSets
        self.defaultReps = defaultReps
        self.order = order
        self.template = template
    }
}
