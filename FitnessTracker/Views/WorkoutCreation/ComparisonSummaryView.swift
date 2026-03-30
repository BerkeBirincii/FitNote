import SwiftUI

struct ComparisonSummaryView: View {
    let comparisons: [ExerciseComparison]
    let onDone: () -> Void

    var body: some View {
        List {
            if !comparisons.isEmpty && comparisons.allSatisfy(\.isNew) {
                Section {
                    EmptyStateView(
                        icon: "star",
                        title: Strings.WorkoutCreation.firstSessionTitle,
                        message: Strings.WorkoutCreation.firstSessionMessage
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }

            Section {
                ForEach(comparisons) { comparison in
                    Text(comparison.summaryText)
                        .font(.body)
                }
            }

            Section {
                Button(Strings.General.done, action: onDone)
                    .buttonStyle(.borderedProminent)
            }
        }
        .scrollContentBackground(.hidden)
        .background {
            Color.white.ignoresSafeArea()
        }
        .navigationTitle(Strings.WorkoutCreation.progressTitle)
    }
}
