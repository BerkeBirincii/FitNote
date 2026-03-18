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
}
