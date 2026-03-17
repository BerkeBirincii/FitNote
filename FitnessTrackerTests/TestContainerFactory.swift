import SwiftData
@testable import FitnessTracker

@MainActor
enum TestContainerFactory {
    static func makeContainer() throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: AppContainer.schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: AppContainer.schema, configurations: [configuration])
    }
}
