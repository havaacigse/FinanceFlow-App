import Foundation
import UserNotifications

struct SubscriptionNotificationScheduler: SubscriptionNotificationScheduling {
    func scheduleNotification(for subscription: Subscription) {
        let content = UNMutableNotificationContent()
        content.title = "Ödeme Zamanı! 💳"
        content.body = "\(subscription.name) aboneliğin bugün yenileniyor: \(subscription.price.formattedAsCurrency())"
        content.sound = .default

        let trigger = Self.makeTrigger(for: subscription.paymentDate, billingCycle: subscription.billingCycle)
        let request = UNNotificationRequest(identifier: subscription.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    /// Builds the calendar trigger for a subscription's payment day.
    ///
    /// Most cases exist in every matching period (any weekday, month days
    /// 1–28, any year/day combo other than Feb 29), so a plain repeating
    /// `DateComponents` match is safe and simplest. The two genuinely
    /// problematic cases — month days 29–31, and the Feb 29 leap-day
    /// anniversary — don't exist in every period, so a native repeating
    /// match would silently skip the periods where they're missing. For
    /// those we use `NextPaymentDateUseCase` to compute the next real
    /// occurrence (clamped to the period's actual last day) and schedule it
    /// as a one-time trigger instead.
    static func makeTrigger(
        for paymentDate: Date,
        billingCycle: BillingCycle,
        calendar: Calendar = .current,
        now: Date = Date()
    ) -> UNCalendarNotificationTrigger {
        switch billingCycle {
        case .weekly:
            var components = DateComponents()
            components.weekday = calendar.component(.weekday, from: paymentDate)
            components.hour = 9
            return UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        case .monthly:
            let day = calendar.component(.day, from: paymentDate)
            if day <= 28 {
                var components = DateComponents()
                components.day = day
                components.hour = 9
                return UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            }
            return oneTimeTrigger(for: paymentDate, billingCycle: billingCycle, calendar: calendar, now: now)

        case .yearly:
            let month = calendar.component(.month, from: paymentDate)
            let day = calendar.component(.day, from: paymentDate)
            if !(month == 2 && day == 29) {
                var components = DateComponents()
                components.month = month
                components.day = day
                components.hour = 9
                return UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            }
            return oneTimeTrigger(for: paymentDate, billingCycle: billingCycle, calendar: calendar, now: now)
        }
    }

    private static func oneTimeTrigger(
        for paymentDate: Date,
        billingCycle: BillingCycle,
        calendar: Calendar,
        now: Date
    ) -> UNCalendarNotificationTrigger {
        let nextDate = NextPaymentDateUseCase().execute(
            paymentDate: paymentDate,
            billingCycle: billingCycle,
            after: now,
            calendar: calendar
        )
        var components = calendar.dateComponents([.year, .month, .day], from: nextDate)
        components.hour = 9
        return UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
    }

    func cancelNotification(for subscriptionID: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [subscriptionID.uuidString]
        )
    }
}
