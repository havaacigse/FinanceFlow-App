//
//  Subscription.swift
//  FinanceFlow
//
//  Created by HAVVA on 4.03.2026.
//

import Foundation

enum SubscriptionCategory: String, CaseIterable {
    case eglence = "Eğlence"
    case muzik = "Müzik"
    case oyun = "Oyun"
    case uretkenlik = "Üretkenlik"
    case saglik = "Sağlık"
    case diger = "Diğer"

    var icon: String {
        switch self {
        case .eglence: return "tv.fill"
        case .muzik: return "music.note"
        case .oyun: return "gamecontroller.fill"
        case .uretkenlik: return "briefcase.fill"
        case .saglik: return "heart.fill"
        case .diger: return "ellipsis.circle.fill"
        }
    }
}

enum BillingCycle: String, CaseIterable {
    case weekly
    case monthly
    case yearly

    var label: String {
        switch self {
        case .weekly: return "Haftalık"
        case .monthly: return "Aylık"
        case .yearly: return "Yıllık"
        }
    }

    var shortSuffix: String {
        switch self {
        case .weekly: return "/hafta"
        case .monthly: return "/ay"
        case .yearly: return "/yıl"
        }
    }
}

struct Subscription: Identifiable {
    var id = UUID()
    var name: String
    var price: Decimal
    var paymentDate: Date
    var category: SubscriptionCategory = .diger
    var billingCycle: BillingCycle = .monthly
}
