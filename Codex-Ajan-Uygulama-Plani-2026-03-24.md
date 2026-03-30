# FitnessTracker Codex Ajan Uygulama Plani

Bu dosya, baska bir Codex ajanina dogrudan verilebilecek sekilde hazirlandi.

## Gorev Tanimi

FitnessTracker iOS uygulamasinin UI ve UX kalitesini, veri modelini bozmadan ve mevcut unit test kapsamini koruyarak iyilestir.

Hedef:

- urunu daha modern ve daha fitness-odakli hissettirmek,
- ana akislari daha acik hale getirmek,
- bilgi hiyerarsisini guclendirmek,
- veri kaybi ve semantik belirsizlik risklerini azaltmak.

## Sabit Kisitlar

- SwiftUI tabanli yapıyı koru.
- SwiftData modelini gereksiz yere bozma.
- Mevcut unit testleri koru veya gerekirse guncelle, ama davranis aciklamasini netlestir.
- Uygulama iki typeface'ten fazla kullanmasin.
- Tek bir ana accent color kullan.
- Kartlari sadece kart gercekten etkileşim oldugunda kullan.
- Home ve Analytics ekranlarinda dashboard-card mozayigina donme.
- Acikca istenmedikce veri modeli buyuk refactor yapma.

## Tasarim Kuzey Yildizi

Visual thesis:
`Calm athletic coach`

Aranan his:

- premium ama gosterisiz,
- hizli taranabilir,
- fitness odakli,
- bugun ve ilerleme konusunu merkeze alan,
- modern ama native hissini kaybetmeyen.

Typography:

- body: `SF Pro Text`
- display: `Sora` veya `Instrument Sans`

Color:

- ana accent: cyan / teal
- yuzeyler: warm light neutral + soft slate
- yesil/kirmizi sadece performans anlami icin

Motion:

- 2-3 kucuk ve anlamli hareket disinda ekstra animasyon ekleme
- save -> comparison gecisi
- Home hero girisi
- calendar day selection transition

## Is Dagilimi

### Agent 1

Sorumluluk:

- `FitnessTracker/App/AppRootView.swift`
- `FitnessTracker/Views/Home/*`
- `FitnessTracker/ViewModels/HomeViewModel.swift`
- `FitnessTracker/Views/Analytics/*`
- `FitnessTracker/ViewModels/AnalyticsViewModel.swift`

Hedef:

- create davranisini iyilestirmek
- Home bilgi hiyerarsisini yeniden kurmak
- Analytics semantigini ve taranabilirligini iyilestirmek

### Agent 2

Sorumluluk:

- `FitnessTracker/Views/WorkoutCreation/*`
- `FitnessTracker/ViewModels/WorkoutCreationViewModel.swift`
- `FitnessTracker/ViewModels/WorkoutEditorState.swift`
- `FitnessTracker/ViewModels/WorkoutDetailViewModel.swift`
- `FitnessTracker/Views/Home/DayDetailPopupView.swift`

Hedef:

- workout creation ergonomisini iyilestirmek
- draft kaybi riskini azaltmak
- tarih ve baseline baglamini eklemek
- comparison ekranini daha koçvari yapmak

### Agent 3

Sorumluluk:

- `FitnessTracker/Views/Templates/*`
- `FitnessTracker/ViewModels/TemplateManagerViewModel.swift`
- `FitnessTracker/Services/TemplatePersistenceService.swift`
- gerekli test dosyalari

Hedef:

- template degerini daha gorunur hale getirmek
- Quick Add beklentisini netlestirmek
- unsaved changes davranisini duzeltmek

### Agent 4

Sorumluluk:

- `FitnessTrackerTests/*`

Hedef:

- yeni davranislari testlerle kilitlemek
- mevcut testlerin degisen UX mantigina uygun kalmasini saglamak

Not:

- Her ajan yalnizca kendine verilen dosya alaninda calissin.
- Baska ajanin degisikliklerini revert etmesin.
- Her ajan is bitiminde degistirdigi dosyalari ve riskleri Markdown ozet olarak raporlasin.

## Fazlar

### Faz 1: Kritik UX Risklerini Kapat

Yapilacaklar:

- `Create` tabini aksiyon gibi davranan sahte tab olmaktan cikar veya bunu UI olarak daha acik hale getir.
- Workout creation dismiss sirasinda `discard confirmation` ekle.
- Mümkünse basit draft restore davranisi ekle.
- Analytics "Degisim" metnini semantik olarak dogru hale getir.

Acceptance criteria:

- Kullanici create davranisini ilk denemede anlar.
- Antrenman taslagi sessizce kaybolmaz.
- Analytics chip'i kullaniciyi yanlis yonlendirmez.

