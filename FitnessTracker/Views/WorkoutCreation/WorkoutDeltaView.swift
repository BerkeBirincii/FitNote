import SwiftUI

struct ExerciseDelta: Identifiable, Hashable {
    let name: String
    let weightDelta: Double?
    let repsDelta: Int?
    let previousWeightKg: Double?

    var id: String {
        let weightComponent = weightDelta.map { String($0.bitPattern) } ?? "nil"
        let repsComponent = repsDelta.map(String.init) ?? "nil"
        let previousWeightComponent = previousWeightKg.map { String($0.bitPattern) } ?? "nil"
        return "\(name)|\(weightComponent)|\(repsComponent)|\(previousWeightComponent)"
    }

    init(name: String, weightDelta: Double?, repsDelta: Int?, previousWeightKg: Double? = nil) {
        self.name = name
        self.weightDelta = weightDelta
        self.repsDelta = repsDelta
        self.previousWeightKg = previousWeightKg
    }

    init(comparison: ExerciseComparison) {
        name = comparison.exerciseName

        if comparison.isNew {
            weightDelta = nil
            repsDelta = nil
            previousWeightKg = nil
        } else {
            weightDelta = comparison.weightDelta.flatMap { abs($0) > 0.0001 ? $0 : nil }
            repsDelta = comparison.repsDelta.flatMap { $0 != 0 ? $0 : nil }
            previousWeightKg = comparison.previousWeightKg
        }
    }
}

enum DeltaDirection {
    case strongIncrease
    case increase
    case neutral
    case decrease
    case strongDecrease

    var isPositive: Bool {
        self == .increase || self == .strongIncrease
    }

    var isNegative: Bool {
        self == .decrease || self == .strongDecrease
    }

    static func direction(for delta: Double?) -> DeltaDirection {
        guard let delta else { return .neutral }
        return delta > 0 ? .increase : delta < 0 ? .decrease : .neutral
    }

    static func direction(for delta: Int?) -> DeltaDirection {
        guard let delta else { return .neutral }
        return delta > 0 ? .increase : delta < 0 ? .decrease : .neutral
    }

    static func direction(weightDelta: Double?, repsDelta: Int?, previousWeightKg: Double? = nil) -> DeltaDirection {
        direction(
            weightDelta: weightDelta,
            repsDelta: repsDelta,
            setsDelta: nil,
            previousWeightKg: previousWeightKg
        )
    }

    static func direction(weightDelta: Double?, repsDelta: Int?, setsDelta: Int? = nil, previousWeightKg: Double? = nil) -> DeltaDirection {
        if let weightDelta, weightDelta > 0 {
            return positiveDirectionForWeightIncrease(repsDelta: repsDelta, setsDelta: setsDelta)
        }

        if let weightDelta, weightDelta < 0 {
            return negativeDirectionForWeightDecrease(
                weightDelta: weightDelta,
                repsDelta: repsDelta,
                setsDelta: setsDelta,
                previousWeightKg: previousWeightKg
            )
        }

        let hasPositiveVolume = (repsDelta ?? 0) > 0 || (setsDelta ?? 0) > 0
        let hasNegativeVolume = (repsDelta ?? 0) < 0 || (setsDelta ?? 0) < 0

        if hasPositiveVolume && hasNegativeVolume {
            return .neutral
        }

        if hasPositiveVolume {
            return isStrongPositiveVolumeChange(repsDelta: repsDelta, setsDelta: setsDelta) ? .strongIncrease : .increase
        }

        if hasNegativeVolume {
            return isStrongNegativeVolumeChange(repsDelta: repsDelta, setsDelta: setsDelta) ? .strongDecrease : .decrease
        }

        return .neutral
    }

    private static func positiveDirectionForWeightIncrease(repsDelta: Int?, setsDelta: Int?) -> DeltaDirection {
        if (repsDelta ?? 0) > 0 || (setsDelta ?? 0) > 0 {
            return .strongIncrease
        }

        return .increase
    }

    private static func negativeDirectionForWeightDecrease(
        weightDelta: Double,
        repsDelta: Int?,
        setsDelta: Int?,
        previousWeightKg: Double?
    ) -> DeltaDirection {
        if isSignificantWeightDrop(weightDelta: weightDelta, previousWeightKg: previousWeightKg) {
            return .strongDecrease
        }

        if (repsDelta ?? 0) < 0 || (setsDelta ?? 0) < 0 {
            return .strongDecrease
        }

        return .decrease
    }

    private static func isStrongPositiveVolumeChange(repsDelta: Int?, setsDelta: Int?) -> Bool {
        (repsDelta ?? 0) > 3 || (setsDelta ?? 0) > 1
    }

    private static func isStrongNegativeVolumeChange(repsDelta: Int?, setsDelta: Int?) -> Bool {
        (repsDelta ?? 0) < -3 || (setsDelta ?? 0) < -1
    }

    private static func isSignificantWeightDrop(weightDelta: Double, previousWeightKg: Double?) -> Bool {
        guard
            weightDelta < 0,
            let previousWeightKg,
            previousWeightKg > 0
        else {
            return false
        }

        return abs(weightDelta) / previousWeightKg > 0.10
    }

    var analyticsStatusText: String {
        switch self {
        case .strongIncrease:
            return Strings.Analytics.extraPositive
        case .increase:
            return Strings.Analytics.positive
        case .neutral:
            return Strings.Analytics.neutral
        case .decrease:
            return Strings.Analytics.negative
        case .strongDecrease:
            return Strings.Analytics.extraNegative
        }
    }

