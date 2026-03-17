import SwiftUI

struct WorkoutModeSelectionView: View {
    let date: Date
    let onModeSelected: (WorkoutMode) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Strings.WorkoutCreation.newWorkout)
                        .font(.title2.weight(.bold))
                    Text(DateHelpers.shortDate(date))
                        .foregroundStyle(.secondary)
                    Text(Strings.WorkoutCreation.chooseMode)
                        .font(.body)
                    Text(Strings.WorkoutCreation.chooseModeHint)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                ForEach(WorkoutMode.allCases) { mode in
                    Button {
                        onModeSelected(mode)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(mode.title)
                                .font(.headline)
                            Text(mode.subtitle)
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .navigationTitle(Strings.WorkoutCreation.newWorkout)
    }
}

#Preview {
    NavigationStack {
        WorkoutModeSelectionView(date: Date(), onModeSelected: { _ in })
    }
}
