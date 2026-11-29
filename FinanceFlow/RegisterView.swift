//
//  RegisterView.swift
//  FinanceFlow
//
//  Created by HAVVA on 4.03.2026.
//

import SwiftUI

struct RegisterView: View {
    @State private var viewModel: RegisterViewModel
    var onDismiss: () -> Void

    init(repository: AuthRepositoryProtocol, onDismiss: @escaping () -> Void) {
        _viewModel = State(initialValue: RegisterViewModel(repository: repository))
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Kayıt Ol")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)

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

                SecureField("Şifre Tekrar", text: $viewModel.confirmPassword)
                    .padding()
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(12)
                    .foregroundColor(.white)

                if let message = viewModel.errorMessage {
                    Text(message)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                Button {
                    Task {
                        if await viewModel.register() {
                            onDismiss()
                        }
                    }
                } label: {
                    Text("Kayıt Ol")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }

                Button("Zaten hesabın var mı? Giriş Yap") {
                    onDismiss()
                }
                .foregroundColor(.white)
            }
            .padding(.horizontal, 24)
        }
    }
}

#Preview {
    RegisterView(repository: AppDependencies.live().authRepository, onDismiss: {})
}
