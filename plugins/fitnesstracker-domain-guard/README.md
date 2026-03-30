# fitnesstracker-domain-guard

Bu plugin iskeleti, workout domain kurallarini bozan degisiklikleri erken yakalamak icin acildi.

Beklenen sorumluluklar:
- `workoutType` round-trip ve veri modeli tutarliligini kontrol etmek
- numeric parsing ve validation davranisini korumak
- analytics delta semantigini denetlemek
- tarih normalization ve stable identity kurallarini test etmek

Repo baglami:
- `review_summary.md`
- `FitnessTracker/Services/WorkoutStore.swift`
- `FitnessTracker/ViewModels/AnalyticsViewModel.swift`
- `FitnessTracker/Models/`
- `FitnessTrackerTests/`

Ilk uygulama adimi:
- `skills/` altina domain invariant checklist'i eklemek
- `scripts/` altina hedefli regression test komutlari koymak
