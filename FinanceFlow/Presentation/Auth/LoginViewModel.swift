import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    var errorMessage: String?
    var resetEmailSent = false

    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    func signIn() async {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "E-posta ve şifre boş olamaz"
            return
        }
        errorMessage = nil
        do {
            try await repository.signIn(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetPassword() async {
        guard !email.isEmpty else {
            errorMessage = "Şifre sıfırlamak için e-posta girin"
            return
        }
        do {
            try await repository.resetPassword(email: email)
            errorMessage = nil
            resetEmailSent = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
