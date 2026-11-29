import SwiftUI

struct DesignSystemPreview: View {
    @State private var sampleText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.Spacing.lg) {
                SectionHeader(title: "Renkler")
                colorSwatches

                SectionHeader(title: "Tipografi")
                typographySamples

                SectionHeader(title: "Bileşenler")

                Card {
                    VStack(alignment: .leading, spacing: Metrics.Spacing.md) {
                        ListRow(
                            title: "Netflix",
                            subtitle: SubscriptionCategory.eglence.rawValue,
                            amount: 149.99,
                            icon: .systemImage(SubscriptionCategory.eglence.icon),
                            tintColor: Colors.categoryColor(for: .eglence)
                        )
                        Divider().background(Colors.divider)
                        ListRow(
                            title: "Spotify",
                            subtitle: SubscriptionCategory.muzik.rawValue,
                            amount: 59.99,
                            icon: .systemImage(SubscriptionCategory.muzik.icon),
                            tintColor: Colors.categoryColor(for: .muzik)
                        )
                    }
                }

                PrimaryButton(title: "Devam Et", action: {})

                SectionHeader(title: "Durum renkleri")
                statusSamples

                LabeledTextField(
                    label: "Abonelik Adı",
                    text: $sampleText,
                    errorMessage: "Bu alan boş olamaz"
                )
            }
            .padding(Metrics.Spacing.lg)
        }
        .background(Colors.background)
    }

    private var colorSwatches: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            swatch("Accent (imza rengi)", Colors.accent)
            swatch("Yüzey", Colors.surface)
            swatch("Birincil Metin", Colors.textPrimary)
            swatch("İkincil Metin", Colors.textSecondary)
            ForEach(SubscriptionCategory.allCases, id: \.self) { category in
                swatch("Kategori: \(category.rawValue)", Colors.categoryColor(for: category))
            }
        }
    }

    private func swatch(_ name: String, _ color: Color) -> some View {
        HStack(spacing: Metrics.Spacing.sm) {
            RoundedRectangle(cornerRadius: Metrics.CornerRadius.small)
                .fill(color)
                .frame(width: 32, height: 32)
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.CornerRadius.small)
                        .stroke(Colors.divider, lineWidth: 1)
                )
            Text(name)
                .typography(.body)
                .foregroundColor(Colors.textPrimary)
        }
    }

    private var typographySamples: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            Text("₺4.923,82")
                .typography(.amountLarge)
                .foregroundColor(Colors.textPrimary)
            Text("Başlık")
                .typography(.title)
                .foregroundColor(Colors.textPrimary)
            Text("BÖLÜM ETİKETİ")
                .typography(.sectionLabel)
                .foregroundColor(Colors.textSecondary)
            Text("Gövde metni örneği")
                .typography(.body)
                .foregroundColor(Colors.textPrimary)
            Text("İkincil metin örneği")
                .typography(.secondary)
                .foregroundColor(Colors.textSecondary)
        }
    }

    private var statusSamples: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            statusRow(.healthy)
            statusRow(.caution)
            statusRow(.danger)
            statusRow(.unknown)
        }
    }

    private func statusRow(_ status: HealthStatus) -> some View {
        HStack(spacing: Metrics.Spacing.sm) {
            Image(systemName: "circle.fill")
                .foregroundColor(Colors.statusColor(for: status))
            Text(status.label)
                .typography(.body)
                .foregroundColor(Colors.statusColor(for: status))
        }
    }
}

#Preview("Açık Mod") {
    DesignSystemPreview()
        .preferredColorScheme(.light)
}

#Preview("Koyu Mod") {
    DesignSystemPreview()
        .preferredColorScheme(.dark)
}

#Preview("Büyük Yazı Boyutu") {
    DesignSystemPreview()
        .environment(\.dynamicTypeSize, .accessibility3)
}
