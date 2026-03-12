# İlk Yardım App — Gelişim Takip Dosyası
**Son güncelleme:** 12 Mart 2026
**Referans uygulama:** Whip (~/Desktop/ClaudeProjeler/Whip)

---

## Mevcut Durum Özeti

| Metrik | Değer |
|--------|-------|
| Platform | iOS 17+, SwiftUI |
| Swift dosya | 11 |
| Toplam LOC | 924 |
| Ekran | 6 (Disclaimer + 3 tab + Quiz sonuç + ContentView) |
| İçerik | 15 özet + 179 flashcard + 130 soru = 324 öğe |
| Backend | Yok (tamamen offline) |
| Bağımlılık | 0 |
| Monetizasyon | Ücretsiz |
| Git commit | 4 |
| Tamamlanma | %19 (43 özellikten 8'i tam, 2'si kısmen) |

---

## Mevcut Dosya Yapısı

```
IlkYardımApp/
├── IlkYardimApp/
│   ├── IlkYardimAppApp.swift          (18 satır) — App entry, disclaimer gate
│   ├── ContentView.swift              (33 satır) — 3-tab TabView
│   ├── Extensions.swift               (46 satır) — Color(hex:), AppBackground, ShakeEffect
│   ├── ViewModels/
│   │   └── DataManager.swift          (95 satır) — ObservableObject, JSON yükleme, UserDefaults
│   ├── Models/
│   │   ├── Summary.swift              (9 satır)
│   │   ├── Flashcard.swift            (10 satır)
│   │   └── Question.swift             (12 satır)
│   ├── Views/
│   │   ├── DisclaimerView.swift       (75 satır) — Tek seferlik yasal uyarı
│   │   ├── SummaryView.swift          (102 satır) — 15 konu kartı, swipe
│   │   ├── FlashcardView.swift        (242 satır) — 3D flip, arama, kategori filtre
│   │   └── QuizView.swift             (282 satır) — Çoktan seçmeli, animasyonlu geri bildirim
│   ├── Resources/
│   │   ├── summaries.json             (15 öğe, 107 satır)
│   │   ├── flashcards.json            (179 öğe, 1.434 satır)
│   │   └── questions.json             (130 öğe, 1.302 satır)
│   └── Assets.xcassets/
├── CLAUDE.md
├── APP_STORE_METADATA.md
├── PRIVACY_POLICY.md
└── generate_pdfs.py                    (PDF kitapçık üretici, entegre değil)
```

---

## Mevcut Özellikler (✅)

### 1. Onboarding — Disclaimer Gate
- `@AppStorage("hasSeenDisclaimer")` ile tek seferlik gösterim
- 4 renkli bilgi kutusu (eğitim amaçlı, 112, telif, sorumluluk)
- "Kabul Ediyorum" butonu

### 2. Konu Özetleri (SummaryView)
- TabView.page carousel, 15 kart
- Swipe ile navigasyon, ilerleme sayacı (X/15)
- "Okudum" toggle, yeşil gösterge
- Hafif haptic feedback

### 3. Flashcard (FlashcardView)
- 3D flip animasyonu (rotation3DEffect 180°)
- 179 kart, kategori filtre pill'leri
- Arama (Türkçe locale desteği İ/ı)
- İlerleme çubuğu, "Öğrendim" toggle
- Haptic feedback

### 4. Quiz (QuizView)
- 130 çoktan seçmeli soru (A/B/C/D)
- Doğru: scale pop + success haptic + ✓
- Yanlış: shake effect + error haptic + ✗
- 1.2s sonra otomatik ilerleme
- Sonuç ekranı: yüzde, doğru/yanlış sayısı, tekrar dene

### 5. Veri Kalıcılığı (DataManager)
- UserDefaults: readSummaries (Set<Int>), knownFlashcards (Set<Int>), quizAnswers ([Int:String]), quizCorrectCount, quizWrongCount
- JSONEncoder/Decoder ile kayıt
- Uygulama kapanınca veriler korunuyor

