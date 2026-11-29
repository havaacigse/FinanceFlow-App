import SwiftUI

struct LabeledTextField: View {
    let label: String
    @Binding var text: String
    var errorMessage: String? = nil
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.xs) {
            Text(label)
                .typography(.secondary)
                .foregroundColor(Colors.textSecondary)

            TextField("", text: $text)
                .keyboardType(keyboardType)
                .padding()
                .background(Colors.surface)
                .cornerRadius(Metrics.CornerRadius.medium)

            if let errorMessage {
                Text(errorMessage)
                    .typography(.secondary)
                    .foregroundColor(Colors.statusDanger)
            }
        }
    }
}
