//
//  AnalysisViewModelTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

@MainActor
struct AnalysisViewModelTests {

    private func sampleSubscriptions() -> [Subscription] {
        [
            Subscription(name: "Netflix", price: 100, paymentDate: Date(), category: .eglence),
            Subscription(name: "Spotify", price: 50, paymentDate: Date(), category: .muzik)
        ]
    }

    @Test
    func isInputValidRequiresBothFields() {
        let viewModel = AnalysisViewModel(subscriptions: [], predictor: MockRemainingBalancePredictor())
        #expect(viewModel.isInputValid == false)

        viewModel.incomeText = "15000"
        #expect(viewModel.isInputValid == false)

        viewModel.otherSpendingText = "5000"
        #expect(viewModel.isInputValid == true)
    }

    @Test
    func healthScoreUsesSubscriptionsTotalFromSubscriptions() {
        let viewModel = AnalysisViewModel(
            subscriptions: sampleSubscriptions(),
            predictor: MockRemainingBalancePredictor()
        )
        viewModel.incomeText = "30000"
        viewModel.otherSpendingText = "15"

        #expect(viewModel.subscriptionsTotal == 150)
        #expect(viewModel.healthScore.score == 99)
    }

    @Test
    func spendingRatioIsNilForZeroIncome() {
        let viewModel = AnalysisViewModel(
            subscriptions: sampleSubscriptions(),
            predictor: MockRemainingBalancePredictor()
        )
        viewModel.incomeText = "0"
        viewModel.otherSpendingText = "100"

        #expect(viewModel.spendingRatio == nil)
    }

    @Test
    func remainingBalanceDelegatesToInjectedPredictor() {
        let predictor = MockRemainingBalancePredictor()
        predictor.stubbedValue = 4242
        let viewModel = AnalysisViewModel(subscriptions: sampleSubscriptions(), predictor: predictor)
        viewModel.incomeText = "30000"
        viewModel.otherSpendingText = "15"

        #expect(viewModel.remainingBalance == 4242)
        #expect(predictor.lastInput?.subscriptionsTotal == 150)
    }

    @Test
    func upcomingPaymentsCoversSixMonthsWithSameTotal() {
        let viewModel = AnalysisViewModel(
            subscriptions: sampleSubscriptions(),
            predictor: MockRemainingBalancePredictor()
        )
        let payments = viewModel.upcomingPayments

        #expect(payments.count == 6)
        #expect(payments.allSatisfy { $0.total == 150 })
    }

    @Test
    func categoryDistributionGroupsByCategory() {
        let viewModel = AnalysisViewModel(
            subscriptions: sampleSubscriptions(),
            predictor: MockRemainingBalancePredictor()
        )
        let distribution = viewModel.categoryDistribution

        #expect(distribution.count == 2)
        #expect(distribution.first?.category == .eglence)
        #expect(distribution.first?.total == 100)
    }
}
