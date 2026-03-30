# fitnesstracker-data-lab

Bu plugin iskeleti, SwiftData tabanli test ve demo senaryolari icin deterministik veri laboratuvari kurmak amaciyla acildi.

Beklenen sorumluluklar:
- bos durum, seeded ornek veri ve regression veri setleri uretmek
- analytics haftalik/aylik sinir durumlarini hazirlamak
- duplicate exercise name ve normalization senaryolari kurmak
- UI test ve preview icin tekrar kullanilabilir fixture uretmek

Repo baglami:
- `FitnessTracker/Services/WorkoutStore.swift`
- `FitnessTracker/ViewModels/AnalyticsViewModel.swift`
- `FitnessTracker/Preview Content/PreviewData.swift`
- `FitnessTrackerTests/`

Ilk uygulama adimi:
- `.mcp.json` ile veri senaryolarini dis araclara acmak gerekirse MCP girisi eklemek
- `scripts/` altina seed/reset komutlari koymak
