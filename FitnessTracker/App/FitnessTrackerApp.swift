import SwiftUI

@main
struct FitnessTrackerApp: App {
    let bootstrap = AppContainer.sharedBootstrap

    var body: some Scene {
        WindowGroup {
            AppRootView(launchNotice: bootstrap.launchNotice)
                .modelContainer(bootstrap.container)
        }
    }
}
