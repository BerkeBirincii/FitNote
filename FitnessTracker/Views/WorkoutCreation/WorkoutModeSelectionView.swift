import SwiftUI

struct WorkoutModeSelectionView: View {
    let onModeSelected: (WorkoutMode) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(Strings.WorkoutCreation.chooseMode)
                        .font(.title3.weight(.semibold))
                    Text(Strings.WorkoutCreation.chooseModeHint)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                ForEach(WorkoutMode.allCases) { mode in
                    Button {
                        onModeSelected(mode)
                    } label: {
                        WorkoutModeCard(mode: mode)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .navigationTitle(Strings.WorkoutCreation.newWorkout)
    }
}

private struct WorkoutModeCard: View {
    let mode: WorkoutMode

    private var isEmphasized: Bool {
        mode == .quickAdd
    }

    private var symbolName: String {
        switch mode {
        case .quickAdd:
            return "bolt.fill"
        case .manualAdd:
            return "square.grid.2x2.fill"
        }
    }

    private var backgroundColor: Color {
        isEmphasized ? Color.accentColor.opacity(0.10) : Color(uiColor: .secondarySystemBackground)
    }

    private var borderColor: Color {
        isEmphasized ? Color.accentColor.opacity(0.24) : Color(uiColor: .separator).opacity(0.16)
    }

    private var iconBackgroundColor: Color {
        isEmphasized ? Color.accentColor.opacity(0.16) : Color(uiColor: .tertiarySystemFill)
    }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbolName)
                .font(.title3.weight(.semibold))
                .foregroundStyle(isEmphasized ? Color.accentColor : .primary)
                .frame(width: 42, height: 42)
                .background(iconBackgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(mode.title)
                    .font(.headline)

                Text(mode.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(backgroundColor)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(borderColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        WorkoutModeSelectionView(onModeSelected: { _ in })
    }
}
