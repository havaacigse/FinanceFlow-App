import SwiftUI

struct ListRow: View {
    enum Icon {
        case systemImage(String)
        case initial(String)
    }

    let title: String
    var subtitle: String?
    let amount: Decimal
    var amountSuffix: String?
    let icon: Icon
    var tintColor: Color = Colors.textSecondary

    var body: some View {
        HStack(spacing: Metrics.Spacing.md) {
            ZStack {
                Circle()
                    .fill(tintColor.opacity(0.15))
                    .frame(width: 40, height: 40)
                switch icon {
                case .systemImage(let name):
                    Image(systemName: name)
                        .foregroundColor(tintColor)
                case .initial(let letter):
                    Text(letter)
                        .typography(.body)
                        .foregroundColor(tintColor)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .typography(.body)
                    .foregroundColor(Colors.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .typography(.secondary)
                        .foregroundColor(Colors.textSecondary)
                }
            }

            Spacer()

            AmountText(amount: amount, suffix: amountSuffix)
        }
    }
}
