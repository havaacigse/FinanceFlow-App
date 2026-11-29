import SwiftUI

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .typography(.sectionLabel)
            .foregroundColor(Colors.textSecondary)
            .tracking(0.5)
    }
}
