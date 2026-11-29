import Foundation
import UserNotifications

struct SubscriptionNotificationScheduler: SubscriptionNotificationScheduling {
    func scheduleNotification(for subscription: Subscription) {
        let content = UNMutableNotificationContent()
        content.title = "Ödeme Zamanı! 💳"
        content.body = "\(subscription.name) aboneliğin bugün yenileniyor: \(subscription.price.formattedAsCurrency())"
        content.sound = .default

        let trigger = Self.makeTrigger(for: subscription.paymentDate)
        let request = UNNotificationRequest(identifier: subscription.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    /// Builds the calendar trigger for a subscription's payment day.
    ///
    /// Days 1–28 exist in every month, so they can use a simple repeating
    /// day+hour match. Days 29–31 don't exist in every month — a plain
    /// `repeats: true` day match would silently skip months that are too
    /// short (e.g. day 31 never fires in April). For those days we instead
    /// compute the next actual occurrence, clamped to the real last day of
    /// that month, and schedule it as a one-time trigger.
    static func makeTrigger(for paymentDate: Date, calendar: Calendar = .current, now: Date = Date()) -> UNCalendarNotificationTrigger {
        let day = calendar.component(.day, from: paymentDate)

        if day <= 28 {
            var components = DateComponents()
            components.day = day
            components.hour = 9
            return UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        }

        let nextDate = nextClampedOccurrence(forDay: day, after: now, calendar: calendar)
        let components = calendar.dateComponents([.year, .month, .day, .hour], from: nextDate)
        return UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
    }

    private static func nextClampedOccurrence(forDay day: Int, after referenceDate: Date, calendar: Calendar) -> Date {
        for monthOffset in 0...2 {
            guard let candidateMonth = calendar.date(byAdding: .month, value: monthOffset, to: referenceDate),
                  let range = calendar.range(of: .day, in: .month, for: candidateMonth) else {
                continue
            }
            var target = calendar.dateComponents([.year, .month], from: candidateMonth)
            target.day = min(day, range.upperBound - 1)
            target.hour = 9
            if let candidate = calendar.date(from: target), candidate > referenceDate {
                return candidate
            }
        }
        return referenceDate
    }

    func cancelNotification(for subscriptionID: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [subscriptionID.uuidString])
    }
}
