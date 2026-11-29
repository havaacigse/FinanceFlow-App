import SwiftUI

struct Card<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(Metrics.Spacing.md)
            .background(Colors.surface)
            .cornerRadius(Metrics.CornerRadius.medium)
    }
}
