import SwiftUI

struct PrimaryButton: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .typography(.body)
                .fontWeight(.semibold)
                .foregroundColor(Colors.accentText)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Colors.accent)
                .cornerRadius(Metrics.CornerRadius.medium)
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
    }
}
