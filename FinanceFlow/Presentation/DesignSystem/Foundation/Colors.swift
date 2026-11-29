import SwiftUI

private extension Color {
    static func dynamic(light: Color, dark: Color) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

enum Colors {
    // Neutral surfaces
    static let background = Color.dynamic(
        light: Color(red: 1.00, green: 1.00, blue: 1.00),
        dark: Color(red: 0.07, green: 0.07, blue: 0.07)
    )
    static let surface = Color.dynamic(
        light: Color(red: 0.96, green: 0.96, blue: 0.97),
        dark: Color(red: 0.12, green: 0.12, blue: 0.13)
    )

    // Text
    static let textPrimary = Color.dynamic(
        light: Color(red: 0.07, green: 0.07, blue: 0.08),
        dark: Color(red: 0.96, green: 0.96, blue: 0.97)
    )
    static let textSecondary = Color.dynamic(
        light: Color(red: 0.42, green: 0.42, blue: 0.44),
        dark: Color(red: 0.64, green: 0.64, blue: 0.67)
    )
    static let divider = Color.dynamic(
        light: Color(red: 0.88, green: 0.88, blue: 0.90),
        dark: Color(red: 0.22, green: 0.22, blue: 0.24)
    )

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

    static func statusColor(for durum: SaglikDurumu) -> Color {
        switch durum {
        case .saglikli: return statusHealthy
        case .dikkatli: return statusCaution
        case .tehlikeli: return statusDanger
        case .hesaplanamadi: return statusUnknown
        }
    }

    static func statusColor(for durum: IflasRiski) -> Color {
        switch durum {
        case .riskli: return statusDanger
        case .guvenli: return statusHealthy
        case .hesaplanamadi: return statusUnknown
        }
    }
}
