# FitnessTracker UI/UX Denetim Raporu

Tarih: 24 Mart 2026

## Kapsam

Bu rapor su kaynaklara dayanir:

- Uygulama brief'i: `/Users/birinciberke/Desktop/HealthApp-Uygulama-Anlatimi.pdf`
- Kod tabani incelemesi: `FitnessTracker/App`, `FitnessTracker/Views`, `FitnessTracker/ViewModels`, `FitnessTracker/Services`
- Tasarim referansi: [X postu](https://x.com/emanueledpt/status/2035402224260550921?s=20)
- Tasarim ilkeleri: [Designing delightful frontends with GPT-5.4](https://developers.openai.com/blog/designing-delightful-frontends-with-gpt-5-4)
- Mevcut konsept gorseli: `/Users/birinciberke/Desktop/Projects/HealthApp/design/home-modern-concept-full.png`
- Teknik dogrulama: `xcodebuild test -scheme FitnessTracker -project FitnessTracker.xcodeproj -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.0.1'`

## Dogrulanan Durum

- Unit test sonucu: `41/41` basarili.
- Ana akislar koddan net bicimde dogrulandi:
  - `Home -> Day Detail`
  - `Home/Create Tab -> Workout Creation`
  - `Workout Creation -> Preview -> Comparison`
  - `Home -> Templates`
  - `Analytics`
- Sinirlama:
  - Bu ortamda cihaz ustu tiklama ve manuel simulator etkileşimi yapamadigim icin UX degerlendirmesi kod, ekran mimarisi, test sonucu ve mevcut konsept ustunden yapildi.

## Kisa Hukum

Uygulamanin veri modeli ve temel akislari duzgun. Sorun mimariden cok sunum ve etkileşim katmaninda.

Bugunku haliyle uygulama:

- kayit alma tarafinda islevsel,
- ama fitness kullanicisinin "bugun ne yapacagim", "son seansa gore nasil gittim", "tek bakista neyi gormeliyim" sorularina yeterince hizli cevap vermiyor,
- ve gorsel sistem olarak hala fazla varsayilan SwiftUI dili kullaniyor.

Kisa puanlama:

- Bilgi mimarisi: `6.5/10`
- Antrenman kaydi ergonomisi: `7/10`
- Gorsel kimlik ve modernlik: `5.5/10`
- Fitness odakli karar destegi: `5/10`
- Genel release olgunlugu: `6.5/10`

## Guclu Taraflar

- `mod -> tur -> editor -> preview -> comparison` akisi anlasilir.
- Hata oldugunda ilk hatali satira scroll + shake davranisi iyi dusunulmus.
- Egzersiz isim onerileri dogru bir urun karari.
- Template mantigi Quick Add akisini dogru temellendiriyor.
- Save ve delete sonrasi `Home` ve `Analytics` yenileniyor.
- Unit test kapsami beklenenden iyi.

## Kritik Bulgular

### P0

1. Workout creation akisinda taslak korumasi yok.
Kullanici `Kapat` dediginde taslak sessizce kayboluyor. Fitness kayit uygulamasinda bu cok pahali bir hata hissi yaratir.

2. Analytics ekranindaki "Degisim" anlami yeterince guvenilir degil.
Mevcut gorunum onceki donemle kiyas hissi veriyor, ama hesaplama ayni donem icindeki ilk ve son kaydi temel aliyor. Bu, veri guvenini zedeler.

3. Create tab gercek bir tab degil, aksiyon tetikleyicisi.
Tab bar davranisi ile kullanici beklentisi uyusmuyor. Ustelik etiket halen Ingilizce `Create`.

### P1

1. Workout editor tarih baglamini gostermiyor.
Tarih state'te var, validation da var, ama kullanici ne tarihi goruyor ne degistirebiliyor.

2. Quick Add ilk kurulumda yeterince "quick" degil.
Sablon yoksa hareket isimleri geliyor ama agirlik/set/tekrar bos kaliyor. Kullanici hala ciddi manuel is yapiyor.

3. Home ekrani "Bugunku plan" hissi vermiyor.
Takvim ve son 5 kayit var, ama bugune dair acik yonlendirme, streak, bir sonraki workout ya da plan devamlıligi yok.

4. Comparison ekraninda baseline baglami eksik.
Kullanici artisi/azalisi goruyor ama "neye gore" gordugunu hemen anlamiyor.

5. Day detail edit moduna gecince baglam kayboluyor.
Tarih ve workout tipi ust ozeti siliniyor, ekranda neyin duzenlendigi daha zayif hissediliyor.

6. Template listesi fazla soyut.
Sadece egzersiz sayisi var. Bu ekran karar verdiren degil, sadece yonlendiren bir liste gibi kaliyor.

### P2

1. Takvimde workout var/yok ayrimi zayif.
Kucuk dumbbell ikonu ve hafif arka plan kalabalik aylarda yetersiz.

2. Analytics empty state cikissiz.
Kullaniciyi kayit olusturmaya geri goturen CTA yok.

3. Validation geri bildirimi ekranlar arasinda tutarsiz.
Template editor blur ile geri bildirim veriyor, workout editor daha gec tepki veriyor.

4. Gorsel sistem hala cok "varsayilan iOS uygulamasi" hissi veriyor.
Renk, tipografi ve yuzey hiyerarsisi daha niyetli hale getirilmeli.

## Ekran Bazli Degerlendirme

### Home

Su anki Home islevsel ama merkezi urun vaadini tasimiyor. Takvim + son kayitlar mantikli, fakat fitness uygulamasinda ana ekranin once "bugun", sonra "gecmis" konusmasi gerekir.

Eksikler:

- bugunku hedef yok,
- streak yok,
- son seansla bag yok,
- create davranisi tab bar icinde yeterince acik degil,
- gecmis kayitlar sadece 5 oge ile sinirli.

### Workout Creation

Bu alan urunun en saglam bolumu. Ozellikle editor state ve validation mantigi iyi. Buna ragmen hizli loglama hissi eksik.

Eksikler:

- gorunur tarih yok,
- taslak koruma yok,
- satir bazinda onceki performans referansi yok,
- preview fazla duz yapiyor,
- mixed outcome'lar compare ekraninda iyi anlatilmiyor.

### Comparison

Ekran "guzel bir bitis" gibi davranıyor ama "antrenman koçu" gibi davranmiyor.

Eksikler:

- once/sonra degerleri net degil,
- hangi tarihle kiyaslandigi yok,
- neutral yorumu bazen gercek hikayeyi gizliyor,
- kullaniciya sonraki aksiyonu daha net soylemiyor.

### Analytics

En zayif bolum burasi. Veri var ama hikaye zayif.

Eksikler:

- ust seviye KPI yok,
- trend hissi zayif,
- chip bazli degisim bilgisi fazla metin-ağırlıklı,
- ekran fitness kararlarini hizlandirmiyor,
- "bu hafta ne oldu" tek bakista net degil.

### Templates

Islevsel ama urun degeri gozle gorulur degil. Quick Add ile olan sebep-sonuc iliskisi daha belirgin hale gelmeli.

Eksikler:

- template preview yok,
- default set/rep bilgisi yok,
- son guncellenme bilgisi yok,
- unsaved changes guard yok.

## Gorsel Sistem Degerlendirmesi

X postu ve OpenAI makalesindeki uygulama ilkeleri bu urun icin dogru bir yon veriyor:

- sakin yuzey hiyerarsisi,
- guclu tipografi,
- az renk,
- karti sadece etkileşim oldugu yerde kullanma,
- yogun ama hizli taranabilen bilgi.

Mevcut uygulama bu hedefe kismen yakin ama halen su zayifliklara sahip:

- fazla sistem arka planina yaslaniyor,
- tipografik kontrast dusuk,
- accent kullanimi urun ritmi kurmuyor,
- sayfalar bir "narrative" yerine ard arda listelenmis bolumler gibi.

## Onerilen Gorsel Yon

### Visual Thesis

Calm athletic coach.
Uygulama premium ama agresif olmayan, net ama fazla gamer olmayan, spor salonunda hizli kullanima uygun bir his vermeli.

### Typographic Direction

- Govde metni: `SF Pro Text`
- Display ve buyuk sayisal alanlar: `Sora` veya `Instrument Sans`
- En fazla 2 typeface
- Buyuk headline yerine daha guclu numeric ve sectional hierarchy

### Color Direction

- Tek vurgu rengi: elektrik cyan / teal
- Ana yuzey: sicak kirik beyaz veya hafif sis grisi
- Ikinci yuzey: yumusak slate / graphitic ton
- Yesil ve kirmizi sadece performans anlami icin kullanilmali

### Motion Direction

Sadece 3 anlamli hareket:

- Home hero ve bugunku plan karti icin giris fade + slight rise
- Takvim gun seciminde net state transition
- Save -> comparison gecisinde daha amacli bir continuation hissi

## Font ve Tema Onerisi

Bu urun icin en iyi denge:

- Native okunurluk icin `SF Pro Text`
- Guncel, atletik ve premium his icin `Sora SemiBold` veya `Instrument Sans Semibold`

Kacınılmasi gerekenler:

- her yerde system default agirliklar,
- birden fazla accent color,
- kalin border'larla bolunmus dashboard-kart mozayigi,
- asiri gradient ve "AI slop" hissi.

## Onerilen Yol Haritasi

### Faz 1

- Create davranisini yeniden tanimla.
- Workout creation icin discard confirmation veya autosave ekle.
- Analytics "Degisim" semantigini duzelt.

### Faz 2

- Home'u "Bugunku plan" merkezli yeniden hiyerarsilestir.
- Calendar state'lerini guclendir.
- Son kayitlar icin daha net secondary navigation sagla.

### Faz 3

- Workout editor'e tarih ve onceki performans referansi ekle.
- Preview ekranini daha faydali hale getir.
- Comparison ekranina baseline baglami ekle.

### Faz 4

- Analytics icin KPI-first ust blok ekle.
- Workout type kartlarini daha hizli taranabilir yap.
- Empty state'lere CTA ekle.

### Faz 5

- Template preview ve metadata ekle.
- Tipografi ve renk sistemini ortak token'lara tası.
- Micro-motion ve polish adimlarini tamamla.

## Manuel UX Testi Icin Not

Kod ve testler temiz, fakat cihaz ustunde su noktalar ayrica denenmeli:

- create tab davranisi ilk kullanimda anlasiliyor mu,
- validation scroll ve shake hissi dogru mu,
- toast suresi yeterli mi,
- medium detent detail yeterince okunur mu,
- save/delete sonrasi veri tazelenmesi ekranda guven veriyor mu.

## Sonuc

Bu uygulama "calisiyor" seviyesini gecmis, ama "kullanicinin tekrar tekrar acmak isteyecegi bir fitness urunu" seviyesine henuz gelmemis.

En buyuk firsat, veri katmanini degistirmeden urunun yuzunu ve bilgi hiyerarsisini yeniden kurmak. Teknik temel buna izin veriyor. En hizli getiriyi su uc is verir:

1. Create ve draft kaybi problemini cozmek
2. Home'u bugun-merkezli hale getirmek
3. Analytics ve comparison'i daha guvenilir, daha koçvari yapmak
