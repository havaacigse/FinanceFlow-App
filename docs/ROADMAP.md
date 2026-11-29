# FinanceFlow Yol Haritası

## Bilinen hatalar (öncelik sırasıyla)
1. [x] ~~Bildirim tetikleyicisi yılda bir kez çalışıyordu~~ — düzeltildi (ayda bir, 29-31. günler ayın sonuna kırpılıyor)
2. [ ] BurnRate 6 aylık grafik her zaman Oca-Haz gösteriyor, dinamik olmalı (`BurnRateView`)
3. [x] ~~Skor eşiklerinin iki yerde farklı olması~~ — düzeltildi (`SaglikDurumu.from(skor:)` tek merkez)
4. [ ] Ölü kod temizliği: `mevcutBakiye`, `kacGundeBiter`

## Mimari borç
- [ ] BurnRateView'ı MVVM'e taşı (ViewModel + DI + testler)
- [ ] ProfileView'ı MVVM'e taşı
- [ ] DesignSystem'i gerçek ekranlara uygula (Home → BurnRate → Profile → Auth sırasıyla)
- [ ] Auth ekranlarını Clean Architecture'a taşı, sahte e-posta hack'ini kaldır
- [ ] `MLService`'i Domain (protokol + saf skor/risk mantığı) ve Data (CoreML'e dokunan kısım) katmanlarına ayır — şu an kök klasörde, katmansız

## Güvenlik / Banka seviyesi
- [ ] `firestore.rules` dosyasını repoya ekle
- [ ] Face ID/Touch ID uygulama kilidi
- [ ] Keychain tabanlı hassas veri saklama

## Test kapsamı
- [ ] Firebase emulator ile Repository/Mapper entegrasyon testleri
- [ ] BurnRateView/ProfileView ViewModel'leri için unit testler (MVVM'e taşındıktan sonra)

## ML
- [ ] CoreML modelini (`BurnRateModel.mlmodel`) üreten Python eğitim kodunu (notebook + veri seti) bu repoya veya ayrı bir ML reposuna ekle
- [ ] Modelin nasıl eğitildiğini, hangi veriyle, hangi varsayımlarla (örn. `abonelik`/`gecen_ay_harcama` ayrımı) açıklayan bir README bölümü yaz