### Faz 2: Home'u Bugun-Merkezli Hale Getir

Yapilacaklar:

- Home ust bolumunu "Bugunku plan" veya benzeri bugun odakli bir blok etrafinda kurgula.
- Takvim, bugun, aktif gun ve son workout arasinda daha net bir hiyerarsi kur.
- Son kayitlari secondary seviyeye cek.
- Takvim state'lerini daha acik goster.

Acceptance criteria:

- Uygulama acildiginda kullanici 5 saniye icinde bugun ne yapabilecegini anlar.
- Takvimde workout var/yok ve bugun durumu daha net ayrisir.

### Faz 3: Workout Creation'i Hızli Loglama Icin Optimize Et

Yapilacaklar:

- Editorde gorunur tarih alani ekle.
- Egzersiz satirlarina "son sefer" referansi ekle.
- Validation geri bildirim modelini template editor ile daha tutarli hale getir.
- Preview ekranina toplam set, toplam tonaj veya daha faydali ozetler ekle.

Acceptance criteria:

- Kullanici antrenman tarihini gorebilir ve degistirebilir.
- Her ana satirda karar vermeye yardimci baglam vardir.
- Preview ekrani redundant degil, karar destekleyicidir.

### Faz 4: Comparison ve Analytics'i Anlamli Hale Getir

Yapilacaklar:

- Comparison ekraninda baseline tarihi ve once/sonra degerleri goster.
- Mixed outcome'lari neutral'e gommek yerine daha dogru anlat.
- Analytics ekranina ust seviye KPI bloklari ekle:
  - aktif gun
  - toplam oturum
  - toplam hacim veya temsil eden bir metrik
  - donem ozet trendi
- Egzersiz kartlarinda metin yogunlugunu azalt.

Acceptance criteria:

- Kullanici 10 saniye icinde "bu hafta nasil gittim" sorusuna cevap verebilir.
- Comparison ekrani "neye gore iyi/kotu" sorusunu aciklar.

### Faz 5: Templates ve Polish

Yapilacaklar:

- Template listesinde daha zengin preview ver:
  - egzersiz sayisi
  - kisitli hareket listesi onizlemesi
  - gerekiyorsa default set/rep mantigi
- Unsaved changes guard ekle.
- Tipografi, spacing ve color tokenlarini ortaklastir.
- Fazla kart hissini azalt.

Acceptance criteria:

- Kullanici template degisikliginin Quick Add'i etkiledigini anlar.
- Template ekranlari artik sadece ayar degil, karar ekranidir.

## Teknik Uygulama Notlari

- Ortak style tokenlari icin gerekirse yeni bir theme dosyasi ekle.
- Screen-level buyuk degisikliklerde mevcut veri akisini bozma.
- ViewModel icine gereksiz UI state yigma; yalnizca davranis icin gerekli state ekle.
- Var olan test yapisini kullan.
- Yeni behavior icin regression test yaz.

## Minimum Test Plani

- `xcodebuild test -scheme FitnessTracker -project FitnessTracker.xcodeproj -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.0.1'`
- Create/dismiss guard davranisi icin test
- Analytics degisim semantigi icin test
- Workout editor tarih gosterimi ve validation icin test
- Template impact on Quick Add icin test

## Bitis Kosullari

Asagidaki maddeler saglanmadan isi tamamlanmis sayma:

- Tum unit testler geciyor.
- UI dili Turkce ve tutarli.
- Home, Workout Creation, Comparison ve Analytics ekranlarinda ortak gorsel sistem hissediliyor.
- Create davranisi, draft kaybi ve analytics semantigi sorunlari kapatilmis.
- Son raporda:
  - degisen dosyalar
  - davranis degisiklikleri
  - kalan riskler
  - manuel denenmesi gereken noktalar
  net olarak listelenmis olsun.

## Codex'e Verilecek Hazir Prompt

Asagidaki promptu dogrudan kullan:

`FitnessTracker iOS uygulamasinin UI/UX kalitesini iyilestir. SwiftUI mimarisini ve mevcut veri modelini koru. Tasarim yonu calm athletic coach olsun. Home ekranini bugun-merkezli hale getir, Create davranisini aciklastir, workout creation akisina discard confirmation veya draft korumasi ekle, editor icinde tarih ve son performans referansi goster, comparison ekranina baseline baglami ekle, analytics semantigini duzelt ve KPI-first hale getir, template ekranlarini daha bilgilendirici yap. Iki typeface sinirini koru, tek accent color kullan, gereksiz kart mozayigina donme. Mevcut testleri calistir, gerekiyorsa yeni test ekle, sonunda degisen dosyalar ve kalan risklerle birlikte sonucu raporla.`
