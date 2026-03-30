import SwiftUI

struct ExerciseDeltaRow: View {
    let delta: ExerciseDelta

    private var direction: DeltaDirection {
        DeltaDirection.direction(
            weightDelta: delta.weightDelta,
            repsDelta: delta.repsDelta,
            previousWeightKg: delta.previousWeightKg
        )
    }

    var body: some View {
        HStack(spacing: 12) {
            DeltaArrowIcon(direction: direction)

            Text(delta.name)
                .font(.body.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(2)

            Spacer(minLength: 12)

            trailingContent
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private var trailingContent: some View {
        if delta.weightDelta != nil || delta.repsDelta != nil {
            VStack(alignment: .trailing, spacing: 4) {
                if let weightDelta = delta.weightDelta {
                    Text(formattedWeightDelta(weightDelta))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(weightColor(for: weightDelta))
                }

                if let repsDelta = delta.repsDelta {
                    HStack(spacing: 4) {
                        Image(systemName: repsSymbolName(for: repsDelta))
                            .font(.caption.weight(.semibold))

                        Text(formattedRepsDelta(repsDelta))
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(repsColor(for: repsDelta))
                }
            }
            .multilineTextAlignment(.trailing)
        }
    }

    private func formattedWeightDelta(_ value: Double) -> String {
        let prefix = value > 0 ? "+" : ""
        return "\(prefix)\(FormatHelpers.decimalString(value)) kg"
    }

    private func formattedRepsDelta(_ value: Int) -> String {
        let prefix = value > 0 ? "+" : ""
        return "\(prefix)\(value) tekrar"
    }

    private func weightColor(for value: Double) -> Color {
        if value > 0 {
            return Color(hex: "#1D9E75")
        }

        if value < 0 {
            return Color(hex: "#A32D2D")
        }

        return .secondary
    }

    private func repsColor(for value: Int) -> Color {
        if value > 0 {
            return Color(hex: "#1D9E75")
        }

        if value < 0 {
            return Color(hex: "#A32D2D")
        }

        return .secondary
    }

    private func repsSymbolName(for value: Int) -> String {
        if value > 0 {
            return "chevron.up"
        }

        if value < 0 {
            return "chevron.down"
        }

        return "minus"
    }
}
