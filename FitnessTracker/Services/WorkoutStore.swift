import Foundation
import SwiftData

@MainActor
struct WorkoutStore {
    enum ValidationError: LocalizedError {
        case malformedNumericInput(field: String, exerciseName: String, value: String)

        var errorDescription: String? {
            switch self {
            case let .malformedNumericInput(field, exerciseName, value):
                return "Invalid \(field) value '\(value)' for \(exerciseName)."
            }
        }
    }

    private struct ValidatedExerciseInput {
        let exerciseName: String
        let weightKg: Double
        let sets: Int
        let reps: Int
    }

    let modelContext: ModelContext

    func fetchAllWorkouts() throws -> [Workout] {
        let descriptor = FetchDescriptor<Workout>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return try modelContext.fetch(descriptor)
    }

    func fetchRecentWorkouts(limit: Int) throws -> [Workout] {
        var descriptor = FetchDescriptor<Workout>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }

    func fetchWorkout(on date: Date) throws -> Workout? {
        let normalized = DateHelpers.startOfDay(date)
        var descriptor = FetchDescriptor<Workout>(predicate: #Predicate { $0.date == normalized })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    func workoutExists(on date: Date, excluding workoutID: UUID? = nil) throws -> Bool {
        let normalized = DateHelpers.startOfDay(date)
        let workouts = try modelContext.fetch(FetchDescriptor<Workout>())
        return workouts.contains { workout in
            workout.date == normalized && workout.id != workoutID
        }
    }

    func fetchWorkouts(in range: DateRange) throws -> [Workout] {
        let workouts = try modelContext.fetch(FetchDescriptor<Workout>())
        return workouts
            .filter { DateHelpers.contains($0.date, in: range) }
            .sorted { $0.date > $1.date }
    }

    func allStoredExerciseNames() throws -> [String] {
        let workouts = try fetchAllWorkouts()
        let names = workouts.flatMap { $0.orderedExercises.map(\.exerciseName) }
        return Array(Set(names)).sorted()
    }

    func historicalSnapshots(excluding workoutID: UUID? = nil) throws -> [ExerciseSnapshot] {
        let workouts = try fetchAllWorkouts()
        return workouts.flatMap { workout in
            workout.orderedExercises.compactMap { exercise in
                guard workout.id != workoutID else { return nil }
                return ExerciseSnapshot(
                    exerciseName: exercise.exerciseName,
                    normalizedName: ExerciseNormalizer.normalize(exercise.exerciseName),
                    weightKg: exercise.weightKg,
                    reps: exercise.reps,
                    sets: exercise.sets,
                    workoutDate: workout.date,
                    workoutID: workout.id
                )
            }
        }
    }

    func insertWorkout(from draft: WorkoutDraft) throws -> Workout {
        let normalizedDate = DateHelpers.startOfDay(draft.date)
        let validatedExercises = try validatedExerciseInputs(from: draft.exercises)
        let entries = validatedExercises.enumerated().map { index, exercise in
            ExerciseEntry(
                exerciseName: exercise.exerciseName,
                weightKg: exercise.weightKg,
                sets: exercise.sets,
                reps: exercise.reps,
                order: index
            )
        }

        let workout = Workout(
            date: normalizedDate,
            workoutType: draft.workoutType.rawValue,
            exercises: entries,
            createdAt: .now,
            updatedAt: .now
        )
        modelContext.insert(workout)
        try modelContext.save()
        return workout
    }

    func updateWorkout(_ workout: Workout, with draft: WorkoutDraft) throws {
        let normalizedDate = DateHelpers.startOfDay(draft.date)
        let validatedExercises = try validatedExerciseInputs(from: draft.exercises)

        workout.date = normalizedDate
        workout.workoutType = draft.workoutType.rawValue
        workout.updatedAt = .now
        let oldExercises = workout.exercises
        workout.exercises.removeAll()
        for entry in oldExercises {
            modelContext.delete(entry)
        }
        workout.exercises = validatedExercises.enumerated().map { index, exercise in
            ExerciseEntry(
                exerciseName: exercise.exerciseName,
                weightKg: exercise.weightKg,
                sets: exercise.sets,
                reps: exercise.reps,
                order: index,
                workout: workout
            )
        }

        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    func deleteWorkout(_ workout: Workout) throws {
        modelContext.delete(workout)
        try modelContext.save()
    }

    private func validatedExerciseInputs(from exercises: [ExerciseDraft]) throws -> [ValidatedExerciseInput] {
        try exercises.map { exercise in
            let normalizedName = ExerciseNormalizer.normalize(exercise.exerciseName)
            let displayName = normalizedName.isEmpty ? "exercise" : normalizedName
            let weightText = exercise.weightText.trimmingCharacters(in: .whitespacesAndNewlines)
            let setsText = exercise.setsText.trimmingCharacters(in: .whitespacesAndNewlines)
            let repsText = exercise.repsText.trimmingCharacters(in: .whitespacesAndNewlines)

            guard !weightText.isEmpty, let weightKg = FormatHelpers.parseWeight(weightText) else {
                throw ValidationError.malformedNumericInput(
                    field: "weight",
                    exerciseName: displayName,
                    value: exercise.weightText
                )
            }

            guard !setsText.isEmpty, let sets = FormatHelpers.parsePositiveInt(setsText) else {
                throw ValidationError.malformedNumericInput(
                    field: "sets",
                    exerciseName: displayName,
                    value: exercise.setsText
                )
            }

            guard !repsText.isEmpty, let reps = FormatHelpers.parsePositiveInt(repsText) else {
                throw ValidationError.malformedNumericInput(
                    field: "reps",
                    exerciseName: displayName,
                    value: exercise.repsText
                )
            }

            return ValidatedExerciseInput(
                exerciseName: normalizedName,
                weightKg: weightKg,
                sets: sets,
                reps: reps
            )
        }
    }
}
