import Foundation

protocol RemainingBalancePredicting {
    func predictRemainingBalance(income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal) -> Decimal
}
