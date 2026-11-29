//
//  SubscriptionFormViewModelTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

@MainActor
struct SubscriptionFormViewModelTests {

    @Test
    func newModeDefaultsToMonthlyBillingCycle() {
        let viewModel = SubscriptionFormViewModel(mode: .new)
        #expect(viewModel.billingCycle == .monthly)
    }

    @Test
    func editModePreselectsExistingBillingCycle() {
        let subscription = Subscription(name: "Gym", price: 50, paymentDate: Date(), billingCycle: .weekly)
        let viewModel = SubscriptionFormViewModel(mode: .edit(subscription))
        #expect(viewModel.billingCycle == .weekly)
    }

    @Test
    func makeSubscriptionIncludesSelectedBillingCycle() {
        let viewModel = SubscriptionFormViewModel(mode: .new)
        viewModel.name = "Gym"
        viewModel.priceText = "50"
        viewModel.billingCycle = .yearly

        let subscription = viewModel.makeSubscription()

        #expect(subscription?.billingCycle == .yearly)
    }
}
