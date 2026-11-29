import SwiftUI

enum TypographyStyle {
    case amountLarge
    case title
    case sectionLabel
    case body
    case secondary

    var size: CGFloat {
        switch self {
        case .amountLarge: return 48
        case .title: return 28
        case .sectionLabel: return 13
        case .body: return 16
        case .secondary: return 14
        }
    }

    var weight: Font.Weight {
        switch self {
        case .amountLarge, .title: return .bold
        case .sectionLabel: return .semibold
        case .body, .secondary: return .regular
        }
    }

    var relativeTextStyle: Font.TextStyle {
        switch self {
        case .amountLarge: return .largeTitle
        case .title: return .title
        case .sectionLabel: return .caption
        case .body: return .body
        case .secondary: return .footnote
        }
    }
}

private struct ScaledFontModifier: ViewModifier {
    @ScaledMetric private var scaledSize: CGFloat
    private let weight: Font.Weight

    init(style: TypographyStyle) {
        self.weight = style.weight
        self._scaledSize = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTextStyle)
    }

    func body(content: Content) -> some View {
        content.font(.system(size: scaledSize, weight: weight))
    }
}

extension View {
    func typography(_ style: TypographyStyle) -> some View {
        modifier(ScaledFontModifier(style: style))
    }
}
