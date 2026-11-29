import Foundation
@testable import FinanceFlow

final class MockRemainingBalancePredictor: RemainingBalancePredicting {
    var stubbedValue: Decimal = 0
    private(set) var lastInput: (income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal)?

    func predictRemainingBalance(income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal) -> Decimal {
        lastInput = (income, subscriptionsTotal, otherSpending)
        return stubbedValue
    }
}
