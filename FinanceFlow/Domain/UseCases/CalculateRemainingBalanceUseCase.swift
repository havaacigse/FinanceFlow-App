import Foundation

struct CalculateRemainingBalanceUseCase: RemainingBalancePredicting {
    func predictRemainingBalance(income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal) -> Decimal {
        income - otherSpending - subscriptionsTotal
    }
}
