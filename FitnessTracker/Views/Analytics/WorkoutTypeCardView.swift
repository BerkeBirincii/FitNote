import SwiftUI

struct WorkoutTypeCardView: View {
    let card: WorkoutTypeAnalyticsCard

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                TagBadgeView(text: card.workoutType.rawValue, group: card.workoutType)
                Spacer()
                Text(Strings.General.sessionCount(card.sessionCount))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(Capsule())
            }

            ForEach(card.exercises) { stat in
                ExerciseStatRowView(stat: stat)
            }
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct AllTimeWorkoutTypeCardView: View {
    let card: AllTimeWorkoutAnalyticsCard

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                TagBadgeView(text: card.workoutType.rawValue, group: card.workoutType)
                Spacer()
                Text(Strings.General.sessionCount(card.sessionCount))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(Capsule())
            }

            ForEach(card.exercises) { stat in
                AllTimeExerciseStatRowView(stat: stat)
            }
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
