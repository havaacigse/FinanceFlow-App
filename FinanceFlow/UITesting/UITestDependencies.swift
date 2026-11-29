#if DEBUG
import Foundation

/// UI testlerinin gerçek Firebase'e dokunmadan, deterministik bir durumla
/// giriş ve abonelik ekleme akışlarını çalıştırabilmesi için bellek-içi sahteler.
/// Sadece Debug derlemelerine dahil edilir; Release'te hiç var olmaz.

final class UITestAuthRepository: AuthRepositoryProtocol {
    private var user: AuthUser?
    private var continuations: [AsyncStream<AuthUser?>.Continuation] = []

    var currentUser: AuthUser? { user }

    func observeAuthState() -> AsyncStream<AuthUser?> {
        AsyncStream { continuation in
            continuation.yield(user)
            continuations.append(continuation)
        }
    }

    func signIn(email: String, password: String) async throws {
        user = AuthUser(uid: "ui-test-uid", email: email)
        continuations.forEach { $0.yield(user) }
    }

    func signUp(email: String, password: String) async throws {
        try await signIn(email: email, password: password)
    }

    func signOut() throws {
        user = nil
        continuations.forEach { $0.yield(nil) }
    }

    func resetPassword(email: String) async throws {}
}

final class UITestSubscriptionRepository: SubscriptionRepositoryProtocol {
    private var subscriptions: [Subscription] = []
    private var continuations: [AsyncThrowingStream<[Subscription], Error>.Continuation] = []

    func observeSubscriptions() -> AsyncThrowingStream<[Subscription], Error> {
        AsyncThrowingStream { continuation in
            continuation.yield(subscriptions)
            continuations.append(continuation)
        }
    }

    func save(_ subscription: Subscription) async throws {
        subscriptions.append(subscription)
        continuations.forEach { $0.yield(subscriptions) }
    }

    func delete(id: UUID) async throws {
        subscriptions.removeAll { $0.id == id }
        continuations.forEach { $0.yield(subscriptions) }
    }
}

struct UITestNotificationScheduler: SubscriptionNotificationScheduling {
    func scheduleNotification(for subscription: Subscription) {}
    func cancelNotification(for subscriptionID: UUID) {}
}

struct UITestBalancePredictor: RemainingBalancePredicting {
    func predictRemainingBalance(income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal) -> Decimal {
        income - subscriptionsTotal - otherSpending
    }
}

extension AppDependencies {
    static func uiTesting() -> AppDependencies {
        AppDependencies(
            authRepository: UITestAuthRepository(),
            subscriptionRepository: UITestSubscriptionRepository(),
            notificationScheduler: UITestNotificationScheduler(),
            remainingBalancePredictor: UITestBalancePredictor()
        )
    }
}
#endif
