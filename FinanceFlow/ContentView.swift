//
//  ContentView.swift
//  FinanceFlow
//  Created by HAVVA on 4.03.2026.
//

import SwiftUI
import FirebaseCore

struct ContentView: View {
    let dependencies: AppDependencies
    @State private var viewModel: LoginViewModel
    @State private var isLoggedIn = false
    @State private var showRegister = false

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _viewModel = State(initialValue: LoginViewModel(repository: dependencies.authRepository))
    }

    var body: some View {
        if isLoggedIn {
            MainTabView(
                dependencies: dependencies,
                onLogout: { try? dependencies.authRepository.signOut() }
            )
        } else {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)

                    Text("FinanceFlow")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)

                    Text("Aboneliklerini akıllıca yönet")
                        .foregroundColor(.white.opacity(0.8))

                    Spacer()

                    VStack(spacing: 16) {
                        TextField("E-posta", text: $viewModel.email)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)

                        SecureField("Şifre", text: $viewModel.password)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                            .foregroundColor(.white)

                        if let message = viewModel.errorMessage {
                            Text(message)
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                        if viewModel.resetEmailSent {
                            Text("Şifre sıfırlama e-postası gönderildi")
                                .foregroundColor(.white)
                                .font(.caption)
                        }
                        Button {
                            Task { await viewModel.signIn() }
                        } label: {
                            Text("Giriş Yap")
                                .font(.headline)
                                .foregroundColor(.blue)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                        }

                        Button("Şifremi Unuttum") {
                            Task { await viewModel.resetPassword() }
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .font(.caption)

                        Button("Hesabın yok mu? Kayıt Ol") {
                            showRegister = true
                        }
                        .foregroundColor(.white)
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .sheet(isPresented: $showRegister) {
                RegisterView(repository: dependencies.authRepository, onDismiss: { showRegister = false })
            }
            .task {
                guard FirebaseApp.app() != nil else { return }
                for await user in dependencies.authRepository.observeAuthState() {
                    isLoggedIn = user != nil
                }
            }
        }
    }
}

#Preview {
    ContentView(dependencies: .live())
}
