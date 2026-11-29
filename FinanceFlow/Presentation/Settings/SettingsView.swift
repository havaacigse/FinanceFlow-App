import SwiftUI

struct SettingsView: View {
    @State private var viewModel: ProfileViewModel
    let onLogout: () -> Void

    init(subscriptions: [Subscription], currentUserEmail: String?, onLogout: @escaping () -> Void) {
        _viewModel = State(initialValue: ProfileViewModel(
            subscriptions: subscriptions,
            currentUserEmail: currentUserEmail
        ))
        self.onLogout = onLogout
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.Spacing.lg) {
                    profileCard
                    totalsCard

                    if let mostExpensive = viewModel.mostExpensive {
                        mostExpensiveCard(mostExpensive)
                    }

                    categorySection

                    Button(role: .destructive, action: onLogout) {
                        Text("Çıkış Yap")
                            .typography(.body)
                            .frame(maxWidth: .infinity)
                    }
                    .padding()
                    .background(Colors.surface)
                    .cornerRadius(Metrics.CornerRadius.medium)
                }
                .padding(Metrics.Spacing.lg)
            }
            .background(Colors.background)
            .navigationTitle("Ayarlar")
        }
    }

    private var profileCard: some View {
        Card {
            VStack(spacing: Metrics.Spacing.sm) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Colors.textSecondary)
                Text("Merhaba, \(viewModel.userName)!")
                    .typography(.title)
                    .foregroundColor(Colors.textPrimary)
                Text("\(viewModel.subscriptions.count) aktif abonelik")
                    .typography(.secondary)
                    .foregroundColor(Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var totalsCard: some View {
        Card {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Aylık")
                        .typography(.secondary)
                        .foregroundColor(Colors.textSecondary)
                    AmountText(amount: viewModel.monthlyTotal, style: .title)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Yıllık")
                        .typography(.secondary)
                        .foregroundColor(Colors.textSecondary)
                    AmountText(amount: viewModel.yearlyTotal, style: .title)
                }
            }
        }
    }

    private func mostExpensiveCard(_ subscription: Subscription) -> some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            SectionHeader(title: "En Pahalı Abonelik")
            Card {
                ListRow(
                    title: subscription.name,
                    amount: subscription.price,
                    icon: .systemImage(subscription.category.icon),
                    tintColor: Colors.categoryColor(for: subscription.category)
                )
            }
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            SectionHeader(title: "Kategori Dağılımı")
            Card {
                VStack(spacing: Metrics.Spacing.md) {
                    ForEach(Array(viewModel.categoryDistribution.enumerated()), id: \.offset) { index, item in
                        if index > 0 {
                            Divider().background(Colors.divider)
                        }
                        HStack {
                            Text(item.category.rawValue)
                                .typography(.body)
                                .foregroundColor(Colors.textPrimary)
                            Spacer()
                            AmountText(amount: item.total)
                        }
                    }
                }
            }
        }
    }
}

#Preview("Açık Mod") {
    SettingsView(subscriptions: [], currentUserEmail: nil, onLogout: {})
        .preferredColorScheme(.light)
}

#Preview("Koyu Mod") {
    SettingsView(subscriptions: [], currentUserEmail: nil, onLogout: {})
        .preferredColorScheme(.dark)
}
