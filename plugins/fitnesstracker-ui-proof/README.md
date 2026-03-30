# fitnesstracker-ui-proof

Bu plugin, FitnessTracker icin yaptigin UI degisikliklerinde once ve sonra ekran goruntusu alip bunlari chat'te gostermeyi kolaylastirir.

Sagladigi parcilar:
- `skills/ui-proof-capture/SKILL.md`: Codex'in UI degisikligi oncesi ve sonrasi capture akisini izlemesi icin rehber
- `scripts/capture_ui_state.sh`: belirli bir senaryonun `before` ve `after` screenshot'ini alir
- `hooks.json` + `scripts/ui_proof_hook.sh`: aktif bir baseline varsa, duzenleme sonrasi `after` capture'i unutma diye hatirlatir

Desteklenen senaryolar:
- `home`
- `templates`
- `analytics`
- `creation-mode`
- `workout-editor`

Ornek kullanim:

```bash
./plugins/fitnesstracker-ui-proof/scripts/capture_ui_state.sh before home
# UI degisikligini yap
./plugins/fitnesstracker-ui-proof/scripts/capture_ui_state.sh after home
```

Artefact konumu:
- `.codex-artifacts/ui-proof/<run-id>/<scenario>/before.png`
- `.codex-artifacts/ui-proof/<run-id>/<scenario>/after.png`
- `.codex-artifacts/ui-proof/<run-id>/<scenario>/chat-snippet.md`

Notlar:
- Script varsa otomatik `xcodegen generate` calistirir; bu repo `project.yml` kaynakli oldugu icin stale `xcodeproj` durumlarini temizler.
- Screenshot export'u `xcrun xcresulttool export attachments` ile yapilir.
- Yeni bir ekran gerekiyorsa `FitnessTrackerUITests/FitnessTrackerUITests.swift` icindeki `CaptureScenario` enum'una ekleme yap.
