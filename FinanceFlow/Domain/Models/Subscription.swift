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
}

struct Subscription: Identifiable {
    var id = UUID()
    var name: String
    var price: Decimal
    var paymentDate: Date
    var category: SubscriptionCategory = .diger
    var billingCycle: BillingCycle = .monthly
}
