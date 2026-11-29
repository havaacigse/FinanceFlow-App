import Foundation

struct CalculateYearlyTotalUseCase {
    private let monthlyTotal = CalculateMonthlyTotalUseCase()

    func execute(subscriptions: [Subscription]) -> Decimal {
        monthlyTotal.execute(subscriptions: subscriptions) * 12
    }
}
