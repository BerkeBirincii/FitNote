import SwiftUI

struct DeltaArrowIcon: View {
    let direction: DeltaDirection

    var body: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)

            Image(systemName: symbolName)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(symbolColor)
        }
        .frame(width: 18, height: 18)
        .accessibilityHidden(true)
    }

    private var backgroundColor: Color {
        switch direction {
        case .increase:
            return Color(hex: "#E1F5EE")
        case .decrease:
            return Color(hex: "#FCEBEB")
        case .neutral:
            return Color(uiColor: .secondarySystemFill)
        }
    }

    private var symbolColor: Color {
        switch direction {
        case .increase:
            return Color(hex: "#1D9E75")
        case .decrease:
            return Color(hex: "#E24B4A")
        case .neutral:
            return .secondary
        }
    }

    private var symbolName: String {
        switch direction {
        case .increase:
            return "chevron.up"
        case .decrease:
            return "chevron.down"
        case .neutral:
            return "minus"
        }
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let red: UInt64
        let green: UInt64
        let blue: UInt64
        let alpha: UInt64

        switch cleaned.count {
        case 6:
            red = (value >> 16) & 0xFF
            green = (value >> 8) & 0xFF
            blue = value & 0xFF
            alpha = 0xFF
        case 8:
            red = (value >> 24) & 0xFF
            green = (value >> 16) & 0xFF
            blue = (value >> 8) & 0xFF
            alpha = value & 0xFF
        default:
            red = 0
            green = 0
            blue = 0
            alpha = 0xFF
        }

        self.init(
            uiColor: UIColor(
                red: CGFloat(red) / 255,
                green: CGFloat(green) / 255,
                blue: CGFloat(blue) / 255,
                alpha: CGFloat(alpha) / 255
            )
        )
    }
}
