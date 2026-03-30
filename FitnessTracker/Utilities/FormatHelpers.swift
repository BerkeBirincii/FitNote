import Foundation

enum FormatHelpers {
    private static func formatter(maximumFractionDigits: Int = 1) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maximumFractionDigits
        return formatter
    }

    static func parseWeight(_ input: String) -> Double? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    static func parsePositiveInt(_ input: String) -> Int? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        guard let value = Int(trimmed), value > 0 else { return nil }
        return value
    }

    static func decimalString(_ value: Double) -> String {
        formatter().string(from: NSNumber(value: value)) ?? "\(value)"
    }

    static func kilogramText(_ value: Double) -> String {
        "\(decimalString(value)) kg"
    }

    static func signedKilogramText(_ value: Double) -> String {
        let prefix = value > 0 ? "+" : ""
        return "\(prefix)\(decimalString(value)) kg"
    }

    static func signedRepsText(_ value: Int) -> String {
        let prefix = value > 0 ? "+" : ""
        return "\(prefix)\(value) tekrar"
    }

    static func signedSetsText(_ value: Int) -> String {
        let prefix = value > 0 ? "+" : ""
        return "\(prefix)\(value) set"
    }

    static func setRepPattern(sets: Int, reps: Int) -> String {
        "\(sets) x \(reps)"
    }

    static func exerciseSummary(sets: Int, reps: Int, weightKg: Double) -> String {
        "\(setRepPattern(sets: sets, reps: reps)) • \(kilogramText(weightKg))"
    }
}

extension Sequence where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
