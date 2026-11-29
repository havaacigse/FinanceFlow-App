import SwiftUI
import Charts

struct AnalysisView: View {
    @State private var viewModel: AnalysisViewModel

    init(subscriptions: [Subscription], predictor: RemainingBalancePredicting) {
        _viewModel = State(initialValue: AnalysisViewModel(subscriptions: subscriptions, predictor: predictor))
    }

    private var healthColor: Color {
        guard viewModel.hasAnalyzed else { return Colors.textSecondary }
        return Colors.statusColor(for: viewModel.healthScore.status)
    }

    private var spendingRatioText: String {
        guard let ratio = viewModel.spendingRatio else { return "Hesaplanamadı" }
        return "%\(ratio.roundedToInt())"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.Spacing.lg) {
                    inputsCard

                    PrimaryButton(title: "Analiz Et", isEnabled: viewModel.isInputValid) {
                        withAnimation { viewModel.hasAnalyzed = true }
                    }

                    if viewModel.hasAnalyzed {
                        healthScoreCard
                        balanceAndRatioCard
                        upcomingChartCard
                        categoryChartCard
                    }
                }
                .padding(Metrics.Spacing.lg)
            }
            .background(Colors.background)
            .navigationTitle("Analiz")
        }
    }

    private var inputsCard: some View {
        VStack(spacing: Metrics.Spacing.md) {
            LabeledTextField(
                label: "Aylık Geliriniz (₺)",
                text: $viewModel.incomeText,
                errorMessage: viewModel.incomeErrorMessage,
                keyboardType: .decimalPad
            )
            LabeledTextField(
                label: "Geçen Ay Harcama — abonelikler hariç (₺)",
                text: $viewModel.otherSpendingText,
                errorMessage: viewModel.otherSpendingErrorMessage,
                keyboardType: .decimalPad
            )
        }
    }

    private var healthScoreCard: some View {
        Card {
            VStack(spacing: Metrics.Spacing.sm) {
                Text("Finansal Sağlık Skoru")
                    .typography(.secondary)
                    .foregroundColor(Colors.textSecondary)
                Text("\(viewModel.healthScore.score)/100")
                    .typography(.amountLarge)
                    .monospacedDigit()
                    .foregroundColor(healthColor)
                Text(viewModel.healthScore.status.label)
                    .typography(.body)
                    .foregroundColor(healthColor)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var balanceAndRatioCard: some View {
        Card {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tahmini Kalan")
                        .typography(.secondary)
                        .foregroundColor(Colors.textSecondary)
                    AmountText(amount: viewModel.remainingBalance, style: .title)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Harcama Oranı")
                        .typography(.secondary)
                        .foregroundColor(Colors.textSecondary)
                    Text(spendingRatioText)
                        .typography(.title)
                        .monospacedDigit()
                        .foregroundColor(Colors.textPrimary)
                }
            }
        }
    }

    private var upcomingChartCard: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            SectionHeader(title: "Gelecek 6 Ay — Abonelik Toplamı")
            Card {
                Chart(viewModel.upcomingPayments, id: \.monthDate) { payment in
                    LineMark(
                        x: .value("Ay", payment.monthDate, unit: .month),
                        y: .value("Tutar", NSDecimalNumber(decimal: payment.total).doubleValue)
                    )
                    .foregroundStyle(Colors.accent)
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Ay", payment.monthDate, unit: .month),
                        y: .value("Tutar", NSDecimalNumber(decimal: payment.total).doubleValue)
                    )
                    .foregroundStyle(Colors.accent.opacity(0.1))
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .month)) { _ in
                        AxisValueLabel(format: .dateTime.month(.abbreviated).locale(Locale(identifier: "tr_TR")))
                    }
                }
                .frame(height: 200)
            }
        }
    }

    private var categoryChartCard: some View {
        VStack(alignment: .leading, spacing: Metrics.Spacing.sm) {
            SectionHeader(title: "Kategori Bazlı Harcama")
            Card {
                Chart(viewModel.categoryDistribution, id: \.category) { item in
                    BarMark(
                        x: .value("Kategori", item.category.rawValue),
                        y: .value("Harcama", NSDecimalNumber(decimal: item.total).doubleValue)
                    )
                    .foregroundStyle(Colors.accent)
                }
                .frame(height: 200)
            }
        }
    }
}

#Preview("Açık Mod") {
    AnalysisView(subscriptions: [], predictor: MLService())
        .preferredColorScheme(.light)
}

#Preview("Koyu Mod") {
    AnalysisView(subscriptions: [], predictor: MLService())
        .preferredColorScheme(.dark)
}
