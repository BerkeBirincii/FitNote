import Observation
import SwiftUI

struct AnalyticsView: View {
    @Bindable var viewModel: AnalyticsViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Picker(Strings.Analytics.title, selection: Binding(get: { viewModel.selectedPeriod }, set: { viewModel.selectPeriod($0) })) {
                    ForEach(AnalyticsPeriod.allCases) { period in
                        Text(period.title).tag(period)
                    }
                }
                .pickerStyle(.segmented)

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
                            Image(systemName: "chevron.left")
                                .font(.callout.weight(.bold))
                                .frame(width: 34, height: 34)
                                .background(Color(uiColor: .systemBackground))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Show previous \(viewModel.currentPeriodTypeLabel.lowercased())")

                        Button(action: viewModel.goToNextPeriod) {
                            Image(systemName: "chevron.right")
                                .font(.callout.weight(.bold))
                                .frame(width: 34, height: 34)
                                .background(Color(uiColor: .systemBackground))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Show next \(viewModel.currentPeriodTypeLabel.lowercased())")
                        .disabled(!viewModel.canNavigateForward)
                        .opacity(viewModel.canNavigateForward ? 1 : 0.35)
                    }
                }
                .padding(14)
                .background(Color(uiColor: .secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                if viewModel.cards.isEmpty {
                    if viewModel.hasAnyWorkoutData {
                        EmptyStateView(
                            icon: "calendar.badge.exclamationmark",
                            title: Strings.Analytics.periodEmptyTitle,
                            message: Strings.Analytics.periodEmptyMessage
                        )
                    } else {
                        EmptyStateView(
                            icon: "chart.bar",
                            title: Strings.Analytics.emptyTitle,
                            message: Strings.Analytics.emptyMessage
                        )
                    }
                } else {
                    ForEach(viewModel.cards) { card in
                        WorkoutTypeCardView(card: card)
                    }
                }
            }
            .padding(16)
        }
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
