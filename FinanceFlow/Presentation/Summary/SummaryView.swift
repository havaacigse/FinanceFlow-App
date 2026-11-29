import SwiftUI

struct SummaryView: View {
    var viewModel: HomeViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let message = viewModel.listErrorMessage {
                    VStack(spacing: Metrics.Spacing.sm) {
                        Text(message)
                            .typography(.secondary)
                            .foregroundColor(Colors.textSecondary)
                            .multilineTextAlignment(.center)
                        Button("Tekrar Dene") { viewModel.retry() }
                    }
                    .padding(Metrics.Spacing.lg)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Metrics.Spacing.lg) {
                            summaryCard
                            if !viewModel.upcomingPayments.isEmpty {
                                upcomingSection
                            }
                        }
                        .padding(Metrics.Spacing.lg)
                    }
                }
            }
            .background(Colors.background)
            .navigationTitle("Özet")
        }
    }

    private var summaryCard: some View {
        Card {
            VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
                Text("Toplam Aylık Harcama")
                    .typography(.secondary)
                    .foregroundColor(Colors.textSecondary)
                AmountText(amount: viewModel.totalMonthly, style: .amountLarge)
                Text("\(viewModel.subscriptions.count) aktif abonelik")
                    .typography(.secondary)
                    .foregroundColor(Colors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            SectionHeader(title: "Yaklaşan Ödemeler (7 gün)")
            Card {
                VStack(spacing: Metrics.Spacing.md) {
                    ForEach(Array(viewModel.upcomingPayments.enumerated()), id: \.offset) { index, payment in
                        if index > 0 {
                            Divider().background(Colors.divider)
                        }
                        ListRow(
                            title: payment.subscription.name,
                            subtitle: payment.date.formatted(date: .abbreviated, time: .omitted),
                            amount: payment.subscription.price,
                            icon: .systemImage(payment.subscription.category.icon),
                            tintColor: Colors.categoryColor(for: payment.subscription.category)
                        )
                    }
                }
            }
        }
    }
}

#Preview("Açık Mod") {
    SummaryView(viewModel: HomeViewModel(
        repository: AppDependencies.live().subscriptionRepository,
        notificationScheduler: AppDependencies.live().notificationScheduler
    ))
    .preferredColorScheme(.light)
}

#Preview("Koyu Mod") {
    SummaryView(viewModel: HomeViewModel(
        repository: AppDependencies.live().subscriptionRepository,
        notificationScheduler: AppDependencies.live().notificationScheduler
    ))
    .preferredColorScheme(.dark)
}
