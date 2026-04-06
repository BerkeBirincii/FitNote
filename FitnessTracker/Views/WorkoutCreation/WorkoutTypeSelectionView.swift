import SwiftUI

struct WorkoutTypeSelectionView: View {
    let onSelected: (WorkoutType) -> Void

    @State private var selected: WorkoutType?
    private let groups = WorkoutType.allCases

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
                    ForEach(groups) { group in
                        Button {
                            selected = group
                            onSelected(group)
                        } label: {
                            WorkoutTypeCard(
                                type: group,
                                isSelected: selected == group
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("creation.type.\(group.automationID)")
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
