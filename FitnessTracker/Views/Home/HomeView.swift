import Observation
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: HomeViewModel
    @State private var isSettingsPresented = false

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
                        ForEach(viewModel.recentWorkoutCards) { card in
                            Button {
                                viewModel.selectedWorkout = card.workout
                            } label: {
                                recentWorkoutCard(card)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
        }
        .accessibilityIdentifier("home.screen")
        .navigationTitle(Strings.Home.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isSettingsPresented = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .accessibilityIdentifier("home.openSettings")
                .accessibilityLabel(Strings.Settings.title)
            }
        }
        .sheet(isPresented: $isSettingsPresented) {
            SettingsView(viewModel: SettingsViewModel(modelContext: modelContext))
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

    private func recentWorkoutCard(_ card: RecentWorkoutCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(DateHelpers.shortDate(card.workout.date))
                    .font(.headline)

                Spacer()

                TagBadgeView(
                    text: card.workout.type?.rawValue ?? card.workout.workoutType,
                    group: card.workout.type
                )
            }

            Text(Strings.Home.exerciseCount(card.workout.orderedExercises.count))
                .foregroundStyle(.secondary)

            if !card.visibleComparisons.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(card.visibleComparisons) { comparison in
                        comparisonRow(comparison)
                    }

                    if card.hiddenComparisonCount > 0 {
                        Text(Strings.Home.moreChangesCount(card.hiddenComparisonCount))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func comparisonRow(_ comparison: ExerciseComparison) -> some View {
        HStack(alignment: .top, spacing: 10) {
            DeltaArrowIcon(direction: comparisonDirection(for: comparison))

            VStack(alignment: .leading, spacing: 2) {
                Text(comparison.exerciseName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(comparison.compactChangeText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(comparison.exerciseName), \(comparison.compactChangeText)")
    }

    private func comparisonDirection(for comparison: ExerciseComparison) -> DeltaDirection {
        DeltaDirection.direction(
            weightDelta: comparison.displayWeightDelta,
            repsDelta: comparison.displayRepsDelta,
            previousWeightKg: comparison.previousWeightKg
        )
    }
}

#Preview {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(modelContext: PreviewData.previewContainer.mainContext))
    }
    .modelContainer(PreviewData.previewContainer)
}
