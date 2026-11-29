//
//  MLService.swift
//  FinanceFlow
//
//  Created by HAVVA on 8.03.2026.
//

import Foundation
import CoreML

enum IflasRiski: Equatable {
    case riskli
    case guvenli
    case hesaplanamadi
}

enum SaglikDurumu: Equatable {
    case saglikli
    case dikkatli
    case tehlikeli
    case hesaplanamadi

    private static let saglikliEsik = 70
    private static let dikkatliEsik = 40

    static func from(skor: Int) -> SaglikDurumu {
        if skor >= saglikliEsik { return .saglikli }
        else if skor >= dikkatliEsik { return .dikkatli }
        else { return .tehlikeli }
    }

    var etiket: String {
        switch self {
        case .saglikli: return "Sağlıklı"
        case .dikkatli: return "Dikkatli"
        case .tehlikeli: return "Tehlikeli"
        case .hesaplanamadi: return "Hesaplanamadı"
        }
    }
}

struct MLService {

    private let model: BurnRateModel? = try? BurnRateModel(configuration: MLModelConfiguration())

    func kalanBakiyeTahmini(gelir: Decimal, abonelik: Decimal, gecenAyHarcama: Decimal) -> Decimal {
        let input = BurnRateModelInput(
            gelir: Self.asDouble(gelir),
            abonelik: Self.asDouble(abonelik),
            gecen_ay_harcama: Self.asDouble(gecenAyHarcama)
        )
        guard let output = try? model?.prediction(input: input) else { return 0 }
        return max(0, Decimal(output.kalan_bakiye))
    }

      func finansalSaglikSkoru(gelir: Decimal, abonelik: Decimal, gecenAyHarcama: Decimal) -> (skor: Int, durum: SaglikDurumu) {
        guard gelir > 0 else { return (0, .hesaplanamadi) }
        let harcamaOrani = (abonelik + gecenAyHarcama) / gelir
        let skor = max(0, min(100, ((1 - harcamaOrani) * 100).roundedToInt()))
        return (skor, SaglikDurumu.from(skor: skor))
    }

    func kacGundeBiter(abonelik: Decimal, gecenAyHarcama: Decimal, mevcutBakiye: Decimal) -> (gun: Int, tarih: String) {
        let gunlukHarcama = (abonelik + gecenAyHarcama) / 30
        guard gunlukHarcama > 0 else { return (0, "Hesaplanamadı") }
        let kalanGun = (mevcutBakiye / gunlukHarcama).roundedToInt()
        let tarih = Calendar.current.date(byAdding: .day, value: kalanGun, to: Date()) ?? Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        formatter.locale = Locale(identifier: "tr_TR")
        return (kalanGun, formatter.string(from: tarih))
    }

    func iflasRiski(gelir: Decimal, abonelik: Decimal, gecenAyHarcama: Decimal) -> (durum: IflasRiski, oran: Decimal?) {
        guard gelir > 0 else { return (.hesaplanamadi, nil) }
        let saglik = finansalSaglikSkoru(gelir: gelir, abonelik: abonelik, gecenAyHarcama: gecenAyHarcama)
        let harcamaOrani = (abonelik + gecenAyHarcama) / gelir
        let durum: IflasRiski = saglik.durum == .tehlikeli ? .riskli : .guvenli
        return (durum, min(max(harcamaOrani * 100, 0), 100))
    }

    private static func asDouble(_ value: Decimal) -> Double {
        NSDecimalNumber(decimal: value).doubleValue
    }
}
