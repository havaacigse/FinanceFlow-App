import Foundation
import Observation

@MainActor
@Observable
final class AnalysisViewModel {
    var incomeText = ""
    var otherSpendingText = ""
    var hasAnalyzed = false

    let subscriptions: [Subscription]

    private let predictor: RemainingBalancePredicting
    private let calculateMonthlyTotal = CalculateMonthlyTotalUseCase()
    private let calculateHealthScore = CalculateHealthScoreUseCase()
    private let calculateSpendingRatio = CalculateSpendingRatioUseCase()
    private let calculateUpcomingPayments = CalculateUpcomingPaymentsUseCase()
    private let calculateCategoryDistribution = CalculateCategoryDistributionUseCase()

    init(subscriptions: [Subscription], predictor: RemainingBalancePredicting) {
        self.subscriptions = subscriptions
        self.predictor = predictor
    }

    var subscriptionsTotal: Decimal {
        calculateMonthlyTotal.execute(subscriptions: subscriptions)
    }

    var income: Decimal? { Decimal(userInput: incomeText) }
    var otherSpending: Decimal? { Decimal(userInput: otherSpendingText) }

    var isInputValid: Bool {
        income != nil && otherSpending != nil
    }

    private func amountErrorMessage(for text: String) -> String? {
        guard !text.isEmpty else { return nil }
        guard Decimal(userInput: text) != nil else {
            let separator = Locale.current.decimalSeparator ?? ","
            return "Geçerli bir tutar girin (örn. 15000\(separator)50)"
        }
        return nil
    }

    var incomeErrorMessage: String? { amountErrorMessage(for: incomeText) }
    var otherSpendingErrorMessage: String? { amountErrorMessage(for: otherSpendingText) }

    var healthScore: (score: Int, status: HealthStatus) {
        calculateHealthScore.execute(
            income: income ?? 0,
            subscriptionsTotal: subscriptionsTotal,
            otherSpending: otherSpending ?? 0
        )
    }

    var spendingRatio: Decimal? {
        calculateSpendingRatio.execute(
            income: income ?? 0,
            subscriptionsTotal: subscriptionsTotal,
            otherSpending: otherSpending ?? 0
        )
    }

    var remainingBalance: Decimal {
        predictor.predictRemainingBalance(
            income: income ?? 0,
            subscriptionsTotal: subscriptionsTotal,
            otherSpending: otherSpending ?? 0
        )
    }

    var upcomingPayments: [CalculateUpcomingPaymentsUseCase.MonthlyTotal] {
        calculateUpcomingPayments.execute(subscriptions: subscriptions)
    }

    var categoryDistribution: [CalculateCategoryDistributionUseCase.CategoryTotal] {
        calculateCategoryDistribution.execute(subscriptions: subscriptions)
    }
}
