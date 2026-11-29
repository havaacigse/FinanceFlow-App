import Foundation

struct CalculateMonthlyTotalUseCase {
    func execute(subscriptions: [Subscription]) -> Decimal {
        subscriptions.reduce(0) { partial, subscription in
            switch subscription.billingCycle {
            case .weekly:
                return partial + (subscription.price * 52 / 12).roundedToCents()
            case .monthly:
                return partial + subscription.price
            case .yearly:
                return partial + subscription.price / 12
            }
        }
    }
}
