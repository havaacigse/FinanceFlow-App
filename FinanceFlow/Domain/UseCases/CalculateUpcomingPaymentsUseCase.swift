import Foundation

struct CalculateUpcomingPaymentsUseCase {
    struct MonthlyTotal {
        let monthDate: Date
        let total: Decimal
    }

    /// All subscriptions in this app renew monthly, so the total charged is the
    /// same every month — this isn't a synthetic projection, it's the real
    /// monthly total repeated across the next `monthsAhead` months, starting
    /// from `referenceDate` (defaults to today).
    func execute(
        subscriptions: [Subscription],
        monthsAhead: Int = 6,
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [MonthlyTotal] {
        let total = CalculateMonthlyTotalUseCase().execute(subscriptions: subscriptions)
        return (0..<monthsAhead).compactMap { offset in
            guard let monthDate = calendar.date(byAdding: .month, value: offset, to: referenceDate) else {
                return nil
            }
            return MonthlyTotal(monthDate: monthDate, total: total)
        }
    }
}
