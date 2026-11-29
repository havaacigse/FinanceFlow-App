import Foundation
import Observation

@MainActor
@Observable
final class RegisterViewModel {
    var email = ""
    var password = ""
    var confirmPassword = ""
    var errorMessage: String?

    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }

    func register() async -> Bool {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "E-posta ve şifre boş olamaz"
            return false
        }
        guard password == confirmPassword else {
            errorMessage = "Şifreler eşleşmiyor"
            return false
        }
        errorMessage = nil
        do {
            try await repository.signUp(email: email, password: password)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
