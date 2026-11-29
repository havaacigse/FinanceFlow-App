//
//  SubscriptionNotificationSchedulerTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

struct SubscriptionNotificationSchedulerTests {

    private func istanbulCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        return calendar
    }

    @Test
    func day15RepeatsEveryMonth() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 3, day: 15))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(for: paymentDate, calendar: calendar, now: paymentDate)

        #expect(trigger.repeats == true)
        #expect(trigger.dateComponents.day == 15)
        #expect(trigger.dateComponents.month == nil)
        #expect(trigger.dateComponents.hour == 9)
    }

    @Test
    func day31FallsToLastDayOfShortMonth() {
        let calendar = istanbulCalendar()
        // Subscription billed on the 31st.
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 31))!
        // "Today" is February 1st — February 2026 has only 28 days.
        let now = calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(for: paymentDate, calendar: calendar, now: now)

        #expect(trigger.repeats == false)
        #expect(trigger.dateComponents.year == 2026)
        #expect(trigger.dateComponents.month == 2)
        #expect(trigger.dateComponents.day == 28)
    }

    @Test
    func day30FallsToLastDayOfFebruary() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 30))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(for: paymentDate, calendar: calendar, now: now)

        #expect(trigger.repeats == false)
        #expect(trigger.dateComponents.month == 2)
        #expect(trigger.dateComponents.day == 28)
    }
}
