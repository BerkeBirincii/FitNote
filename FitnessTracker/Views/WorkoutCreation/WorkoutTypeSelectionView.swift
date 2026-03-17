import SwiftUI

struct WorkoutTypeSelectionView: View {
    let onSelected: (WorkoutType) -> Void

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(Strings.WorkoutCreation.chooseTypeSubtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)

                Text(Strings.WorkoutCreation.typeLockHint)
                    .font(.callout)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(WorkoutType.allCases) { type in
                        Button {
                            onSelected(type)
                        } label: {
                            VStack(spacing: 12) {
                                Image(systemName: type.iconName)
                                    .font(.system(size: 28, weight: .semibold))
                                    .foregroundStyle(Color.accentColor)
                                Text(type.rawValue)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                            }
                            .frame(maxWidth: .infinity, minHeight: 132)
                            .background(Color(uiColor: .secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .navigationTitle(Strings.WorkoutCreation.chooseType)
    }
}

#Preview {
    NavigationStack {
        WorkoutTypeSelectionView(onSelected: { _ in })
    }
}
