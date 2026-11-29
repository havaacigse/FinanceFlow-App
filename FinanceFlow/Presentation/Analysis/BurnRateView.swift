import SwiftUI
import Charts

struct BurnRateView: View {
    @State private var viewModel: AnalysisViewModel
    @Environment(\.dismiss) var dismiss

    init(subscriptions: [Subscription], predictor: RemainingBalancePredicting) {
        _viewModel = State(initialValue: AnalysisViewModel(subscriptions: subscriptions, predictor: predictor))
    }

    private var healthColor: Color {
        guard viewModel.hasAnalyzed else { return .gray }
        switch viewModel.healthScore.status {
        case .healthy: return .green
        case .caution: return .yellow
        case .danger: return .red
        case .unknown: return .gray
        }
    }

    private var spendingRatioText: String {
        guard let ratio = viewModel.spendingRatio else { return "Hesaplanamadı" }
        return "%\(ratio.roundedToInt())"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Finansal Analiz")
                        .font(.largeTitle).bold()
                    Spacer()
                }
                .padding(.horizontal)

                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("Aylık Geliriniz (₺)", text: $viewModel.incomeText)
                            .keyboardType(.decimalPad)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        if let message = viewModel.incomeErrorMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Abonelikler hariç")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("Geçen Ay Harcama (₺)", text: $viewModel.otherSpendingText)
                            .keyboardType(.decimalPad)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        if let message = viewModel.otherSpendingErrorMessage {
                            Text(message)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal)

                Button("Analiz Et") {
                    withAnimation { viewModel.hasAnalyzed = true }
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
                .padding(.horizontal)
                .disabled(!viewModel.isInputValid)

                if viewModel.hasAnalyzed {
                    VStack(spacing: 8) {
                        Text("Finansal Sağlık Skoru")
                            .font(.headline)
                        Text("\(viewModel.healthScore.score)/100")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(healthColor)
                        Text(viewModel.healthScore.status.label)
                            .font(.title3)
                            .foregroundColor(healthColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(healthColor.opacity(0.1))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Tahmini Kalan")
                                .font(.caption).foregroundColor(.gray)
                            Text(viewModel.remainingBalance.formattedAsCurrency())
                                .font(.title2).bold()
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("Harcama Oranı")
                                .font(.caption).foregroundColor(.gray)
                            Text(spendingRatioText)
                                .font(.title3).bold()
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Gelecek 6 Ay — Abonelik Toplamı")
                            .font(.headline)
                            .padding(.horizontal)

                        Chart(viewModel.upcomingPayments, id: \.monthDate) { payment in
                            LineMark(
                                x: .value("Ay", payment.monthDate, unit: .month),
                                y: .value("Tutar", NSDecimalNumber(decimal: payment.total).doubleValue)
                            )
                            .interpolationMethod(.catmullRom)

                            AreaMark(
                                x: .value("Ay", payment.monthDate, unit: .month),
                                y: .value("Tutar", NSDecimalNumber(decimal: payment.total).doubleValue)
                            )
                            .foregroundStyle(Color.blue.opacity(0.1))
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .month)) { _ in
                                AxisValueLabel(format: .dateTime.month(.abbreviated).locale(Locale(identifier: "tr_TR")))
                            }
                        }
                        .frame(height: 200)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Kategori Bazlı Harcama")
                            .font(.headline)
                            .padding(.horizontal)

                        Chart(viewModel.categoryDistribution, id: \.category) { item in
                            BarMark(
                                x: .value("Kategori", item.category.rawValue),
                                y: .value("Harcama", NSDecimalNumber(decimal: item.total).doubleValue)
                            )
                            .foregroundStyle(Color.purple.opacity(0.7))
                        }
                        .frame(height: 200)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
            }
        }
    }
}

#Preview {
    BurnRateView(subscriptions: [], predictor: MLService())
}
