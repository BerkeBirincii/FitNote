import Observation
import SwiftUI

struct AnalyticsView: View {
    @Bindable var viewModel: AnalyticsViewModel
    let onStartWorkout: (() -> Void)?

    init(viewModel: AnalyticsViewModel, onStartWorkout: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.onStartWorkout = onStartWorkout
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Picker(Strings.Analytics.title, selection: Binding(get: { viewModel.selectedPeriod }, set: { viewModel.selectPeriod($0) })) {
                    ForEach(AnalyticsPeriod.allCases) { period in
                        Text(period.title).tag(period)
                    }
                }
                .pickerStyle(.segmented)

                if viewModel.selectedPeriod.showsPeriodNavigation {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.currentPeriodTypeLabel)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(viewModel.currentPeriodTitle)
                                .font(.headline)
                            Text(viewModel.currentPeriodSubtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        HStack(spacing: 12) {
                            Button(action: viewModel.goToPreviousPeriod) {
                                Label("Önceki \(viewModel.currentPeriodTypeLabel.lowercased()) göster", systemImage: "chevron.left")
                                    .labelStyle(.iconOnly)
                                    .font(.callout.weight(.bold))
                                    .frame(minWidth: 44, minHeight: 44)
                                    .background(Color(uiColor: .systemBackground))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Önceki \(viewModel.currentPeriodTypeLabel.lowercased()) göster")

                            Button(action: viewModel.goToNextPeriod) {
                                Label("Sonraki \(viewModel.currentPeriodTypeLabel.lowercased()) göster", systemImage: "chevron.right")
                                    .labelStyle(.iconOnly)
                                    .font(.callout.weight(.bold))
                                    .frame(minWidth: 44, minHeight: 44)
                                    .background(Color(uiColor: .systemBackground))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Sonraki \(viewModel.currentPeriodTypeLabel.lowercased()) göster")
                            .disabled(!viewModel.canNavigateForward)
                            .opacity(viewModel.canNavigateForward ? 1 : 0.35)
                        }
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                if !viewModel.hasVisibleCards {
                    if viewModel.hasAnyWorkoutData {
                        EmptyStateView(
                            icon: "calendar.badge.exclamationmark",
                            title: Strings.Analytics.periodEmptyTitle,
                            message: Strings.Analytics.periodEmptyMessage
                        )
                        .accessibilityIdentifier("analytics.empty.period")
                    } else {
                        EmptyStateView(
                            icon: "chart.bar",
                            title: Strings.Analytics.emptyTitle,
                            message: Strings.Analytics.emptyMessage,
                            actionTitle: Strings.Home.startTodayWorkout,
                            actionAccessibilityIdentifier: "analytics.empty.startWorkout",
                            action: onStartWorkout
                        )
                        .accessibilityIdentifier("analytics.empty.global")
                    }
                } else {
                    if viewModel.isAllTimeSelected {
                        ForEach(viewModel.allTimeCards) { card in
                            AllTimeWorkoutTypeCardView(card: card)
                        }
                    } else {
                        ForEach(viewModel.cards) { card in
                            WorkoutTypeCardView(card: card)
                        }
                    }
                }
            }
            .padding(16)
        }
        .accessibilityIdentifier("analytics.screen")
        .navigationTitle(Strings.Analytics.title)
        .task {
            await viewModel.reload()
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
        AnalyticsView(viewModel: AnalyticsViewModel(modelContext: PreviewData.previewContainer.mainContext))
    }
    .modelContainer(PreviewData.previewContainer)
}
