import Foundation

struct AppDependencies {
    let authRepository: AuthRepositoryProtocol
    let subscriptionRepository: SubscriptionRepositoryProtocol
    let notificationScheduler: SubscriptionNotificationScheduling

    static func live() -> AppDependencies {
        AppDependencies(
            authRepository: FirebaseAuthRepository(),
            subscriptionRepository: FirebaseSubscriptionRepository(),
            notificationScheduler: SubscriptionNotificationScheduler()
        )
    }
}
