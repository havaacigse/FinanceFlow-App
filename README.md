# FinanceFlow

Abonelikleri tek ekrandan takip eden, Firebase destekli ve Clean Architecture ile yazılmış bir SwiftUI iOS uygulaması.

[![CI](https://github.com/havaacigse/FinanceFlow-App/actions/workflows/ci.yml/badge.svg)](https://github.com/havaacigse/FinanceFlow-App/actions/workflows/ci.yml)

## Demo

> 🎬 Buraya uygulamayı gezen kısa bir demo GIF'i eklenecek (`docs/screenshots/demo.gif`).

## Ekran Görüntüleri

| Özet | Abonelikler | Analiz |
|:---:|:---:|:---:|
| ![Özet](docs/screenshots/ozet-acik.png) | ![Abonelikler](docs/screenshots/abonelikler-acik.png) | ![Analiz](docs/screenshots/analiz-acik.png) |

<p align="center">
  <img src="docs/screenshots/ozet-koyu.png" width="260" alt="Özet - Koyu Mod"/>
</p>

## Özellikler

- Abonelik takibi: haftalık/aylık/yıllık faturalama döngüsü, kategori bazlı ikon ve renk
- Abonelik adından anahtar kelime eşleştirmeyle otomatik kategori tahmini
- Finansal sağlık skoru, harcama oranı ve formülle hesaplanan tahmini kalan bakiye analizi
- Gelecek 6 ay için abonelik harcaması tahmini (Swift Charts)
- Yaklaşan ödemeler için yerel bildirimler (ayın 29-31. günleri ve 29 Şubat dahil, tekrar eden tetikleyici tuzaklarına karşı korumalı)
- Gerçek e-posta/şifre ile Firebase Authentication, Firestore ile gerçek zamanlı senkronizasyon
- Açık/koyu mod ve büyük yazı boyutu desteğiyle uyumlu, sistem renklerine dayanan tasarım sistemi

## Mimari

Uygulama üç katmana ayrılmış durumda: **Domain** (saf Swift, hiçbir framework'e bağımlı değil), **Data** (Firebase/CoreML/UserNotifications gibi somut implementasyonlar) ve **Presentation** (SwiftUI View'lar + `@Observable` ViewModel'ler). Bağımlılıklar her zaman içe doğru akar; Domain katmanı Data'yı hiç tanımaz, sadece protokoller tanımlar.

```mermaid
graph TD
    subgraph Presentation["Presentation"]
        Views["SwiftUI Views<br/>(SummaryView, SubscriptionsListView,<br/>AnalysisView, SettingsView)"]
        VMs["@Observable ViewModels<br/>(HomeViewModel, AnalysisViewModel,<br/>ProfileViewModel, LoginViewModel)"]
    end

    subgraph Domain["Domain (saf Swift)"]
        Models["Models<br/>(Subscription, BillingCycle,<br/>SubscriptionCategory)"]
        Protocols["Protokoller<br/>(SubscriptionRepositoryProtocol,<br/>AuthRepositoryProtocol,<br/>RemainingBalancePredicting)"]
        UseCases["Use Case'ler<br/>(CalculateMonthlyTotalUseCase,<br/>CalculateHealthScoreUseCase,<br/>NextPaymentDateUseCase)"]
    end

    subgraph Data["Data (framework'lere bağımlı)"]
        Firebase["FirebaseSubscriptionRepository<br/>FirebaseAuthRepository"]
        CoreMLImpl["MLService (CoreML, deneysel —<br/>şu an bağlı değil)"]
        Notifications["SubscriptionNotificationScheduler<br/>(UserNotifications)"]
    end

    Composition["AppDependencies<br/>(composition root)"]

    Views --> VMs
    VMs --> UseCases
    VMs --> Protocols
    UseCases --> Models
    Protocols -.implements.-> Firebase
    Protocols -.implements.-> CoreMLImpl
    Protocols -.implements.-> Notifications
    Composition -->|enjekte eder| VMs
    Composition --> Firebase
    Composition --> CoreMLImpl
    Composition --> Notifications
```

`AppDependencies.live()` tek bir yerde (composition root) somut implementasyonları protokoller arkasında birleştirir; ViewModel'ler hiçbir zaman `Firestore` veya `CoreML` ile doğrudan konuşmaz, sadece protokol tipine bağlıdır. `RemainingBalancePredicting` protokolünün şu anki canlı implementasyonu `CalculateRemainingBalanceUseCase` (Domain, saf formül); `MLService` (CoreML) aynı protokole uyan alternatif bir implementasyon olarak Data katmanında duruyor, model yeniden eğitilince `AppDependencies.live()`'daki tek satır değiştirilerek devreye alınacak.

## Teknik Kararlar

**Neden `Decimal`, neden `Double` değil?**
Para tutarları `Double` ile tutulsaydı ikili (binary) kayan nokta temsilinin yuvarlama hataları birikerek yanlış toplamlara yol açardı. `Decimal` ondalık tabanda çalıştığı için bu sınıf hataları engeller — ama tek başına yeterli değil: örneğin haftalık bir ücretin aylık karşılığını hesaplarken (`price * 52 / 12`) sonsuz ondalıklı bir sayı ortaya çıkabiliyor ve iki ayrı hesaplanan eşit değer bile `==` karşılaştırmasında eşit çıkmayabiliyor (bu proje TDD ile bu hatayı canlı olarak yakaladı). Çözüm: tüm para hesaplamalarının sonunda `roundedToCents()` ile kuruşa yuvarlama zorunlu kılındı.

**Neden repository pattern / protokol soyutlaması?**
`SubscriptionRepositoryProtocol` ve `AuthRepositoryProtocol` sayesinde ViewModel'ler Firebase'in varlığından habersiz. Bunun üç somut faydası var: (1) birim testleri gerçek bir Firebase bağlantısı kurmadan, sahte implementasyonlarla çalışır; (2) CI ortamında `GoogleService-Info.plist` hiç olmadan build+test çalışabilir (bkz. aşağıdaki "Geliştirme Ortamı" notu); (3) Firebase'i yarın başka bir backend ile değiştirmek tek bir Data dosyasını yazmaktan ibaret kalır.

**"Tahmini Kalan" neden CoreML değil basit bir formülle hesaplanıyor?**
Analiz ekranındaki "Tahmini Kalan", `RemainingBalancePredicting` protokolü arkasında, şu an `CalculateRemainingBalanceUseCase` ile hesaplanıyor: `gelir − harcama − aylık abonelik toplamı`. Projenin CoreML modeli (`BurnRateModel`) **deneysel** bir çalışma — `MLService` olarak aynı protokole uyacak şekilde Data katmanında zaten yazılmış ve hazır duruyor, ama model güncel/gerçekçi verilerle yeniden eğitilene kadar kullanıcıya güvenilir olmayan bir tahmin göstermemek için öntanımlı olarak devre dışı. Model yeniden eğitilip doğrulandığında, `AppDependencies.live()`'da `remainingBalancePredictor` satırını `MLService()` olarak değiştirmek yeterli — ViewModel'lerde hiçbir değişiklik gerekmiyor.

## Test Kapsamı

- **76 birim testi** (Swift Testing framework, `FinanceFlowTests`) — Use Case'ler, ViewModel'ler, Firestore mapper'ı ve `Decimal` para yardımcıları dahil. Her pull request'te GitHub Actions ile otomatik çalışır (bkz. `.github/workflows/ci.yml`).
- **UI testleri** (`FinanceFlowUITests`) — uygulama başlatma ve giriş+abonelik ekleme akışı; simülatörde yerel olarak çalıştırılıyor, CI'da henüz çalıştırılmıyor (GitHub Actions runner'ında ara sıra zaman aşımına uğruyordu).

## Geliştirme Ortamı

- Xcode 16.4+
- iOS 18.5+ (simülatör veya cihaz)
- Firestore ve Authentication (E-posta/Şifre) etkin bir Firebase projesi

### Kurulum

```bash
git clone https://github.com/havaacigse/FinanceFlow-App.git
```

1. Firebase projenden indirdiğin `GoogleService-Info.plist` dosyasını `FinanceFlow/` klasörüne ekle (bu dosya `.gitignore`'da — asla commit'lenmez).
2. `FinanceFlow.xcodeproj`'u Xcode'da aç.
3. `FinanceFlow` şemasını seç, bir simülatör seç ve çalıştır.

> **Not:** `GoogleService-Info.plist` olmadan da uygulama açılır ve build/test alınabilir (CI tam olarak bu şekilde çalışır) — sadece Firebase'e bağlı özellikler (giriş, senkronizasyon) devre dışı kalır.

## Teknoloji

SwiftUI · Firebase (Auth, Firestore) · Swift Charts · Swift Testing · SwiftLint

CoreML + scikit-learn (model eğitimi) de projede yer alıyor ama **deneysel**: protokol arkasında hazır, model yeniden eğitilince devreye alınacak (bkz. "Teknik Kararlar").
