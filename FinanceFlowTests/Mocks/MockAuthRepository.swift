import Foundation
@testable import FinanceFlow

final class MockAuthRepository: AuthRepositoryProtocol {
    var currentUser: AuthUser?
    var signInError: Error?
    var signUpError: Error?
    var resetPasswordError: Error?

    private(set) var signInCallCount = 0
    private(set) var resetPasswordEmails: [String] = []

    func observeAuthState() -> AsyncStream<AuthUser?> {
        AsyncStream { continuation in
            continuation.yield(currentUser)
            continuation.finish()
        }
    }

    func signIn(email: String, password: String) async throws {
        signInCallCount += 1
        if let signInError {
            throw signInError
        }
        currentUser = AuthUser(uid: "mock-uid", email: email)
    }

    func signUp(email: String, password: String) async throws {
        if let signUpError {
            throw signUpError
        }
        currentUser = AuthUser(uid: "mock-uid", email: email)
    }

    func signOut() throws {
        currentUser = nil
    }

    func resetPassword(email: String) async throws {
        if let resetPasswordError {
            throw resetPasswordError
        }
        resetPasswordEmails.append(email)
    }
}
