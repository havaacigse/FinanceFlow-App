import Foundation

enum HealthStatus: Equatable {
    case healthy
    case caution
    case danger
    case unknown

    private static let healthyThreshold = 70
    private static let cautionThreshold = 40

    static func from(score: Int) -> HealthStatus {
        if score >= healthyThreshold {
            return .healthy
        } else if score >= cautionThreshold {
            return .caution
        } else {
            return .danger
        }
    }

    var label: String {
        switch self {
        case .healthy: return "Sağlıklı"
        case .caution: return "Dikkatli"
        case .danger: return "Tehlikeli"
        case .unknown: return "Hesaplanamadı"
        }
    }
}

struct CalculateHealthScoreUseCase {
    func execute(
        income: Decimal,
        subscriptionsTotal: Decimal,
        otherSpending: Decimal
    ) -> (score: Int, status: HealthStatus) {
        guard income > 0 else { return (0, .unknown) }
        let spendingRatio = (subscriptionsTotal + otherSpending) / income
        let score = max(0, min(100, ((1 - spendingRatio) * 100).roundedToInt()))
        return (score, HealthStatus.from(score: score))
    }
}
