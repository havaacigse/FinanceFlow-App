import SwiftUI

struct AmountText: View {
    let amount: Decimal
    var style: TypographyStyle = .body

    var body: some View {
        Text(amount.formattedAsCurrency())
            .typography(style)
            .monospacedDigit()
            .foregroundColor(Colors.textPrimary)
    }
}
