import SwiftUI

struct WorkoutTypeSelectionView: View {
    let onSelected: (WorkoutType) -> Void

    @State private var selected: WorkoutType?

    private let groups: [(type: WorkoutType, muscles: [String], side: String)] = [
        (.push, ["chest", "triceps", "deltoids"], "front"),
        (.pull, ["upper-back", "trapezius"], "back"),
        (.legs, ["quadriceps"], "front"),
        (.chest, ["chest"], "front"),
        (.back, ["upper-back", "trapezius", "lower-back"], "back"),
        (.shoulders, ["deltoids"], "front"),
        (.arms, ["biceps"], "front"),
        (.abs, ["abs", "obliques"], "front"),
    ]

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(Strings.WorkoutCreation.chooseType)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal)

                Text(Strings.WorkoutCreation.chooseTypeSubtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)

                Text(Strings.WorkoutCreation.typeLockHint)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(groups, id: \.type) { group in
                        WorkoutTypeCard(
                            title: group.type.rawValue,
                            muscles: group.muscles,
                            side: group.side,
                            isSelected: selected == group.type
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 16))
                        .onTapGesture {
                            selected = group.type
                            onSelected(group.type)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.top)
        }
        .background(Color(.systemBackground))
    }
}

#Preview {
    NavigationStack {
        WorkoutTypeSelectionView(onSelected: { _ in })
    }
}
