import SwiftUI

struct WorkoutTypeCard: View {
    let type: WorkoutType
    var isSelected: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            MuscleIconView(muscles: type.illustrationMuscles, side: type.illustrationSide)
                .frame(width: 70, height: 94)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(type.rawValue)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .background(isSelected ? Color.accentColor.opacity(0.12) : Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.06), lineWidth: isSelected ? 1.5 : 1)
        )
    }
}
