import SwiftData
import Foundation

enum AppContainer {
    static let schema = Schema([
        Workout.self,
        ExerciseEntry.self,
        WorkoutTemplate.self,
        TemplateExerciseEntry.self
    ])

    static let sharedContainer: ModelContainer = {
        do {
            let applicationSupport = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appending(path: "FitnessTracker.store")
            let configuration = ModelConfiguration(schema: schema, url: applicationSupport)
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("ModelContainer oluşturulamadı: \(error.localizedDescription)")
        }
    }()
}
