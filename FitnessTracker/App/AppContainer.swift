import SwiftData
import Foundation

enum AppContainer {
    struct BootstrapResult {
        let container: ModelContainer
        let launchNotice: String?
    }

    private enum ContainerBootstrapError: Error {
        case simulatedOpenFailure
    }

    private static let processInfo = ProcessInfo.processInfo

    static let schema = Schema([
        Workout.self,
        ExerciseEntry.self,
        WorkoutTemplate.self,
        TemplateExerciseEntry.self
    ])

    @MainActor
    static let sharedBootstrap: BootstrapResult = {
        do {
            if isUITesting {
                return try makeUITestBootstrap()
            }

            let storeURL = try persistentStoreURL()
            return try openStoredContainer(
                at: storeURL,
                seedTemplates: false,
                seedSampleWorkouts: false,
                seedDevelopmentData: shouldSeedDevelopmentDummyData
            )
        } catch {
            let fallbackContainer = makeInMemoryContainer()
            return BootstrapResult(
                container: fallbackContainer,
                launchNotice: Strings.Persistence.temporaryStore
            )
        }
    }()

    @MainActor
    static let sharedContainer: ModelContainer = sharedBootstrap.container

    private static var isUITesting: Bool {
        processInfo.arguments.contains("UITEST_MODE")
    }

    private static var shouldResetUITestData: Bool {
        processInfo.arguments.contains("UITEST_RESET_DATA")
    }

    private static var shouldSeedUITestSampleData: Bool {
        processInfo.arguments.contains("UITEST_SEED_SAMPLE_DATA")
    }

    private static var shouldSeedDevelopmentDummyData: Bool {
        processInfo.arguments.contains("SEED_DEVELOPMENT_DUMMY_DATA")
    }

    private static var shouldForceUITestStoreRecovery: Bool {
        processInfo.arguments.contains("UITEST_FORCE_STORE_RECOVERY")
    }

