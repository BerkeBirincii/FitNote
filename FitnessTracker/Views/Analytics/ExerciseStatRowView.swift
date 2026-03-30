import SwiftUI

struct ExerciseStatRowView: View {
    let stat: ExerciseAnalyticsStat

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(stat.exerciseName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text(deltaLabelText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(deltaColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(deltaColor.opacity(0.14))
                    .clipShape(Capsule())
            }

            HStack(spacing: 12) {
                metricColumn(title: Strings.Analytics.averageWeight, value: FormatHelpers.kilogramText(stat.averageWeight))
                metricColumn(title: Strings.Analytics.averagePattern, value: FormatHelpers.setRepPattern(sets: stat.averageSets, reps: stat.averageReps))
            }

            HStack(spacing: 12) {
                metricColumn(title: Strings.Analytics.maxWeight, value: FormatHelpers.kilogramText(stat.maxWeight))
                metricColumn(title: Strings.Analytics.sessionCount, value: "\(stat.sessionCount)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var deltaLabelText: String {
        stat.changeChipText
    }

    private var deltaColor: Color {
        let hasPositiveDelta = (stat.weightDelta ?? 0) > 0 || (stat.repsDelta ?? 0) > 0
        let hasNegativeDelta = (stat.weightDelta ?? 0) < 0 || (stat.repsDelta ?? 0) < 0

        if hasPositiveDelta == hasNegativeDelta {
            return .secondary
        }

        if hasPositiveDelta {
            return .green
        }

        return .red
    }

    @ViewBuilder
    private func metricColumn(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AllTimeExerciseStatRowView: View {
    let stat: AllTimeExerciseAnalyticsStat

    private var direction: DeltaDirection {
        DeltaDirection.direction(
            weightDelta: stat.weightDelta,
            repsDelta: stat.repsDelta,
            setsDelta: stat.setsDelta,
            previousWeightKg: stat.firstWeightKg
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(stat.exerciseName)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Text(direction.analyticsStatusText)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(direction.analyticsTintColor)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(direction.analyticsTintColor.opacity(direction == .neutral ? 0.10 : 0.14))
                            .clipShape(Capsule())

                        Text(Strings.General.sessionCount(stat.sessionCount))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: 12)

                DeltaArrowIcon(direction: direction)
            }

            HStack(spacing: 12) {
                detailColumn(title: Strings.Analytics.firstRecord, value: stat.firstRecordSummary)
                detailColumn(title: Strings.Analytics.lastRecord, value: stat.lastRecordSummary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(Strings.Analytics.difference)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(stat.changeSummaryText)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(direction == .neutral ? Color.primary : direction.analyticsTintColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(direction.analyticsCardBackgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(direction.analyticsCardBorderColor, lineWidth: 0.8)
        )
    }

    @ViewBuilder
    private func detailColumn(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
