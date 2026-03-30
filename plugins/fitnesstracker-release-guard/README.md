# fitnesstracker-release-guard

Bu plugin iskeleti, release veya PR oncesi temel kalite kapilarini tek akista calistirmak icin acildi.

Beklenen sorumluluklar:
- `xcodegen generate` calistirmak
- unit test ve UI smoke testlerini tetiklemek
- test/screenshot artefaktlarini toplamak
- sonuc ozetini tek raporda sunmak

Repo baglami:
- `project.yml`
- `scripts/run_ux_smoke.sh`
- `FitnessTrackerUITests/`
- `FitnessTrackerTests/`

Ilk uygulama adimi:
- `scripts/` altina release kontrol akisini yurutcek giris scripti eklemek
- `skills/` altina bu akisi Codex icin kullanan bir skill tanimlamak
