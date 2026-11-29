//
//  ProfileViewModelTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

@MainActor
struct ProfileViewModelTests {

    private func sampleSubscriptions() -> [Subscription] {
        [
            Subscription(name: "Netflix", price: 100, paymentDate: Date(), category: .eglence),
            Subscription(name: "Spotify", price: 50, paymentDate: Date(), category: .muzik),
        ]
    }

    @Test
    func userNameParsesLocalPartOfEmail() {
        let viewModel = ProfileViewModel(subscriptions: [], currentUserEmail: "havva@example.com")
        #expect(viewModel.userName == "havva")
    }

    @Test
    func userNameFallsBackWhenEmailIsNil() {
        let viewModel = ProfileViewModel(subscriptions: [], currentUserEmail: nil)
        #expect(viewModel.userName == "Kullanıcı")
    }

    @Test
    func monthlyAndYearlyTotalsAreCalculatedFromSubscriptions() {
        let viewModel = ProfileViewModel(subscriptions: sampleSubscriptions(), currentUserEmail: nil)
        #expect(viewModel.monthlyTotal == 150)
        #expect(viewModel.yearlyTotal == 1800)
    }

    @Test
    func mostExpensivePicksHighestPrice() {
        let viewModel = ProfileViewModel(subscriptions: sampleSubscriptions(), currentUserEmail: nil)
        #expect(viewModel.mostExpensive?.name == "Netflix")
    }

    @Test
    func categoryDistributionSortsByTotalDescending() {
        let viewModel = ProfileViewModel(subscriptions: sampleSubscriptions(), currentUserEmail: nil)
        let distribution = viewModel.categoryDistribution
        #expect(distribution.first?.category == .eglence)
        #expect(distribution.last?.category == .muzik)
    }
}
