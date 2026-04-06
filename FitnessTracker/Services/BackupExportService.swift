import Foundation
import SwiftData

struct BackupExportResult {
    let fileURL: URL
    let generatedAt: Date
    let workoutCount: Int
    let templateCount: Int
    let workoutExerciseCount: Int
    let templateExerciseCount: Int
    let fileSizeBytes: Int
}

@MainActor
struct BackupExportService {
    let modelContext: ModelContext

    func prepareBackup() throws -> BackupExportResult {
        let workouts = try modelContext.fetch(FetchDescriptor<Workout>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
        let templates = try modelContext.fetch(FetchDescriptor<WorkoutTemplate>(sortBy: [SortDescriptor(\.workoutType)]))
        let generatedAt = Date()

        let payload = BackupExportPayload(
            metadata: .init(
                schemaVersion: 1,
                exportedAt: generatedAt,
                appVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown",
                buildNumber: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "unknown"
            ),
            workouts: workouts.map { workout in
                BackupWorkout(
                    id: workout.id,
                    date: workout.date,
                    workoutType: workout.workoutType,
                    createdAt: workout.createdAt,
                    updatedAt: workout.updatedAt,
                    exercises: workout.orderedExercises.map {
                        BackupWorkoutExercise(
                            id: $0.id,
                            exerciseName: $0.exerciseName,
                            weightKg: $0.weightKg,
                            sets: $0.sets,
                            reps: $0.reps,
                            order: $0.order
                        )
                    }
                )
            },
            templates: templates.map { template in
                BackupTemplate(
                    id: template.id,
                    workoutType: template.workoutType,
                    createdAt: template.createdAt,
                    updatedAt: template.updatedAt,
                    exercises: template.orderedExercises.map {
                        BackupTemplateExercise(
                            id: $0.id,
                            exerciseName: $0.exerciseName,
                            defaultWeightKg: $0.defaultWeightKg,
                            defaultSets: $0.defaultSets,
                            defaultReps: $0.defaultReps,
                            order: $0.order
                        )
                    }
                )
            }
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(payload)
        let fileURL = try writeBackupFile(data: data, generatedAt: generatedAt)

        return BackupExportResult(
            fileURL: fileURL,
            generatedAt: generatedAt,
            workoutCount: workouts.count,
            templateCount: templates.count,
            workoutExerciseCount: workouts.reduce(0) { $0 + $1.orderedExercises.count },
            templateExerciseCount: templates.reduce(0) { $0 + $1.orderedExercises.count },
            fileSizeBytes: data.count
        )
    }

    private func writeBackupFile(data: Data, generatedAt: Date) throws -> URL {
        let fileManager = FileManager.default
        let fileURL = fileManager.temporaryDirectory.appending(path: backupFileName(for: generatedAt))

        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }

        try data.write(to: fileURL, options: .atomic)
        return fileURL
    }

    private func backupFileName(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        return "FitnessTrackerBackup_\(formatter.string(from: date)).json"
    }
}

private struct BackupExportPayload: Codable {
    let metadata: BackupMetadata
    let workouts: [BackupWorkout]
    let templates: [BackupTemplate]
}

private struct BackupMetadata: Codable {
    let schemaVersion: Int
    let exportedAt: Date
    let appVersion: String
    let buildNumber: String
}

private struct BackupWorkout: Codable {
    let id: UUID
    let date: Date
    let workoutType: String
    let createdAt: Date
    let updatedAt: Date
    let exercises: [BackupWorkoutExercise]
}

private struct BackupWorkoutExercise: Codable {
    let id: UUID
    let exerciseName: String
    let weightKg: Double
    let sets: Int
    let reps: Int
    let order: Int
}

private struct BackupTemplate: Codable {
    let id: UUID
    let workoutType: String
    let createdAt: Date
    let updatedAt: Date
    let exercises: [BackupTemplateExercise]
}

private struct BackupTemplateExercise: Codable {
    let id: UUID
    let exerciseName: String
    let defaultWeightKg: Double
    let defaultSets: Int
    let defaultReps: Int
    let order: Int
}
