import SwiftUI

struct AmountText: View {
    let amount: Decimal
    var style: TypographyStyle = .body
    var suffix: String?

    var body: some View {
        HStack(spacing: 2) {
            Text(amount.formattedAsCurrency())
                .typography(style)
                .monospacedDigit()
                .foregroundColor(Colors.textPrimary)
                .lineLimit(1)
            if let suffix {
                Text(suffix)
                    .typography(.secondary)
                    .foregroundColor(Colors.textSecondary)
                    .lineLimit(1)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}
