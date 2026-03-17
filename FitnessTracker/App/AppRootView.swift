import SwiftData
import SwiftUI

struct AppRootView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        RootTabView(modelContext: modelContext)
    }
}

struct RootTabView: View {
    private let modelContext: ModelContext
    @State private var homeViewModel: HomeViewModel
    @State private var analyticsViewModel: AnalyticsViewModel

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        _homeViewModel = State(initialValue: HomeViewModel(modelContext: modelContext))
        _analyticsViewModel = State(initialValue: AnalyticsViewModel(modelContext: modelContext))
    }

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(viewModel: homeViewModel)
            }
            .tabItem {
                Label(Strings.Tabs.home, systemImage: "house")
            }

            NavigationStack {
                AnalyticsView(viewModel: analyticsViewModel)
            }
            .tabItem {
                Label(Strings.Tabs.analytics, systemImage: "chart.bar")
            }
        }
        .task {
            await homeViewModel.bootstrap()
            await analyticsViewModel.reload()
        }
    }
}

#Preview {
    AppRootView()
        .modelContainer(PreviewData.previewContainer)
}
