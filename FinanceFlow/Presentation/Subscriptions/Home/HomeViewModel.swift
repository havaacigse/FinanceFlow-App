import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var subscriptions: [Subscription] = []
    private(set) var isLoading = false
    private(set) var reloadID = UUID()
    var listErrorMessage: String?
    var actionErrorMessage: String?

    private let calculateMonthlyTotal = CalculateMonthlyTotalUseCase()
    private let nextPaymentDate = NextPaymentDateUseCase()

    var totalMonthly: Decimal {
        calculateMonthlyTotal.execute(subscriptions: subscriptions)
    }

    var upcomingPayments: [(subscription: Subscription, date: Date)] {
        let now = Date()
        guard let weekFromNow = Calendar.current.date(byAdding: .day, value: 7, to: now) else { return [] }
        return subscriptions
            .map { subscription in
                let date = nextPaymentDate.execute(
                    paymentDate: subscription.paymentDate,
                    billingCycle: subscription.billingCycle,
                    after: now
                )
                return (subscription, date)
            }
            .filter { $0.1 <= weekFromNow }
            .sorted { $0.1 < $1.1 }
    }

    private let repository: SubscriptionRepositoryProtocol
    private let notificationScheduler: SubscriptionNotificationScheduling

    init(
        repository: SubscriptionRepositoryProtocol,
        notificationScheduler: SubscriptionNotificationScheduling
    ) {
        self.repository = repository
        self.notificationScheduler = notificationScheduler
    }

    func retry() {
        reloadID = UUID()
    }

    func start() async {
        isLoading = true
        listErrorMessage = nil
        do {
            for try await subscriptions in repository.observeSubscriptions() {
                self.subscriptions = subscriptions
                self.isLoading = false
            }
        } catch {
            isLoading = false
            listErrorMessage = error.localizedDescription
        }
    }

    func save(_ subscription: Subscription) async {
        do {
            try await repository.save(subscription)
            notificationScheduler.scheduleNotification(for: subscription)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }

    func delete(_ subscription: Subscription) async {
        do {
            try await repository.delete(id: subscription.id)
            notificationScheduler.cancelNotification(for: subscription.id)
        } catch {
            actionErrorMessage = error.localizedDescription
        }
    }
}
