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

extension WorkoutType {
    var automationID: String {
        switch self {
        case .push:
            "push"
        case .pull:
            "pull"
        case .legs:
            "legs"
        case .chest:
            "chest"
        case .back:
            "back"
        case .shoulders:
            "shoulders"
        case .arms:
            "arms"
        case .abs:
            "abs"
        }
    }

    var illustrationMuscles: [String] {
        switch self {
        case .push:
            ["chest", "triceps", "deltoids"]
        case .pull:
            ["upper-back", "trapezius"]
        case .legs:
            ["quadriceps"]
        case .chest:
            ["chest"]
        case .back:
            ["upper-back", "trapezius", "lower-back"]
        case .shoulders:
            ["deltoids"]
        case .arms:
            ["biceps"]
        case .abs:
            ["abs", "obliques"]
        }
    }

    var illustrationSide: String {
        switch self {
        case .pull, .back:
            "back"
        default:
            "front"
        }
    }

    var illustrationSummary: String {
        switch self {
        case .push:
            "İtiş zincirindeki ana kasları hızlıca görüp hareketlerini buna göre düzenle."
        case .pull:
            "Çekiş gününün sırt ve trapez odağını tek bakışta netleştir."
        case .legs:
            "Bacak gününde ön bacak vurgu alanını belirgin biçimde takip et."
        case .chest:
            "Göğüs odaklı hareketlerde vurgulanan alanı seçmeden önce hızlıca kontrol et."
        case .back:
            "Sırt genişliği ve kalınlığına çalışan bölgeleri arka görünümde netleştir."
        case .shoulders:
            "Omuz çalışırken yükün gideceği deltoid bölgesini ekranda açıkça gör."
        case .arms:
            "Kol gününde biceps odağını görsel olarak ayırt edip hareket ekle."
        case .abs:
            "Karın ve oblik hattını görüp core odaklı hareketlerini daha net sırala."
        }
    }

    var illustrationTargetLine: String {
        switch self {
        case .push:
            "Göğüs • Triceps • Ön omuz"
        case .pull:
            "Üst sırt • Trapez"
        case .legs:
            "Quadriceps • Ön bacak"
        case .chest:
            "Göğüs • Pectoralis"
        case .back:
            "Üst sırt • Alt sırt • Trapez"
        case .shoulders:
            "Deltoid • Omuz hattı"
        case .arms:
            "Biceps • Kol odağı"
        case .abs:
            "Karın • Oblikler"
        }
    }

    var illustrationPerspectiveLabel: String {
        illustrationSide == "back" ? "Arka görünüm" : "Ön görünüm"
    }
}
