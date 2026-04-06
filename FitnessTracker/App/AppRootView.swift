import SwiftData
import SwiftUI

struct AppRootView: View {
    @Environment(\.modelContext) private var modelContext
    let launchNotice: String?

    var body: some View {
        RootTabView(modelContext: modelContext, launchNotice: launchNotice)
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
    private let launchNotice: String?
    @State private var homeViewModel: HomeViewModel
    @State private var analyticsViewModel: AnalyticsViewModel
    @State private var creationViewModel: WorkoutCreationViewModel?
    @State private var savedCreationSnapshots: [Date: WorkoutCreationRecoverySnapshot] = [:]
    @State private var selectedTab: AppTab = .home
    @State private var selectedDetent: PresentationDetent = .medium
    @State private var visibleLaunchNotice: String?

    init(modelContext: ModelContext, launchNotice: String? = nil) {
        self.modelContext = modelContext
        self.launchNotice = launchNotice
        _homeViewModel = State(initialValue: HomeViewModel(modelContext: modelContext))
        _analyticsViewModel = State(initialValue: AnalyticsViewModel(modelContext: modelContext))
        _visibleLaunchNotice = State(initialValue: launchNotice)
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
                AnalyticsView(viewModel: analyticsViewModel) {
                    selectedTab = .home
                    homeViewModel.tapFAB()
                }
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
            if let creationViewModel {
                WorkoutCreationFlowView(
                    viewModel: creationViewModel,
                    onCompleted: {
                        storeCreationSnapshot(nil, for: creationViewModel.initialDate)
                        await refreshContent()
                    },
                    onClose: { snapshot in
                        storeCreationSnapshot(snapshot, for: creationViewModel.initialDate)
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
        .overlay(alignment: .bottom) {
            if let visibleLaunchNotice {
                ToastOverlayView(message: visibleLaunchNotice)
                    .accessibilityIdentifier("app.launchNotice")
                    .task(id: visibleLaunchNotice) {
                        do {
                            try await Task.sleep(for: .seconds(8))
                        } catch {
                            return
                        }

                        guard !Task.isCancelled, self.visibleLaunchNotice == visibleLaunchNotice else { return }
                        self.visibleLaunchNotice = nil
                    }
            }
        }
        .onChange(of: bindableHomeViewModel.selectedCreationDate) { _, newDate in
            guard let newDate else {
                creationViewModel = nil
                return
            }

            presentCreationFlow(for: newDate)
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
            get: { creationViewModel != nil },
            set: { isPresented in
                guard !isPresented else { return }
                dismissCreationFlow()
            }
        )
    }

    private func dismissCreationFlow() {
        creationViewModel = nil
        homeViewModel.selectedCreationDate = nil
        homeViewModel.isCreationPresented = false
    }

    private func presentCreationFlow(for date: Date) {
        let normalizedDate = DateHelpers.startOfDay(date)
        guard creationViewModel?.initialDate != normalizedDate else { return }

        creationViewModel = WorkoutCreationViewModel(
            modelContext: modelContext,
            initialDate: normalizedDate,
            restoredSnapshot: savedCreationSnapshots[normalizedDate]
        )
    }

    private func storeCreationSnapshot(_ snapshot: WorkoutCreationRecoverySnapshot?, for date: Date) {
        let normalizedDate = DateHelpers.startOfDay(date)

        if let snapshot {
            savedCreationSnapshots[normalizedDate] = snapshot
        } else {
            savedCreationSnapshots.removeValue(forKey: normalizedDate)
        }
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
    AppRootView(launchNotice: nil)
        .modelContainer(PreviewData.previewContainer)
}