    var analyticsTintColor: Color {
        switch self {
        case .strongIncrease:
            return Color(hex: "#0B8F68")
        case .increase:
            return Color(hex: "#1D9E75")
        case .neutral:
            return Color.secondary
        case .decrease:
            return Color(hex: "#D84A49")
        case .strongDecrease:
            return Color(hex: "#B93332")
        }
    }

    var analyticsCardBackgroundColor: Color {
        switch self {
        case .strongIncrease:
            return Color(hex: "#D9EFE5")
        case .increase:
            return Color(hex: "#EAF7F0")
        case .neutral:
            return Color(uiColor: .systemBackground)
        case .decrease:
            return Color(hex: "#FCEEEE")
        case .strongDecrease:
            return Color(hex: "#F4DCDC")
        }
    }

    var analyticsCardBorderColor: Color {
        switch self {
        case .neutral:
            return Color.primary.opacity(0.08)
        default:
            return analyticsTintColor.opacity(0.18)
        }
    }
}

struct WorkoutDeltaView: View {
    @Environment(\.dismiss) private var dismiss

    let deltas: [ExerciseDelta]
    let onDone: (() -> Void)?

    init(deltas: [ExerciseDelta], onDone: (() -> Void)? = nil) {
        self.deltas = deltas
        self.onDone = onDone
    }

    init(comparisons: [ExerciseComparison], onDone: (() -> Void)? = nil) {
        self.init(
            deltas: comparisons.map(ExerciseDelta.init(comparison:)),
            onDone: onDone
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryStatsRow
                exerciseListCard

                if let insightMessage {
                    InsightBanner(message: insightMessage)
                }

                doneButton
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .background(Color.white.ignoresSafeArea())
        .navigationTitle("Bugün Ne Değişti?")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var summaryStatsRow: some View {
        HStack(spacing: 8) {
            SummaryMetricCard(
                label: "Egzersiz",
                value: "\(deltas.count)",
                backgroundColor: Color(uiColor: .secondarySystemGroupedBackground)
            )

            SummaryMetricCard(
                label: "İyileşme",
                value: "\(improvementCount)",
                backgroundColor: Color(hex: "#E1F5EE")
            )

            SummaryMetricCard(
                label: "Gerileme",
                value: "\(regressionCount)",
                backgroundColor: Color(hex: "#FCEBEB")
            )
        }
    }

    private var exerciseListCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(deltas.enumerated()), id: \.element.id) { index, delta in
                ExerciseDeltaRow(delta: delta)

                if index < deltas.count - 1 {
                    Divider()
                        .padding(.leading, 44)
                }
            }
        }
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 0.5)
        )
    }

    private var doneButton: some View {
        Button(action: handleDone) {
            Text("Bitti")
                .font(.system(size: 15, weight: .medium))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .foregroundStyle(Color(uiColor: .systemBackground))
                .background(Color.primary)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var improvementCount: Int {
        deltas.filter {
            DeltaDirection.direction(
                weightDelta: $0.weightDelta,
                repsDelta: $0.repsDelta,
                previousWeightKg: $0.previousWeightKg
            ).isPositive
        }.count
    }

    private var regressionCount: Int {
        deltas.filter {
            DeltaDirection.direction(
                weightDelta: $0.weightDelta,
                repsDelta: $0.repsDelta,
                previousWeightKg: $0.previousWeightKg
            ).isNegative
        }.count
    }

    private var insightMessage: String? {
        guard let regression = largestRegression else { return nil }
        return "\(regression.name)'te ciddi bir düşüş var. Toparlanma süreni ve ağırlıkları gözden geçirebilirsin."
    }

    private var largestRegression: ExerciseDelta? {
        deltas
            .filter {
                DeltaDirection.direction(
                    weightDelta: $0.weightDelta,
                    repsDelta: $0.repsDelta,
                    previousWeightKg: $0.previousWeightKg
                ) == .strongDecrease
            }
            .max { regressionScore(for: $0) < regressionScore(for: $1) }
    }

    private func regressionScore(for delta: ExerciseDelta) -> Double {
        let weightPenalty = abs(delta.weightDelta ?? 0)
        let repsPenalty = Double(abs(min(delta.repsDelta ?? 0, 0)))
        let significantWeightPenalty: Double

        if
            let weightDelta = delta.weightDelta,
            let previousWeightKg = delta.previousWeightKg,
            previousWeightKg > 0,
            weightDelta < 0,
            abs(weightDelta) / previousWeightKg > 0.10
        {
            significantWeightPenalty = 100
        } else {
            significantWeightPenalty = 0
        }

        return significantWeightPenalty + weightPenalty + repsPenalty
    }

    private func handleDone() {
        if let onDone {
            onDone()
        } else {
            dismiss()
        }
    }
}

private struct SummaryMetricCard: View {
    let label: String
    let value: String
    let backgroundColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

private struct InsightBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)
                .padding(.top, 1)

            Text(message)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        WorkoutDeltaView(
            deltas: [
                ExerciseDelta(name: "Bench Press", weightDelta: 2.5, repsDelta: 1),
                ExerciseDelta(name: "Incline Dumbbell Press", weightDelta: -2.0, repsDelta: -1),
                ExerciseDelta(name: "Shoulder Press", weightDelta: nil, repsDelta: nil),
                ExerciseDelta(name: "Lateral Raise", weightDelta: 0.5, repsDelta: nil)
            ]
        )
    }
}
