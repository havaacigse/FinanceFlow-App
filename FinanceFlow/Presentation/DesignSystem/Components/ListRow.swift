import SwiftUI

struct ListRow: View {
    enum Icon {
        case systemImage(String)
        case initial(String)
    }

    let title: String
    var subtitle: String? = nil
    let amount: Decimal
    let icon: Icon

    var body: some View {
        HStack(spacing: Metrics.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Colors.surface)
                    .frame(width: 44, height: 44)
                switch icon {
                case .systemImage(let name):
                    Image(systemName: name)
                        .foregroundColor(Colors.textSecondary)
                case .initial(let letter):
                    Text(letter)
                        .typography(.body)
                        .foregroundColor(Colors.textSecondary)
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

            AmountText(amount: amount)
        }
    }
}
