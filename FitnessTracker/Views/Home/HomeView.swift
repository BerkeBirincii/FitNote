import Observation
import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel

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
                            Button {
                                viewModel.selectedWorkout = workout
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(DateHelpers.shortDate(workout.date))
                                            .font(.headline)
                                        Spacer()
                                        TagBadgeView(text: workout.type?.rawValue ?? workout.workoutType, group: workout.type)
                                    }
                                    Text(Strings.Home.exerciseCount(workout.orderedExercises.count))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(16)
                                .background(Color(uiColor: .secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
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
