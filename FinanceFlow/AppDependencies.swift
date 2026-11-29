import Foundation

struct AppDependencies {
    let authRepository: AuthRepositoryProtocol
    let subscriptionRepository: SubscriptionRepositoryProtocol
    let notificationScheduler: SubscriptionNotificationScheduling
    let remainingBalancePredictor: RemainingBalancePredicting

    static func live() -> AppDependencies {
        AppDependencies(
            authRepository: FirebaseAuthRepository(),
            subscriptionRepository: FirebaseSubscriptionRepository(),
            notificationScheduler: SubscriptionNotificationScheduler(),
            remainingBalancePredictor: CalculateRemainingBalanceUseCase()
        )
    }
}
