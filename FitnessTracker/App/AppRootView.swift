import SwiftData
import SwiftUI

struct AppRootView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        RootTabView(modelContext: modelContext)
    }
}

private enum AppTab: Hashable {
    case templates
    case home
    case analytics
    case create
}

struct RootTabView: View {
    private let modelContext: ModelContext
    @State private var homeViewModel: HomeViewModel
    @State private var analyticsViewModel: AnalyticsViewModel
    @State private var selectedTab: AppTab = .home
    @State private var selectedDetent: PresentationDetent = .medium

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        _homeViewModel = State(initialValue: HomeViewModel(modelContext: modelContext))
        _analyticsViewModel = State(initialValue: AnalyticsViewModel(modelContext: modelContext))
    }

    var body: some View {
        @Bindable var bindableHomeViewModel = homeViewModel

        TabView(selection: tabSelection) {
            TemplateManagerView()
                .tag(AppTab.templates)
                .tabItem {
                    Label(Strings.Templates.title, systemImage: "square.stack.3d.up")
                }

            NavigationStack {
                HomeView(viewModel: bindableHomeViewModel)
            }
            .tag(AppTab.home)
            .tabItem {
                Label(Strings.Home.title, systemImage: "house")
            }

            NavigationStack {
                AnalyticsView(viewModel: analyticsViewModel)
            }
            .tag(AppTab.analytics)
            .tabItem {
                Label(Strings.Analytics.title, systemImage: "chart.bar")
            }

            EmptyView()
                .tag(AppTab.create)
                .tabItem {
                    Label("Create", systemImage: "plus.circle")
                }
        }
        .fullScreenCover(isPresented: creationPresentationBinding, onDismiss: dismissCreationFlow) {
            if let date = bindableHomeViewModel.selectedCreationDate {
                WorkoutCreationFlowView(
                    viewModel: WorkoutCreationViewModel(modelContext: modelContext, initialDate: date),
                    onCompleted: {
                        await refreshContent()
                    }
                )
            } else {
                VStack(spacing: 20) {
                    ContentUnavailableView(
                        "Workout creation unavailable",
                        systemImage: "calendar.badge.exclamationmark",
                        description: Text("Pick a valid workout date and try again.")
                    )

                    Button(Strings.General.close, action: dismissCreationFlow)
                        .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .sheet(item: $bindableHomeViewModel.selectedWorkout, onDismiss: {
            Task {
                await refreshContent()
            }
        }) { workout in
            DayDetailPopupView(
                viewModel: WorkoutDetailViewModel(modelContext: modelContext, workout: workout),
                onChanged: {
                    await refreshContent()
                },
                onDeleted: { workoutID in
                    homeViewModel.handleDeletedWorkout(id: workoutID)
                    Task {
                        await analyticsViewModel.reload()
                    }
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

    private var tabSelection: Binding<AppTab> {
        Binding(
            get: { selectedTab },
            set: { newValue in
                guard newValue != .create else {
                    homeViewModel.tapFAB()
                    if homeViewModel.selectedCreationDate == nil, homeViewModel.selectedWorkout == nil {
                        homeViewModel.errorMessage = "Unable to open workout creation without a valid date."
                    }
                    return
                }

                selectedTab = newValue
            }
        )
    }

    private var creationPresentationBinding: Binding<Bool> {
        Binding(
            get: { homeViewModel.selectedCreationDate != nil },
            set: { isPresented in
                guard !isPresented else { return }
                dismissCreationFlow()
            }
        )
    }

    private func dismissCreationFlow() {
        homeViewModel.selectedCreationDate = nil
        homeViewModel.isCreationPresented = false
    }

    private func refreshContent() async {
        do {
            try await homeViewModel.refresh()
        } catch {
            homeViewModel.errorMessage = error.localizedDescription
        }

        await analyticsViewModel.reload()
    }
}

#Preview {
    AppRootView()
        .modelContainer(PreviewData.previewContainer)
}
