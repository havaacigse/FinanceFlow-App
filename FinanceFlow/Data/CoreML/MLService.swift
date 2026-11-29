import Foundation
import CoreML

struct MLService: RemainingBalancePredicting {
    private let model: BurnRateModel? = try? BurnRateModel(configuration: MLModelConfiguration())

    func predictRemainingBalance(income: Decimal, subscriptionsTotal: Decimal, otherSpending: Decimal) -> Decimal {
        let input = BurnRateModelInput(
            gelir: Self.asDouble(income),
            abonelik: Self.asDouble(subscriptionsTotal),
            gecen_ay_harcama: Self.asDouble(otherSpending)
        )
        guard let output = try? model?.prediction(input: input) else { return 0 }
        return max(0, Decimal(output.kalan_bakiye))
    }

    private static func asDouble(_ value: Decimal) -> Double {
        NSDecimalNumber(decimal: value).doubleValue
    }
}
