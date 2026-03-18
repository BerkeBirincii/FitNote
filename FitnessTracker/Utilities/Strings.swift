import Foundation

enum Strings {
    enum Tabs {
        static let home = "Ana Sayfa"
        static let analytics = "Analizler"
    }

    enum General {
        static let appName = "FitnessTracker"
        static let errorTitle = "Hata"
        static let done = "Bitti"
        static let cancel = "İptal"
        static let delete = "Sil"
        static let edit = "Düzenle"
        static let save = "Kaydet"
        static let close = "Kapat"
        static let add = "Ekle"
        static let resetToDefault = "Varsayılana Sıfırla"
        static let templateEditor = "Şablonları Düzenle"
        static let saveChanges = "Değişiklikleri Kaydet"
        static let saveWorkout = "Antrenmanı Kaydet"
        static let preview = "Önizleme"
        static let addExercise = "Hareket Ekle"
        static let customWorkout = "Özel Antrenman"
        static let reorder = "Sırala"

        static func sessionCount(_ count: Int) -> String {
            "\(count) oturum"
        }
    }

    enum Home {
        static let title = "Ana Sayfa"
        static let recentWorkouts = "Son Antrenmanlar"
        static let noWorkoutsTitle = "Henüz antrenman yok"
        static let noWorkoutsMessage = "Alt bardaki + ikonuna dokunarak ilk antrenmanını kaydet."
        static let startTodayWorkout = "Bugünkü antrenmanı başlat"
        static let openTemplates = "Şablonları Düzenle"

        static func exerciseCount(_ count: Int) -> String {
            "\(count) hareket"
        }
    }

    enum WorkoutCreation {
        static let newWorkout = "Yeni Antrenman"
        static let quickAdd = "Hızlı Ekle"
        static let manualAdd = "Manuel Ekle"
        static let quickAddSubtitle = "Şablonla daha hızlı başla"
        static let manualAddSubtitle = "Boş planla kendin oluştur"
        static let chooseMode = "Başlangıç şeklini seç"
        static let chooseModeHint = "Kaydetmeden önce tüm antrenmanı önizlemede kontrol edebileceksin."
        static let chooseType = "Antrenman türü seç"
        static let chooseTypeSubtitle = "Her iki mod için de bir tür seçmelisin."
        static let typeLockHint = "Seçtiğin tür, bu düzenleme oturumu boyunca sabit kalır."
        static let editDraft = "Düzenle"
        static let detailTitle = "Antrenman Detayı"
        static let previewTitle = "Önizleme"
        static let progressTitle = "Gelişimin"
        static let previewSectionTitle = "Kaydedilecek Özet"
        static let detailExercisesTitle = "Hareketler"
        static let selectDate = "Tarih"
        static let exerciseName = "Hareket"
        static let weight = "Ağırlık"
        static let sets = "Set"
        static let reps = "Tekrar"
        static let addExercise = "Hareket Ekle"
        static let deleteWorkout = "Antrenmanı Sil"
        static let deleteWorkoutConfirmationTitle = "Antrenmanı silmek istiyor musun?"
        static let deleteWorkoutConfirmationMessage = "Bu işlem geri alınamaz."
        static let changeSaved = "Antrenman güncellendi."
        static let firstSessionTitle = "İlk Kayıt"
        static let firstSessionMessage = "İlk karşılaştırma burada görünecek."
        static let saveTemplate = "Şablonu Kaydet"
        static let noExercisesPreview = "Henüz hareket yok."
        static let loadedSavedTemplate = "Kaydedilmiş şablon yüklendi."
    }

    enum Validation {
        static let exerciseNameRequired = "Hareket adı zorunludur."
        static let weightNonNegative = "Ağırlık 0 veya daha büyük olmalıdır."
        static let setsMinimum = "Set sayısı en az 1 olmalıdır."
        static let repsMinimum = "Tekrar sayısı en az 1 olmalıdır."
        static let weightZeroNotAllowed = "Ağırlık 0 girilemez. Lütfen geçerli bir değer girin."
        static let weightZeroInline = "Ağırlık 0 olamaz!"
        static let setsZeroInline = "Set sayısı 0 olamaz!"
        static let repsZeroInline = "Tekrar sayısı 0 olamaz!"
        static let setOrRepZeroNotAllowed = "Set veya tekrar sayısı 0 girilemez. Lütfen geçerli bir değer girin."
        static let atLeastOneExercise = "En az bir hareket ekleyin."
        static let duplicateWorkoutDate = "Seçilen tarih için başka bir antrenman mevcut!"
        static let futureDate = "Gelecek tarih seçilemez."
    }

    enum Analytics {
        static let title = "Analizler"
        static let weekly = "Haftalık"
        static let monthly = "Aylık"
        static let weeklyRangeTitle = "Haftalık dönem"
        static let monthlyRangeTitle = "Aylık dönem"
        static let weeklySubtitle = "Pazartesi - Pazar"
        static let monthlySubtitle = "Aylık özet"
        static let emptyTitle = "Gösterilecek veri yok"
        static let emptyMessage = "Analizleri görmek için antrenman kaydet."
        static let periodEmptyTitle = "Bu dönemde veri yok"
        static let periodEmptyMessage = "Seçili dönemde kayıtlı antrenman bulunmuyor."
        static let averageWeight = "Ort. ağırlık"
        static let averagePattern = "Ort. set x tekrar"
        static let maxWeight = "Maksimum"
        static let sessionCount = "Oturum"
        static let change = "Değişim"
    }

    enum Templates {
        static let title = "Şablonlar"
        static let selectType = "Şablon türü seç"
        static let emptyMessage = "Bu şablonda henüz hareket yok."
        static let quickAddUsesCurrentTemplate = "Hızlı Ekle bu şablonu kullanır."
        static let quickAddUsesAllTemplates = "Hızlı Ekle her zaman bu şablonları kullanır."
        static let unsavedChanges = "Kaydedilmemiş değişiklikler var."
        static let saving = "Şablon kaydediliyor..."
        static let saveSuccess = "Şablon kaydedildi."
        static let resetSuccess = "Şablon varsayılana döndürüldü."

        static func exerciseCount(_ count: Int) -> String {
            "\(count) hareket"
        }
    }

    enum Comparison {
        static let firstEntry = "İlk kez kaydedildi."
        static let samePerformance = "Aynı performans korundu."
    }
}
