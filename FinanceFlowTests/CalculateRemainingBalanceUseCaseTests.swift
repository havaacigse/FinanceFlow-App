//
//  CalculateRemainingBalanceUseCaseTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

struct CalculateRemainingBalanceUseCaseTests {

    @Test
    func subtractsSpendingAndSubscriptionsFromIncome() {
        let useCase = CalculateRemainingBalanceUseCase()
        let subscriptionsTotal = Decimal(string: "1277.87")!
        let result = useCase.predictRemainingBalance(income: 35000, subscriptionsTotal: subscriptionsTotal, otherSpending: 9000)
        #expect(result == Decimal(string: "24722.13")!)
    }

    @Test
    func canGoNegativeWhenOverspending() {
        let useCase = CalculateRemainingBalanceUseCase()
        let result = useCase.predictRemainingBalance(income: 1000, subscriptionsTotal: 600, otherSpending: 600)
        #expect(result == -200)
    }
}
