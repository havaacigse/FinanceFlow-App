//
//  NextPaymentDateUseCaseTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

struct NextPaymentDateUseCaseTests {

    private func istanbulCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        return calendar
    }

    @Test
    func weeklyAdvancesBySevenDays() {
        let calendar = istanbulCalendar()
        let useCase = NextPaymentDateUseCase()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 3, day: 1))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 3, day: 10))!

        let next = useCase.execute(paymentDate: paymentDate, billingCycle: .weekly, after: now, calendar: calendar)

        let expected = calendar.date(from: DateComponents(year: 2026, month: 3, day: 15))!
        #expect(next == expected)
    }

    @Test
    func monthlySimpleCaseAdvancesToNextMonth() {
        let calendar = istanbulCalendar()
        let useCase = NextPaymentDateUseCase()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 3, day: 15))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 3, day: 20))!

        let next = useCase.execute(paymentDate: paymentDate, billingCycle: .monthly, after: now, calendar: calendar)

        let components = calendar.dateComponents([.year, .month, .day], from: next)
        #expect(components.year == 2026)
        #expect(components.month == 4)
        #expect(components.day == 15)
    }

    @Test
    func monthlyDay31FallsToLastDayOfShortMonth() {
        let calendar = istanbulCalendar()
        let useCase = NextPaymentDateUseCase()
        // Anchored on Jan 31; "today" is Feb 1 — February 2026 has only 28 days.
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 31))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!

        let next = useCase.execute(paymentDate: paymentDate, billingCycle: .monthly, after: now, calendar: calendar)

        let components = calendar.dateComponents([.year, .month, .day], from: next)
        #expect(components.month == 2)
        #expect(components.day == 28)
    }

    @Test
    func yearlyFeb29FallsToFeb28InNonLeapYear() {
        let calendar = istanbulCalendar()
        let useCase = NextPaymentDateUseCase()
        // Anchored on the leap day of 2024; "today" is just after Feb 29, 2024 —
        // the next occurrence (2025) is not a leap year.
        let paymentDate = calendar.date(from: DateComponents(year: 2024, month: 2, day: 29))!
        let now = calendar.date(from: DateComponents(year: 2024, month: 3, day: 1))!

        let next = useCase.execute(paymentDate: paymentDate, billingCycle: .yearly, after: now, calendar: calendar)

        let components = calendar.dateComponents([.year, .month, .day], from: next)
        #expect(components.year == 2025)
        #expect(components.month == 2)
        #expect(components.day == 28)
    }

    @Test
    func yearlyFeb29StaysFeb29InLeapYear() {
        let calendar = istanbulCalendar()
        let useCase = NextPaymentDateUseCase()
        // "Today" is just after Feb 29, 2024 — skip ahead to the next leap
        // year (2028) to confirm Feb 29 is used when it actually exists.
        let paymentDate = calendar.date(from: DateComponents(year: 2024, month: 2, day: 29))!
        let now = calendar.date(from: DateComponents(year: 2027, month: 3, day: 1))!

        let next = useCase.execute(paymentDate: paymentDate, billingCycle: .yearly, after: now, calendar: calendar)

        let components = calendar.dateComponents([.year, .month, .day], from: next)
        #expect(components.year == 2028)
        #expect(components.month == 2)
        #expect(components.day == 29)
    }

    @Test
    func futurePaymentDateIsReturnedAsIs() {
        let calendar = istanbulCalendar()
        let useCase = NextPaymentDateUseCase()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 5, day: 1))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 3, day: 1))!

        let next = useCase.execute(paymentDate: paymentDate, billingCycle: .monthly, after: now, calendar: calendar)

        #expect(next == paymentDate)
    }
}
