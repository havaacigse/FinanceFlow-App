# FinanceFlow Yol Haritası

## Bilinen hatalar (öncelik sırasıyla)
1. [x] ~~Bildirim tetikleyicisi yılda bir kez çalışıyordu~~ — düzeltildi (ayda bir, 29-31. günler ayın sonuna kırpılıyor)
2. [x] ~~BurnRate 6 aylık grafik her zaman Oca-Haz gösteriyordu~~ — düzeltildi, bugünden başlayan gerçek abonelik toplamları gösteriliyor
3. [x] ~~Skor eşiklerinin iki yerde farklı olması~~ — düzeltildi (`HealthStatus.from(score:)` tek merkez)
4. [x] ~~Ölü kod temizliği: `mevcutBakiye`, `kacGundeBiter`~~ — kaldırıldı

## Mimari borç
- [x] ~~BurnRateView'ı MVVM'e taşı~~ — `AnalysisViewModel` + DI + testler
- [x] ~~ProfileView'ı MVVM'e taşı~~ — `ProfileViewModel` + testler
- [ ] DesignSystem'i gerçek ekranlara uygula (Home → BurnRate → Profile → Auth sırasıyla)
- [x] ~~Auth ekranlarını Clean Architecture'a taşı, sahte e-posta hack'ini kaldır~~ — `AuthRepositoryProtocol`/`FirebaseAuthRepository`/`LoginViewModel`/`RegisterViewModel`, gerçek e-posta + şifre sıfırlama
- [x] ~~`MLService`'i Domain ve Data katmanlarına ayır~~ — saf hesaplamalar `Domain/UseCases`'e taşındı, `MLService` sadece `Data/CoreML`'de CoreML'e dokunan tek metodu içeriyor
- [ ] CoreML modelini tutma/kaldırma kararı bekleniyor (artı/eksiler konuşuldu)
- [ ] `BurnRateModel.mlmodel`'in giriş alan adları (`gelir`/`abonelik`/`gecen_ay_harcama`) hâlâ Türkçe — modelin kendi şeması, yeniden eğitmeden değiştirilemiyor

## Güvenlik / Banka seviyesi
- [ ] `firestore.rules` dosyasını repoya ekle
- [ ] Face ID/Touch ID uygulama kilidi
- [ ] Keychain tabanlı hassas veri saklama

## Test kapsamı
- [ ] Firebase emulator ile Repository/Mapper entegrasyon testleri
- [x] ~~BurnRateView/ProfileView ViewModel'leri için unit testler~~ — `AnalysisViewModelTests`, `ProfileViewModelTests`

## ML
- [ ] CoreML modelini (`BurnRateModel.mlmodel`) üreten Python eğitim kodunu (notebook + veri seti) bu repoya veya ayrı bir ML reposuna ekle
- [ ] Modelin nasıl eğitildiğini, hangi veriyle, hangi varsayımlarla (örn. `abonelik`/`gecen_ay_harcama` ayrımı) açıklayan bir README bölümü yaz
