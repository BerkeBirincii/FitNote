import Observation
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: HomeViewModel
    @State private var selectedDetent: PresentationDetent = .medium

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                CalendarView(
                    monthTitle: viewModel.monthTitle,
                    days: viewModel.calendarDays,
                    onPreviousMonth: viewModel.previousMonth,
                    onNextMonth: viewModel.nextMonth,
                    onDayTapped: viewModel.tapDay
                )

                VStack(alignment: .leading, spacing: 12) {
                    Text(Strings.Home.recentWorkouts)
                        .font(.headline)

                    if viewModel.recentWorkouts.isEmpty {
                        EmptyStateView(
                            icon: "dumbbell",
                            title: Strings.Home.noWorkoutsTitle,
                            message: Strings.Home.noWorkoutsMessage,
                            actionTitle: Strings.Home.startTodayWorkout,
                            action: viewModel.tapFAB
                        )
                    } else {
                        ForEach(viewModel.recentWorkouts) { workout in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(DateHelpers.shortDate(workout.date))
                                        .font(.headline)
                                    Spacer()
                                    TagBadgeView(text: workout.type?.rawValue ?? workout.workoutType, systemImage: workout.type?.iconName)
                                }
                                Text(Strings.Home.exerciseCount(workout.orderedExercises.count))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(16)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .onTapGesture {
                                viewModel.selectedWorkout = workout
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle(Strings.Home.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(Strings.Home.openTemplates) {
                    viewModel.isTemplateManagerPresented = true
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                Button(action: viewModel.tapFAB) {
                    Image(systemName: "plus")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.accentColor)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.16), radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 8)
            }
        }
        .fullScreenCover(isPresented: $viewModel.isCreationPresented, onDismiss: {
            Task { try? await viewModel.refresh() }
        }) {
            if let date = viewModel.selectedCreationDate {
                WorkoutCreationFlowView(
                    viewModel: WorkoutCreationViewModel(modelContext: modelContext, initialDate: date),
                    onCompleted: {
                        try? await viewModel.refresh()
                    }
                )
            }
        }
        .sheet(item: $viewModel.selectedWorkout, onDismiss: {
            Task { try? await viewModel.refresh() }
        }) { workout in
            DayDetailPopupView(
                viewModel: WorkoutDetailViewModel(modelContext: modelContext, workout: workout),
                onChanged: {
                    try? await viewModel.refresh()
                }
            )
            .presentationDetents([.medium, .large], selection: $selectedDetent)
            .presentationDragIndicator(.visible)
            .onAppear {
                selectedDetent = .medium
            }
        }
        .sheet(isPresented: $viewModel.isTemplateManagerPresented) {
            TemplateManagerView()
                .presentationDetents([.large])
        }
        .alert(
            Strings.General.errorTitle,
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            actions: {
                Button(Strings.General.done) {
                    viewModel.errorMessage = nil
                }
            },
            message: {
                Text(viewModel.errorMessage ?? "")
            }
        )
    }
}

#Preview {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(modelContext: PreviewData.previewContainer.mainContext))
    }
    .modelContainer(PreviewData.previewContainer)
}
