import SwiftUI

enum TypographyStyle {
    case amountLarge
    case title
    case sectionLabel
    case body
    case secondary
}

/// Only `amountLarge` needs a custom size — there's no system text style that
/// large. Everything else maps directly to a system text style, so Dynamic
/// Type support comes for free with no custom scaling code.
private struct ScaledAmountModifier: ViewModifier {
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 40

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: .bold, design: .rounded))
    }
}

extension View {
    @ViewBuilder
    func typography(_ style: TypographyStyle) -> some View {
        switch style {
        case .amountLarge:
            self.modifier(ScaledAmountModifier())
        case .title:
            self.font(.title2).fontWeight(.semibold)
        case .sectionLabel:
            self.font(.footnote).fontWeight(.semibold)
        case .body:
            self.font(.body)
        case .secondary:
            self.font(.subheadline)
        }
    }
}