    private static func persistentStoreURL() throws -> URL {
        try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ).appending(path: "FitnessTracker.store")
    }

    private static func storeArtifactURLs(for storeURL: URL) -> [URL] {
        [
            storeURL,
            URL(fileURLWithPath: storeURL.path + "-shm"),
            URL(fileURLWithPath: storeURL.path + "-wal")
        ]
    }

    private static func makeStoredContainer(at storeURL: URL) throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, url: storeURL)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    @MainActor
    private static func openStoredContainer(
        at storeURL: URL,
        seedTemplates: Bool,
        seedSampleWorkouts: Bool,
        seedDevelopmentData: Bool,
        simulateInitialFailure: Bool = false
    ) throws -> BootstrapResult {
        do {
            if simulateInitialFailure {
                throw ContainerBootstrapError.simulatedOpenFailure
            }

            let container = try makeStoredContainer(at: storeURL)
            try postOpenSetup(
                for: container,
                seedTemplates: seedTemplates,
                seedSampleWorkouts: seedSampleWorkouts,
                seedDevelopmentData: seedDevelopmentData
            )
            return BootstrapResult(container: container, launchNotice: nil)
        } catch {
            try archiveStoreArtifactsIfNeeded(at: storeURL)

            do {
                let recoveredContainer = try makeStoredContainer(at: storeURL)
                try postOpenSetup(
                    for: recoveredContainer,
                    seedTemplates: seedTemplates,
                    seedSampleWorkouts: seedSampleWorkouts,
                    seedDevelopmentData: seedDevelopmentData
                )
                return BootstrapResult(
                    container: recoveredContainer,
                    launchNotice: Strings.Persistence.recoveredStore
                )
            } catch {
                let fallbackContainer = makeInMemoryContainer()
                try? postOpenSetup(
                    for: fallbackContainer,
                    seedTemplates: seedTemplates,
                    seedSampleWorkouts: seedSampleWorkouts,
                    seedDevelopmentData: seedDevelopmentData
                )
                return BootstrapResult(
                    container: fallbackContainer,
                    launchNotice: Strings.Persistence.temporaryStore
                )
            }
        }
    }

    @MainActor
    private static func postOpenSetup(
        for container: ModelContainer,
        seedTemplates: Bool,
        seedSampleWorkouts: Bool,
        seedDevelopmentData: Bool
    ) throws {
        let context = container.mainContext

        if seedTemplates {
            let templateService = TemplatePersistenceService(modelContext: context)
            try? templateService.seedTemplatesIfNeeded()
        }

        if seedSampleWorkouts {
            try seedSampleWorkoutsIfNeeded(in: context)
        }

        if seedDevelopmentData {
            try seedDevelopmentDummyData(in: context)
        }
    }

    private static func archiveStoreArtifactsIfNeeded(at storeURL: URL) throws {
        let fileManager = FileManager.default
        let artifactURLs = storeArtifactURLs(for: storeURL)
            .filter { fileManager.fileExists(atPath: $0.path) }

        guard !artifactURLs.isEmpty else { return }

        let archiveDirectory = storeURL
            .deletingLastPathComponent()
            .appending(path: "RecoveredStores", directoryHint: .isDirectory)
            .appending(path: recoveryDirectoryName(), directoryHint: .isDirectory)

        try fileManager.createDirectory(at: archiveDirectory, withIntermediateDirectories: true)

        for artifactURL in artifactURLs {
            let destinationURL = archiveDirectory.appending(path: artifactURL.lastPathComponent)
            if fileManager.fileExists(atPath: destinationURL.path) {
                try? fileManager.removeItem(at: destinationURL)
            }
            try fileManager.moveItem(at: artifactURL, to: destinationURL)
        }
    }

    private static func recoveryDirectoryName() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime]
        return "Recovery-\(formatter.string(from: Date()).replacingOccurrences(of: ":", with: "-"))"
    }

    private static func makeInMemoryContainer() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("In-memory ModelContainer oluşturulamadı: \(error.localizedDescription)")
        }
    }

    @MainActor
    private static func makeUITestBootstrap() throws -> BootstrapResult {
        let fileManager = FileManager.default
        let uiTestDirectory = fileManager.temporaryDirectory.appending(path: "FitnessTrackerUITests", directoryHint: .isDirectory)
        try fileManager.createDirectory(at: uiTestDirectory, withIntermediateDirectories: true)

        let storeURL = uiTestDirectory.appending(path: "FitnessTracker.store")
        if shouldResetUITestData {
            for artifactURL in storeArtifactURLs(for: storeURL) where fileManager.fileExists(atPath: artifactURL.path) {
                try? fileManager.removeItem(at: artifactURL)
            }
        }

        return try openStoredContainer(
            at: storeURL,
            seedTemplates: true,
            seedSampleWorkouts: shouldSeedUITestSampleData,
            seedDevelopmentData: false,
            simulateInitialFailure: shouldForceUITestStoreRecovery
        )
    }

    @MainActor
    private static func seedSampleWorkoutsIfNeeded(in context: ModelContext) throws {
        let existingWorkouts = try context.fetch(FetchDescriptor<Workout>())
        guard existingWorkouts.isEmpty else { return }

        sampleWorkouts().forEach { context.insert($0) }
        try context.save()
    }

    @MainActor
    private static func seedDevelopmentDummyData(in context: ModelContext) throws {
        let existingWorkouts = try context.fetch(FetchDescriptor<Workout>())
        let existingDates = Set(existingWorkouts.map(\.date))
        let generatedWorkouts = developmentDummyWorkouts()
            .filter { !existingDates.contains($0.date) }

        guard !generatedWorkouts.isEmpty else { return }

        generatedWorkouts.forEach { context.insert($0) }
        try context.save()

        print("Seeded \(generatedWorkouts.count) development dummy workouts.")
    }

    private static func sampleWorkouts() -> [Workout] {
        let baseDate = DateHelpers.startOfDay(Date())
        return [
            seededWorkout(
                date: baseDate,
                type: .push,
                exercises: [
                    ("Bench Press", 85, 6),
                    ("Shoulder Press", 25, 11)
                ]
            ),
            seededWorkout(
                date: DateHelpers.calendar.date(byAdding: .day, value: -1, to: baseDate) ?? baseDate,
                type: .push,
                exercises: [
                    ("Bench Press", 70, 7),
                    ("Shoulder Press", 22.5, 9)
                ]
            ),
            seededWorkout(
                date: DateHelpers.calendar.date(byAdding: .day, value: -2, to: baseDate) ?? baseDate,
                type: .push,
                exercises: [
                    ("Bench Press", 80, 8),
                    ("Shoulder Press", 23, 10)
                ]
            ),
            seededWorkout(
                date: DateHelpers.calendar.date(byAdding: .day, value: -3, to: baseDate) ?? baseDate,
                type: .push,
                exercises: [
                    ("Bench Press", 80, 8),
                    ("Shoulder Press", 25, 10)
                ]
            )
        ]
    }

    private static func developmentDummyWorkouts() -> [Workout] {
        let baseDate = DateHelpers.startOfDay(Date())
        let workoutTypes: [WorkoutType] = [.push, .pull, .legs, .chest, .back, .shoulders, .arms]
        let sessionOffsets = Array(stride(from: 58, through: 0, by: -2))
        var exerciseOccurrences: [String: Int] = [:]

        return sessionOffsets.enumerated().map { index, daysBack in
            let type = workoutTypes[index % workoutTypes.count]
            let date = DateHelpers.calendar.date(byAdding: .day, value: -daysBack, to: baseDate) ?? baseDate
            let entries = Array(DefaultExerciseProvider.exercises(for: type).prefix(4)).enumerated().map { exerciseIndex, name in
                let occurrence = exerciseOccurrences[name, default: 0]
                exerciseOccurrences[name] = occurrence + 1

                return ExerciseEntry(
                    exerciseName: name,
                    weightKg: generatedWeight(for: type, exerciseIndex: exerciseIndex, occurrence: occurrence),
                    sets: exerciseIndex == 0 ? 4 : 3,
                    reps: generatedReps(exerciseIndex: exerciseIndex, occurrence: occurrence),
                    order: exerciseIndex
                )
            }

            return Workout(
                date: date,
                workoutType: type.rawValue,
                exercises: entries,
                createdAt: date,
                updatedAt: date
            )
        }
    }

    private static func generatedWeight(for type: WorkoutType, exerciseIndex: Int, occurrence: Int) -> Double {
        let typeBaseWeight: [WorkoutType: Double] = [
            .push: 35,
            .pull: 40,
            .legs: 55,
            .chest: 37.5,
            .back: 42.5,
            .shoulders: 20,
            .arms: 17.5
        ]
        let progressionStep = [2.5, 2.0, 1.5, 1.25]
        let variationPattern = [0.0, 0.5, -0.5, 1.0, 0.0, 1.5]

        let baseWeight = (typeBaseWeight[type] ?? 25) + Double(exerciseIndex * 6)
        let progression = Double(occurrence) * progressionStep[min(exerciseIndex, progressionStep.count - 1)]
        let variation = variationPattern[(occurrence + exerciseIndex) % variationPattern.count]

        return max(5, baseWeight + progression + variation)
    }

    private static func generatedReps(exerciseIndex: Int, occurrence: Int) -> Int {
        let patterns = [
            [8, 9, 8, 10, 9, 11],
            [10, 10, 9, 11, 10, 12],
            [12, 11, 12, 10, 13, 11],
            [15, 14, 13, 15, 12, 14]
        ]
        let pattern = patterns[min(exerciseIndex, patterns.count - 1)]
        return pattern[occurrence % pattern.count]
    }

    private static func seededWorkout(
        date: Date,
        type: WorkoutType,
        exercises: [(name: String, weightKg: Double, reps: Int)]
    ) -> Workout {
        let entries = exercises.enumerated().map { index, exercise in
            ExerciseEntry(
                exerciseName: exercise.name,
                weightKg: exercise.weightKg,
                sets: 3,
                reps: exercise.reps,
                order: index
            )
        }

        return Workout(
            date: DateHelpers.startOfDay(date),
            workoutType: type.rawValue,
            exercises: entries
        )
    }

}
