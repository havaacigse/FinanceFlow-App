import Foundation

protocol AuthRepositoryProtocol {
    var currentUser: AuthUser? { get }
    func observeAuthState() -> AsyncStream<AuthUser?>
    func signIn(email: String, password: String) async throws
    func signUp(email: String, password: String) async throws
    func signOut() throws
    func resetPassword(email: String) async throws
}
