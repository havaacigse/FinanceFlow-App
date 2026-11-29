import Foundation

struct CalculateMonthlyTotalUseCase {
    func execute(subscriptions: [Subscription]) -> Decimal {
        subscriptions.reduce(0) { $0 + $1.price }
    }
}
