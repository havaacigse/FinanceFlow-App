import SwiftUI

struct SubscriptionsListView: View {
    var viewModel: HomeViewModel
    @State private var showAddSubscription = false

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
                } else if viewModel.subscriptions.isEmpty {
                    VStack(spacing: Metrics.Spacing.sm) {
                        Image(systemName: "creditcard")
                            .font(.largeTitle)
                            .foregroundColor(Colors.textSecondary)
                        Text("Henüz abonelik eklemedin")
                            .typography(.secondary)
                            .foregroundColor(Colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.subscriptions) { sub in
                            NavigationLink(destination: SubscriptionDetailView(
                                id: sub.id,
                                viewModel: viewModel
                            )) {
                                ListRow(
                                    title: sub.name,
                                    subtitle: sub.category.rawValue,
                                    amount: sub.price,
                                    amountSuffix: sub.billingCycle.shortSuffix,
                                    icon: .systemImage(sub.category.icon),
                                    tintColor: Colors.categoryColor(for: sub.category)
                                )
                            }
                            .listRowBackground(Colors.surface)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let sub = viewModel.subscriptions[index]
                                Task { await viewModel.delete(sub) }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(Colors.background)
                }
            }
            .background(Colors.background)
            .navigationTitle("Abonelikler")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddSubscription = true }) {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("addSubscriptionButton")
                }
            }
            .sheet(isPresented: $showAddSubscription) {
                AddSubscriptionView(
                    onSave: { subscription in
                        Task { await viewModel.save(subscription) }
                    },
                    onDismiss: { showAddSubscription = false }
                )
            }
            .alert(
                "Hata",
                isPresented: Binding(
                    get: { viewModel.actionErrorMessage != nil },
                    set: { isPresented in
                        if !isPresented { viewModel.actionErrorMessage = nil }
                    }
                )
            ) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(viewModel.actionErrorMessage ?? "")
            }
        }
    }
}

#Preview("Açık Mod") {
    SubscriptionsListView(viewModel: HomeViewModel(
        repository: AppDependencies.live().subscriptionRepository,
        notificationScheduler: AppDependencies.live().notificationScheduler
    ))
    .preferredColorScheme(.light)
}

#Preview("Koyu Mod") {
    SubscriptionsListView(viewModel: HomeViewModel(
        repository: AppDependencies.live().subscriptionRepository,
        notificationScheduler: AppDependencies.live().notificationScheduler
    ))
    .preferredColorScheme(.dark)
}
