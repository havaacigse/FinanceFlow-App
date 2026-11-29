import SwiftUI

private extension Color {
    static func dynamic(light: Color, dark: Color) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

enum Colors {
    // Neutral surfaces — real system colors (Settings/Wallet use these exact
    // tokens), not hand-picked RGB values. Adapts to light/dark automatically.
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)

    // Text
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let divider = Color(uiColor: .separator)

    // Signature accent — warm orange. Kept well away from the caution amber
    // below so the two are never confused (see accessibility note on status colors).
    static let accent = Color.dynamic(
        light: Color(red: 1.00, green: 0.42, blue: 0.21),
        dark: Color(red: 1.00, green: 0.52, blue: 0.31)
    )
    static let accentText = Color.white

    // Status colors. These must NEVER be the only signal — every place that uses
    // one of these also shows the matching text label and/or icon (see
    // SectionHeader/ListRow usage and DesignSystemPreview for the pattern).
    static let statusHealthy = Color.dynamic(
        light: Color(red: 0.16, green: 0.65, blue: 0.42),
        dark: Color(red: 0.30, green: 0.78, blue: 0.54)
    )
    static let statusCaution = Color.dynamic(
        light: Color(red: 0.93, green: 0.73, blue: 0.00),
        dark: Color(red: 1.00, green: 0.82, blue: 0.25)
    )
    static let statusDanger = Color.dynamic(
        light: Color(red: 0.86, green: 0.21, blue: 0.27),
        dark: Color(red: 1.00, green: 0.38, blue: 0.42)
    )
    static let statusUnknown = Color.dynamic(
        light: Color(red: 0.56, green: 0.56, blue: 0.58),
        dark: Color(red: 0.56, green: 0.56, blue: 0.58)
    )

    static func statusColor(for status: HealthStatus) -> Color {
        switch status {
        case .healthy: return statusHealthy
        case .caution: return statusCaution
        case .danger: return statusDanger
        case .unknown: return statusUnknown
        }
    }

    // Category colors — muted/low-saturation on purpose, so they read as a
    // neutral organizing cue (like Reminders/Calendar list colors) and never
    // compete with the signature accent or the status colors above.
    static let categoryEglence = Color.dynamic(
        light: Color(red: 0.80, green: 0.35, blue: 0.40),
        dark: Color(red: 0.85, green: 0.50, blue: 0.55)
    )
    static let categoryMuzik = Color.dynamic(
        light: Color(red: 0.55, green: 0.40, blue: 0.75),
        dark: Color(red: 0.65, green: 0.55, blue: 0.85)
    )
    static let categoryOyun = Color.dynamic(
        light: Color(red: 0.35, green: 0.40, blue: 0.75),
        dark: Color(red: 0.50, green: 0.55, blue: 0.85)
    )
    static let categoryUretkenlik = Color.dynamic(
        light: Color(red: 0.30, green: 0.50, blue: 0.70),
        dark: Color(red: 0.45, green: 0.65, blue: 0.85)
    )
    static let categorySaglik = Color.dynamic(
        light: Color(red: 0.35, green: 0.55, blue: 0.40),
        dark: Color(red: 0.50, green: 0.70, blue: 0.55)
    )
    static let categoryDiger = Color(uiColor: .secondaryLabel)

    static func categoryColor(for category: SubscriptionCategory) -> Color {
        switch category {
        case .eglence: return categoryEglence
        case .muzik: return categoryMuzik
        case .oyun: return categoryOyun
        case .uretkenlik: return categoryUretkenlik
        case .saglik: return categorySaglik
        case .diger: return categoryDiger
        }
    }
}
