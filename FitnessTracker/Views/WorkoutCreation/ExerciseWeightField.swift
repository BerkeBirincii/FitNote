import SwiftUI

struct ExerciseWeightField: View {
    @Binding var weight: Double
    let showError: Bool
    let shakeTrigger: Int
    let accessibilityIdentifier: String

    @State private var text: String
    @State private var shakeProgress: CGFloat = 0
    @FocusState private var isFocused: Bool

    init(weight: Binding<Double>, showError: Bool, shakeTrigger: Int, accessibilityIdentifier: String) {
        self._weight = weight
        self.showError = showError
        self.shakeTrigger = shakeTrigger
        self.accessibilityIdentifier = accessibilityIdentifier
        _text = State(initialValue: Self.displayText(for: weight.wrappedValue))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("0,0 kg", text: $text)
                .accessibilityIdentifier(accessibilityIdentifier)
                .keyboardType(.decimalPad)
                .focused($isFocused)
                .padding(12)
                .background(Color(uiColor: .secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.red.opacity(showError ? 1 : 0), lineWidth: showError ? 1.5 : 0)
                }
                .modifier(ShakeEffect(animatableData: shakeProgress))
                .animation(.easeInOut(duration: 0.18), value: showError)
                .onChange(of: text, initial: false) { _, newValue in
                    handleTextChange(newValue)
                }
                .onChange(of: isFocused, initial: false) { _, focused in
                    guard !focused else { return }
                    text = Self.displayText(for: weight)
                }
                .onChange(of: shakeTrigger, initial: false) { _, _ in
                    animateShake()
                }
                .onChange(of: weight, initial: false) { _, newValue in
                    guard !isFocused else { return }
                    let formatted = Self.displayText(for: newValue)
                    if text != formatted {
                        text = formatted
                    }
                }

            if showError {
                Text(Strings.Validation.weightZeroInline)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private func handleTextChange(_ newValue: String) {
        let sanitized = sanitize(newValue)
        if sanitized != newValue {
            text = sanitized
            return
        }

        guard !sanitized.isEmpty else {
            weight = 0
            return
        }

        guard let parsedWeight = FormatHelpers.parseWeight(sanitized) else { return }
        weight = parsedWeight
    }

    private func sanitize(_ input: String) -> String {
        let allowedCharacters = CharacterSet(charactersIn: "0123456789,.")
        let filtered = input.unicodeScalars.filter { allowedCharacters.contains($0) }

        var result = ""
        var hasSeparator = false
        for scalar in filtered {
            let character = Character(scalar)
            if character == "," || character == "." {
                guard !hasSeparator else { continue }
                hasSeparator = true
                result.append(",")
            } else {
                result.append(character)
            }
        }

        return result
    }

    private func animateShake() {
        shakeProgress = 0
        withAnimation(.easeInOut(duration: 0.35)) {
            shakeProgress = 1
        }
    }

    private static func displayText(for value: Double) -> String {
        guard value > 0 else { return "" }
        return FormatHelpers.decimalString(value)
    }
}

struct ExerciseCountField: View {
    @Binding var text: String
    let placeholder: String
    let showError: Bool
    let errorText: String
    let shakeTrigger: Int
    let accessibilityIdentifier: String

    @State private var shakeProgress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(placeholder, text: $text)
                .accessibilityIdentifier(accessibilityIdentifier)
                .keyboardType(.numberPad)
                .padding(12)
                .background(Color(uiColor: .secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.red.opacity(showError ? 1 : 0), lineWidth: showError ? 1.5 : 0)
                }
                .modifier(ShakeEffect(animatableData: shakeProgress))
                .animation(.easeInOut(duration: 0.18), value: showError)
                .onChange(of: text, initial: false) { _, newValue in
                    let sanitized = newValue.filter(\.isNumber)
                    guard sanitized != newValue else { return }
                    text = sanitized
                }
                .onChange(of: shakeTrigger, initial: false) { _, _ in
                    animateShake()
                }

            if showError {
                Text(errorText)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private func animateShake() {
        shakeProgress = 0
        withAnimation(.easeInOut(duration: 0.35)) {
            shakeProgress = 1
        }
    }
}

private struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 7
    var shakesPerUnit: CGFloat = 5
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amount * sin(animatableData * .pi * shakesPerUnit * 2)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}