### 6. Tasarım
- Koyu tema: #0a0a1a → #1a1a3e gradient
- Kategori bazlı renkler (hex JSON'dan)
- SF Symbols ikonlar

---

## EKSİK ÖZELLİKLER & GELİŞTİRME PLANI

### Faz 1 — Temel Altyapı (Öncelik: YÜKSEK)
Bu özellikler uygulamayı "ciddi" bir öğrenme aracına dönüştürür.

| # | Özellik | Whip Referans Dosyası | Tahmini Dosya |
|---|---------|----------------------|---------------|
| 1.1 | **Spaced Repetition (SM-2)** | LearningViewModel.swift:468-511 | DataManager'a ekle |
| 1.2 | **Streak sistemi** | LearningViewModel.swift:311-337 | DataManager'a ekle |
| 1.3 | **Günlük hedef** | SetupView.swift, LearningViewModel | SettingsView + DataManager |
| 1.4 | **İstatistik ekranı** | StatisticsView.swift (484 satır) | Yeni: StatisticsView.swift |
| 1.5 | **Ayarlar ekranı** | ProfileTabView.swift | Yeni: SettingsView.swift |

**SM-2 adaptasyonu (İlk Yardım için):**
- Flashcard'larda: "Öğrendim" yerine kalite puanı (1-5)
- Quiz'de: yanlış cevaplanan sorular tekrar gelir
- nextReviewDate ile kartlar zamanlama alır
- Model: `FlashcardReview { interval, easeFactor, nextReviewDate, reviewCount }`

**Streak adaptasyonu:**
- Her gün en az 1 kart veya 5 soru çözme = streak korunur
- streakFreezeCount: max 2 (Whip'te 3)

### Faz 2 — Gamification (Öncelik: ORTA)

| # | Özellik | Whip Referans Dosyası | Tahmini Dosya |
|---|---------|----------------------|---------------|
| 2.1 | **Başarım sistemi** | Achievement.swift (216 satır) | Yeni: Achievement.swift |
| 2.2 | **Günlük görevler** | DailyMission.swift (57 satır) | Yeni: DailyMission.swift |
| 2.3 | **XP sistemi** | LearningViewModel (XP hesaplama) | DataManager'a ekle |
| 2.4 | **Quiz modları** | (Whip'te exam modes) | QuizView genişletme |

**Başarım adaptasyonu (İlk Yardım için):**
- Kart öğrenme: 10/50/100/179 kart
- Quiz: ilk quiz, %70+, %90+, tam puan
- Streak: 3/7/30 gün
- Özet okuma: 5/10/15 konu
- Toplam: ~15 başarım

**Quiz mod önerileri:**
- Hızlı test (20 soru, zamanlı)
- Tam sınav (130 soru, sınav formatı)
- Kategori bazlı (sadece seçilen konu)
- Yanlışlardan tekrar

### Faz 3 — Backend & Sync (Öncelik: DÜŞÜK-ORTA)

| # | Özellik | Whip Referans Dosyası | Notlar |
|---|---------|----------------------|--------|
| 3.1 | **Firebase Auth** | AuthenticationService.swift | Apple + Google Sign-In |
| 3.2 | **Firestore sync** | FirebaseService.swift (564 satır) | 5s debounce pattern |
| 3.3 | **Bildirimler** | NotificationManager.swift (71 satır) | Günlük hatırlatma |
| 3.4 | **Leaderboard** | SocialService.swift (247 satır) | Haftalık XP sıralaması |

**Not:** Uygulama şu an privacy-first tasarım. Firebase eklemek kullanıcıdan izin gerektirir. Privacy policy güncellenmeli.

### Faz 4 — Monetizasyon (Öncelik: DÜŞÜK)

| # | Özellik | Whip Referans Dosyası | Notlar |
|---|---------|----------------------|--------|
| 4.1 | **StoreKit 2 IAP** | StoreManager.swift (263 satır) | Gold/Premium katman |
| 4.2 | **Paywall** | PaywallView.swift (391 satır) | İçerik kilitleme |
| 4.3 | **Admin panel** | AdminPanelView.swift (263 satır) | Premium verme |

**Olası premium içerik:**
- Ücretsiz: 15 özet + 50 flashcard + 30 soru
- Premium: Tüm 179 kart + 130 soru + SM-2 + istatistik
- Fiyat: 29.99 TL/ay veya 149.99 TL/yıl

---

## İçerik Genişletme Fırsatları

| Alan | Mevcut | Hedef | Not |
|------|--------|-------|-----|
| Özet konuları | 15 | 15 | Yeterli |
| Flashcard | 179 | 300+ | Konu bazlı genişletme |
| Soru | 130 | 500+ | KPSS/ehliyet formatında |
| Quiz modu | 1 | 4 | Hızlı/tam/kategori/tekrar |

---

## Gelişim Günlüğü

### 12 Mart 2026 — İlk Analiz
- Mevcut durum tespit edildi
- Whip referans alınarak 4 fazlı geliştirme planı oluşturuldu
- 43 özellik matrisinde %19 tamamlanma oranı
- En acil: SM-2 + Streak + İstatistik + Ayarlar

---

## Notlar
- Bu dosya her geliştirme oturumunda güncellenecek
- Whip'teki dosya yolları blueprint olarak referans alınabilir
- Platform: iOS (SwiftUI), Flutter'a geçiş planlanmıyor
