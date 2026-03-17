import Foundation
import SwiftData

@Model
final class ExerciseEntry: Identifiable {
    @Attribute(.unique) var id: UUID
    var exerciseName: String
    var weightKg: Double
    var sets: Int
    var reps: Int
    var order: Int
    var workout: Workout?

    init(
        id: UUID = UUID(),
        exerciseName: String,
        weightKg: Double,
        sets: Int,
        reps: Int,
        order: Int,
        workout: Workout? = nil
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.weightKg = weightKg
        self.sets = sets
        self.reps = reps
        self.order = order
        self.workout = workout
    }
}
