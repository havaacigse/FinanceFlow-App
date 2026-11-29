import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    let subscriptions: [Subscription]
    private let currentUserEmail: String?

    private let calculateMonthlyTotal = CalculateMonthlyTotalUseCase()
    private let calculateYearlyTotal = CalculateYearlyTotalUseCase()
    private let calculateCategoryDistribution = CalculateCategoryDistributionUseCase()

    init(subscriptions: [Subscription], currentUserEmail: String?) {
        self.subscriptions = subscriptions
        self.currentUserEmail = currentUserEmail
    }

    var userName: String {
        guard let email = currentUserEmail else { return "Kullanıcı" }
        return email.components(separatedBy: "@").first ?? "Kullanıcı"
    }

    var monthlyTotal: Decimal {
        calculateMonthlyTotal.execute(subscriptions: subscriptions)
    }

    var yearlyTotal: Decimal {
        calculateYearlyTotal.execute(subscriptions: subscriptions)
    }

    var mostExpensive: Subscription? {
        subscriptions.max(by: { $0.price < $1.price })
    }

    var categoryDistribution: [CalculateCategoryDistributionUseCase.CategoryTotal] {
        calculateCategoryDistribution.execute(subscriptions: subscriptions)
    }
}
