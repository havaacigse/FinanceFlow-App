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
    func monthlyDay15RepeatsEveryMonth() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 3, day: 15))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(
            for: paymentDate, billingCycle: .monthly, calendar: calendar, now: paymentDate
        )

        #expect(trigger.repeats == true)
        #expect(trigger.dateComponents.day == 15)
        #expect(trigger.dateComponents.month == nil)
        #expect(trigger.dateComponents.hour == 9)
    }

    @Test
    func monthlyDay31FallsToLastDayOfShortMonth() {
        let calendar = istanbulCalendar()
        // Subscription billed on the 31st.
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 31))!
        // "Today" is February 1st — February 2026 has only 28 days.
        let now = calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(
            for: paymentDate, billingCycle: .monthly, calendar: calendar, now: now
        )

        #expect(trigger.repeats == false)
        #expect(trigger.dateComponents.year == 2026)
        #expect(trigger.dateComponents.month == 2)
        #expect(trigger.dateComponents.day == 28)
    }

    @Test
    func monthlyDay30FallsToLastDayOfFebruary() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 1, day: 30))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 2, day: 1))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(
            for: paymentDate, billingCycle: .monthly, calendar: calendar, now: now
        )

        #expect(trigger.repeats == false)
        #expect(trigger.dateComponents.month == 2)
        #expect(trigger.dateComponents.day == 28)
    }

    @Test
    func weeklyRepeatsOnSameWeekday() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 3, day: 15))!
        let expectedWeekday = calendar.component(.weekday, from: paymentDate)

        let trigger = SubscriptionNotificationScheduler.makeTrigger(
            for: paymentDate, billingCycle: .weekly, calendar: calendar, now: paymentDate
        )

        #expect(trigger.repeats == true)
        #expect(trigger.dateComponents.weekday == expectedWeekday)
        #expect(trigger.dateComponents.day == nil)
    }

    @Test
    func yearlyRegularDateRepeatsEveryYear() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2026, month: 6, day: 15))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(
            for: paymentDate, billingCycle: .yearly, calendar: calendar, now: paymentDate
        )

        #expect(trigger.repeats == true)
        #expect(trigger.dateComponents.month == 6)
        #expect(trigger.dateComponents.day == 15)
        #expect(trigger.dateComponents.year == nil)
    }

    @Test
    func yearlyFeb29FallsToFeb28InNonLeapYear() {
        let calendar = istanbulCalendar()
        let paymentDate = calendar.date(from: DateComponents(year: 2024, month: 2, day: 29))!
        let now = calendar.date(from: DateComponents(year: 2024, month: 3, day: 1))!

        let trigger = SubscriptionNotificationScheduler.makeTrigger(
            for: paymentDate, billingCycle: .yearly, calendar: calendar, now: now
        )

        #expect(trigger.repeats == false)
        #expect(trigger.dateComponents.year == 2025)
        #expect(trigger.dateComponents.month == 2)
        #expect(trigger.dateComponents.day == 28)
    }
}
