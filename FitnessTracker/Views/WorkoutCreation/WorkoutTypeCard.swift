import SwiftUI

struct WorkoutTypeCard: View {
    let title: String
    let muscles: [String]
    let side: String
    var isSelected: Bool = false

    var body: some View {
        VStack(spacing: 6) {
            MuscleIconView(muscles: muscles, side: side)
                .frame(width: 70, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .background(isSelected ? Color.blue.opacity(0.12) : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
    }
}
