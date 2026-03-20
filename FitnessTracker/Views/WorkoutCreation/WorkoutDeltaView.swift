import SwiftUI

struct ExerciseDelta: Identifiable, Hashable {
    let name: String
    let weightDelta: Double?
    let repsDelta: Int?

    var id: String {
        let weightComponent = weightDelta.map { String($0.bitPattern) } ?? "nil"
        let repsComponent = repsDelta.map(String.init) ?? "nil"
        return "\(name)|\(weightComponent)|\(repsComponent)"
    }

    init(name: String, weightDelta: Double?, repsDelta: Int?) {
        self.name = name
        self.weightDelta = weightDelta
        self.repsDelta = repsDelta
    }

    init(comparison: ExerciseComparison) {
        name = comparison.exerciseName

        if comparison.isNew {
            weightDelta = nil
            repsDelta = nil
        } else {
            weightDelta = comparison.weightDelta.flatMap { abs($0) > 0.0001 ? $0 : nil }
            repsDelta = comparison.repsDelta.flatMap { $0 != 0 ? $0 : nil }
        }
    }
}

enum DeltaDirection {
    case increase
    case decrease
    case neutral

    static func direction(for delta: Double?) -> DeltaDirection {
        guard let delta else { return .neutral }
        return delta > 0 ? .increase : delta < 0 ? .decrease : .neutral
    }

    static func direction(for delta: Int?) -> DeltaDirection {
        guard let delta else { return .neutral }
        return delta > 0 ? .increase : delta < 0 ? .decrease : .neutral
    }

    static func direction(weightDelta: Double?, repsDelta: Int?) -> DeltaDirection {
        let directions = [
            direction(for: weightDelta),
            direction(for: repsDelta)
        ].filter { $0 != .neutral }

        guard let firstDirection = directions.first else { return .neutral }
        guard directions.dropFirst().allSatisfy({ $0 == firstDirection }) else { return .neutral }
        return firstDirection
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
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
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
        deltas.filter { DeltaDirection.direction(weightDelta: $0.weightDelta, repsDelta: $0.repsDelta) == .increase }.count
    }

    private var regressionCount: Int {
        deltas.filter { DeltaDirection.direction(weightDelta: $0.weightDelta, repsDelta: $0.repsDelta) == .decrease }.count
    }

    private var insightMessage: String? {
        guard let regression = largestRegression else { return nil }
        return "\(regression.name)'te ciddi bir düşüş var. Toparlanma süreni ve ağırlıkları gözden geçirebilirsin."
    }

    private var largestRegression: ExerciseDelta? {
        deltas
            .filter { ($0.weightDelta ?? 0) < 0 }
            .max { abs($0.weightDelta ?? 0) < abs($1.weightDelta ?? 0) }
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
