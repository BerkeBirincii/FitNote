import SwiftUI

struct ExerciseNameTextField: View {
    let title: String
    @Binding var text: String
    let suggestions: [String]
    let onSuggestionSelected: (String) -> Void
    let onCommit: () -> Void
    let accessibilityIdentifier: String

    @FocusState private var isFocused: Bool

    var body: some View {
        let uniqueSuggestions = deduplicatedSuggestions

        TextField(title, text: $text)
            .accessibilityIdentifier(accessibilityIdentifier)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .focused($isFocused)
            .submitLabel(.next)
            .onSubmit(onCommit)
            .padding(12)
            .background(Color(uiColor: .secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            if isFocused && !uniqueSuggestions.isEmpty && text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(uniqueSuggestions, id: \.self) { suggestion in
                        Button {
                            text = suggestion
                            onSuggestionSelected(suggestion)
                            isFocused = false
                        } label: {
                            Text(suggestion)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.plain)

                        if suggestion != uniqueSuggestions.last {
                            Divider()
                        }
                    }
                }
                .background(Color(uiColor: .systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
                .offset(y: 56)
                .zIndex(10)
            }
        }
        .zIndex(isFocused ? 1 : 0)
    }

    private var deduplicatedSuggestions: [String] {
        var seen = Set<String>()
        return suggestions.filter { seen.insert($0).inserted }
    }
}
