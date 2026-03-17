import Foundation

enum WorkoutType: String, Codable, CaseIterable, Identifiable {
    case push = "İtiş"
    case pull = "Çekiş"
    case legs = "Bacak"
    case chest = "Göğüs"
    case back = "Sırt"
    case shoulders = "Omuz"
    case arms = "Kol"
    case abs = "Karın"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .push: "arrow.up.forward"
        case .pull: "arrow.down.backward"
        case .legs: "figure.walk"
        case .chest: "heart.fill"
        case .back: "figure.cooldown"
        case .shoulders: "figure.arms.open"
        case .arms: "dumbbell"
        case .abs: "bolt.fill"
        }
    }
}
