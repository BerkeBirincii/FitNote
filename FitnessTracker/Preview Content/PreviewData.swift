import SwiftData
import SwiftUI

@MainActor
enum PreviewData {
    static let previewContainer: ModelContainer = {
        let configuration = ModelConfiguration(
            schema: AppContainer.schema,
            isStoredInMemoryOnly: true
        )
        let container = try! ModelContainer(for: AppContainer.schema, configurations: [configuration])
        let context = container.mainContext
        let templateService = TemplatePersistenceService(modelContext: context)
        try? templateService.seedTemplatesIfNeeded()
        sampleWorkouts().forEach { context.insert($0) }
        try? context.save()
        return container
    }()

    static func sampleWorkout(type: WorkoutType = .push, date: Date = Date()) -> Workout {
        let names = DefaultExerciseProvider.exercises(for: type)
        let entries = names.prefix(4).enumerated().map { index, name in
            ExerciseEntry(
                exerciseName: name,
                weightKg: Double(20 + (index * 5)),
                sets: 3,
                reps: 8 + index,
                order: index
            )
        }
        return Workout(date: DateHelpers.startOfDay(date), workoutType: type.rawValue, exercises: entries)
    }

    static func sampleWorkouts() -> [Workout] {
        let baseDate = DateHelpers.startOfDay(Date())
        let types: [WorkoutType] = [.push, .pull, .legs, .chest, .back, .shoulders, .arms, .abs]
        return (0..<10).map { index in
            let date = DateHelpers.calendar.date(byAdding: .day, value: -(index * 2), to: baseDate) ?? baseDate
            return sampleWorkout(type: types[index % types.count], date: date)
        }
    }
}
