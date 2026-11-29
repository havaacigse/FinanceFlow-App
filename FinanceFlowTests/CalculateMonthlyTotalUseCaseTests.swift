//
//  CalculateMonthlyTotalUseCaseTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

struct CalculateMonthlyTotalUseCaseTests {

    @Test
    func yearlySubscriptionIsDividedByTwelve() {
        let useCase = CalculateMonthlyTotalUseCase()
        let subscriptions = [
            Subscription(name: "Monthly", price: 100, paymentDate: Date(), billingCycle: .monthly),
            Subscription(name: "Yearly", price: 1200, paymentDate: Date(), billingCycle: .yearly),
        ]

        let total = useCase.execute(subscriptions: subscriptions)

        #expect(total == 200)
    }

    @Test
    func weeklySubscriptionIsConvertedToMonthlyEquivalent() {
        let useCase = CalculateMonthlyTotalUseCase()
        let subscriptions = [
            Subscription(name: "Weekly", price: 10, paymentDate: Date(), billingCycle: .weekly),
        ]

        let total = useCase.execute(subscriptions: subscriptions)

        #expect(total == (Decimal(10) * 52 / 12).roundedToCents())
    }
}
