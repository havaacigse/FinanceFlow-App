import Foundation

struct NextPaymentDateUseCase {
    func execute(
        paymentDate: Date,
        billingCycle: BillingCycle,
        after referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> Date {
        if paymentDate > referenceDate {
            return paymentDate
        }
        switch billingCycle {
        case .weekly:
            return nextWeekly(from: paymentDate, after: referenceDate, calendar: calendar)
        case .monthly:
            return nextMonthly(from: paymentDate, after: referenceDate, calendar: calendar)
        case .yearly:
            return nextYearly(from: paymentDate, after: referenceDate, calendar: calendar)
        }
    }

    private func nextWeekly(from paymentDate: Date, after referenceDate: Date, calendar: Calendar) -> Date {
        var candidate = paymentDate
        while candidate <= referenceDate {
            candidate = calendar.date(byAdding: .day, value: 7, to: candidate) ?? candidate
        }
        return candidate
    }

    /// Finds the next occurrence of `paymentDate`'s day-of-month, clamped to
    /// the real last day of whatever month it lands in (handles day 29–31
    /// not existing in every month).
    private func nextMonthly(from paymentDate: Date, after referenceDate: Date, calendar: Calendar) -> Date {
        let day = calendar.component(.day, from: paymentDate)
        let time = calendar.dateComponents([.hour, .minute, .second], from: paymentDate)

        for monthOffset in 0...2 {
            guard let anchor = calendar.date(byAdding: .month, value: monthOffset, to: referenceDate),
                  let range = calendar.range(of: .day, in: .month, for: anchor) else {
                continue
            }
            var target = calendar.dateComponents([.year, .month], from: anchor)
            target.day = min(day, range.upperBound - 1)
            target.hour = time.hour
            target.minute = time.minute
            target.second = time.second
            if let candidate = calendar.date(from: target), candidate > referenceDate {
                return candidate
            }
        }
        return referenceDate
    }

    /// Same idea as `nextMonthly`, one level up: handles Feb 29 not existing
    /// in non-leap years by clamping to Feb 28.
    private func nextYearly(from paymentDate: Date, after referenceDate: Date, calendar: Calendar) -> Date {
        let month = calendar.component(.month, from: paymentDate)
        let day = calendar.component(.day, from: paymentDate)
        let time = calendar.dateComponents([.hour, .minute, .second], from: paymentDate)

        for yearOffset in 0...2 {
            guard let anchorYear = calendar.date(byAdding: .year, value: yearOffset, to: referenceDate) else {
                continue
            }
            var monthComponents = calendar.dateComponents([.year], from: anchorYear)
            monthComponents.month = month
            guard let monthDate = calendar.date(from: monthComponents),
                  let range = calendar.range(of: .day, in: .month, for: monthDate) else {
                continue
            }
            var target = monthComponents
            target.day = min(day, range.upperBound - 1)
            target.hour = time.hour
            target.minute = time.minute
            target.second = time.second
            if let candidate = calendar.date(from: target), candidate > referenceDate {
                return candidate
            }
        }
        return referenceDate
    }
}
