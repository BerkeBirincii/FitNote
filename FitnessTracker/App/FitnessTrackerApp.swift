import SwiftUI

@main
struct FitnessTrackerApp: App {
    let modelContainer = AppContainer.sharedContainer

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .modelContainer(modelContainer)
        }
    }
}
