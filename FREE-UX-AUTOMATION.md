# Free UX Automation

Bu repo icin ucretsiz UX otomasyon hatti kuruldu:

- Native iOS UI smoke testleri: `XCUITest`
- Deterministik launch modu: `UITEST_MODE`
- Temiz veriyle baslatma: `UITEST_RESET_DATA`
- Istenirse sample veri seed etme altyapisi: `UITEST_SEED_SAMPLE_DATA`

## Ne saglar

- Ana ekran bos state kontrolu
- Template ekranina gecis kontrolu
- Create flow acilisi
- Mod secimi ve tur secimi kontrolu
- Analytics ekran acilisi ve filtre kabugu kontrolu
- Test attachment olarak ekran goruntusu

## Calistirma

```bash
./scripts/run_ux_smoke.sh
```

Opsiyonel simulator secimi:

```bash
IOS_SIM_DEVICE="iPhone 17 Pro Max" IOS_SIM_OS="26.0.1" ./scripts/run_ux_smoke.sh
```

## Not

Bu, resmi OpenAI `computer-use` ozelligi degildir. Tamamen yerel ve ucretsiz bir otomasyon yoludur.

Resmi OpenAI `computer-use` araci API tarafinda ucretlidir ve ucretsiz tier icin desteklenmez. Bu repo icindeki cozum, ayni ihtiyacin yerel test otomasyonu ile karsilanmasi icin hazirlandi.
