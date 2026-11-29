//
//  CalculateHealthScoreUseCaseTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

struct CalculateHealthScoreUseCaseTests {

    @Test(arguments: [
        (100, HealthStatus.healthy),
        (70, HealthStatus.healthy),
        (69, HealthStatus.caution),
        (40, HealthStatus.caution),
        (39, HealthStatus.danger),
        (0, HealthStatus.danger),
    ])
    func statusFromScoreUsesSingleThresholdDefinition(score: Int, expected: HealthStatus) {
        #expect(HealthStatus.from(score: score) == expected)
    }

    @Test
    func realWorldBugRegression_scoreIsNinetyNine() {
        let useCase = CalculateHealthScoreUseCase()
        let result = useCase.execute(income: 30000, subscriptionsTotal: 200, otherSpending: 15)
        #expect(result.score == 99)
    }

    @Test
    func zeroIncomeReturnsUnknown() {
        let useCase = CalculateHealthScoreUseCase()
        let result = useCase.execute(income: 0, subscriptionsTotal: 200, otherSpending: 15)
        #expect(result.score == 0)
        #expect(result.status == .unknown)
    }

    @Test
    func boundaryScoreExactlyForty() {
        let useCase = CalculateHealthScoreUseCase()
        let result = useCase.execute(income: 100, subscriptionsTotal: 0, otherSpending: 60)
        #expect(result.score == 40)
        #expect(result.status == .caution)
    }

    @Test
    func boundaryScoreExactlyThirtyNine() {
        let useCase = CalculateHealthScoreUseCase()
        let result = useCase.execute(income: 100, subscriptionsTotal: 0, otherSpending: 61)
        #expect(result.score == 39)
        #expect(result.status == .danger)
    }
}
