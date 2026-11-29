import SwiftUI

struct MainTabView: View {
    private let dependencies: AppDependencies
    @State private var viewModel: HomeViewModel
    var onLogout: () -> Void

    init(dependencies: AppDependencies, onLogout: @escaping () -> Void) {
        self.dependencies = dependencies
        _viewModel = State(initialValue: HomeViewModel(
            repository: dependencies.subscriptionRepository,
            notificationScheduler: dependencies.notificationScheduler
        ))
        self.onLogout = onLogout
    }

    var body: some View {
        TabView {
            SummaryView(viewModel: viewModel)
                .tabItem { Label("Özet", systemImage: "house.fill") }

            SubscriptionsListView(viewModel: viewModel)
                .tabItem { Label("Abonelikler", systemImage: "list.bullet") }

            AnalysisView(
                subscriptions: viewModel.subscriptions,
                predictor: dependencies.remainingBalancePredictor
            )
            .tabItem { Label("Analiz", systemImage: "chart.line.uptrend.xyaxis") }

            SettingsView(
                subscriptions: viewModel.subscriptions,
                currentUserEmail: dependencies.authRepository.currentUser?.email,
                onLogout: onLogout
            )
            .tabItem { Label("Ayarlar", systemImage: "gearshape.fill") }
        }
        .tint(Colors.accent)
        .task(id: viewModel.reloadID) {
            await viewModel.start()
        }
    }
}

#Preview {
    MainTabView(dependencies: .live(), onLogout: {})
}
