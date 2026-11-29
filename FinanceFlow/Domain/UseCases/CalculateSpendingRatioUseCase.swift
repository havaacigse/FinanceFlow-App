import Foundation

struct CalculateSpendingRatioUseCase {
    /// Percentage of income spent on subscriptions + other spending.
    /// Returns nil when income isn't positive (ratio is undefined).
    func execute(income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal) -> Decimal? {
        guard income > 0 else { return nil }
        let ratio = (subscriptionsTotal + otherSpending) / income
        return min(max(ratio * 100, 0), 100)
    }
}
