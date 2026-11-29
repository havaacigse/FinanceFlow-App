import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) var dismiss
    @State private var viewModel: ProfileViewModel

    init(subscriptions: [Subscription], currentUserEmail: String?) {
        _viewModel = State(initialValue: ProfileViewModel(subscriptions: subscriptions, currentUserEmail: currentUserEmail))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding(.horizontal)

                // Profil
                VStack(spacing: 8) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text("Merhaba, \(viewModel.userName)!")
                        .font(.title2).bold()

                    Text("\(viewModel.subscriptions.count) aktif abonelik")
                        .foregroundColor(.gray)
                }
                .padding()

                // Özet kartlar
                HStack(spacing: 12) {
                    VStack(spacing: 4) {
                        Text("Aylık")
                            .font(.caption).foregroundColor(.gray)
                        Text(viewModel.monthlyTotal.formattedAsCurrency())
                            .font(.title3).bold().foregroundColor(.blue)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)

                    VStack(spacing: 4) {
                        Text("Yıllık")
                            .font(.caption).foregroundColor(.gray)
                        Text(viewModel.yearlyTotal.formattedAsCurrency())
                            .font(.title3).bold().foregroundColor(.purple)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.horizontal)

                // En pahalı abonelik
                if let mostExpensive = viewModel.mostExpensive {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("En Pahalı Abonelik")
                            .font(.headline)
                        HStack {
                            Text(mostExpensive.name)
                            Spacer()
                            Text(mostExpensive.price.formattedAsCurrency())
                                .foregroundColor(.red)
                        }
                    }
                    .padding()
                    .background(Color.red.opacity(0.05))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                // Kategori dağılımı
                VStack(alignment: .leading, spacing: 12) {
                    Text("Kategori Dağılımı")
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(viewModel.categoryDistribution, id: \.category) { item in
                        HStack {
                            Text(item.category.rawValue)
                            Spacer()
                            Text(item.total.formattedAsCurrency())
                                .foregroundColor(.blue)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                .padding(.horizontal)
            }
            .padding(.top)
        }
    }
}

#Preview {
    ProfileView(subscriptions: [], currentUserEmail: nil)
}
