import SwiftData
import SwiftUI

struct AppRootView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        RootTabView(modelContext: modelContext)
    }
}

private enum AppTab: Hashable {
    case home
    case create
    case analytics
}

struct RootTabView: View {
    private let modelContext: ModelContext
    @State private var homeViewModel: HomeViewModel
    @State private var analyticsViewModel: AnalyticsViewModel
    @State private var selectedTab: AppTab = .home
    @State private var lastContentTab: AppTab = .home
    @State private var selectedDetent: PresentationDetent = .medium

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        _homeViewModel = State(initialValue: HomeViewModel(modelContext: modelContext))
        _analyticsViewModel = State(initialValue: AnalyticsViewModel(modelContext: modelContext))
    }

    var body: some View {
        @Bindable var homeViewModel = homeViewModel

        TabView(selection: $selectedTab) {
            Color.clear
                .tag(AppTab.create)
                .tabItem {
                    Image(systemName: "plus.circle")
                }

            NavigationStack {
                HomeView(viewModel: homeViewModel)
            }
            .tag(AppTab.home)
            .tabItem {
                Image(systemName: "house")
            }

            NavigationStack {
                AnalyticsView(viewModel: analyticsViewModel)
            }
            .tag(AppTab.analytics)
            .tabItem {
                Image(systemName: "chart.bar")
            }
        }
        .onChange(of: selectedTab) { _, newValue in
            guard newValue != .create else {
                homeViewModel.tapFAB()
                selectedTab = lastContentTab
                return
            }
            lastContentTab = newValue
        }
        .fullScreenCover(isPresented: $homeViewModel.isCreationPresented, onDismiss: {
            Task {
                try? await homeViewModel.refresh()
                await analyticsViewModel.reload()
            }
        }) {
            if let date = homeViewModel.selectedCreationDate {
                WorkoutCreationFlowView(
                    viewModel: WorkoutCreationViewModel(modelContext: modelContext, initialDate: date),
                    onCompleted: {
                        try? await homeViewModel.refresh()
                        await analyticsViewModel.reload()
                    }
                )
            }
        }
        .sheet(item: $homeViewModel.selectedWorkout, onDismiss: {
            Task {
                try? await homeViewModel.refresh()
                await analyticsViewModel.reload()
            }
        }) { workout in
            DayDetailPopupView(
                viewModel: WorkoutDetailViewModel(modelContext: modelContext, workout: workout),
                onChanged: {
                    try? await homeViewModel.refresh()
                    await analyticsViewModel.reload()
                }
            )
            .presentationDetents([.medium, .large], selection: $selectedDetent)
            .presentationDragIndicator(.visible)
            .onAppear {
                selectedDetent = .medium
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
