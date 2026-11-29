import Foundation

struct CalculateCategoryDistributionUseCase {
    struct CategoryTotal {
        let category: SubscriptionCategory
        let total: Decimal
    }

    func execute(subscriptions: [Subscription]) -> [CategoryTotal] {
        Dictionary(grouping: subscriptions, by: { $0.category })
            .map { CategoryTotal(category: $0.key, total: $0.value.reduce(0) { $0 + $1.price }) }
            .sorted { $0.total > $1.total }
    }
}
