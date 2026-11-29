//
//  LoginViewModelTests.swift
//  FinanceFlowTests
//

import Foundation
import Testing
@testable import FinanceFlow

private struct SampleAuthError: Error {}

@MainActor
struct LoginViewModelTests {

    @Test
    func signInWithEmptyFieldsSetsErrorWithoutCallingRepository() async {
        let repository = MockAuthRepository()
        let viewModel = LoginViewModel(repository: repository)

        await viewModel.signIn()

        #expect(viewModel.errorMessage != nil)
        #expect(repository.signInCallCount == 0)
    }

    @Test
    func signInSuccessClearsErrorMessage() async {
        let repository = MockAuthRepository()
        let viewModel = LoginViewModel(repository: repository)
        viewModel.email = "test@example.com"
        viewModel.password = "sifre123"

        await viewModel.signIn()

        #expect(viewModel.errorMessage == nil)
        #expect(repository.signInCallCount == 1)
    }

    @Test
    func signInFailureSetsErrorMessage() async {
        let repository = MockAuthRepository()
        repository.signInError = SampleAuthError()
        let viewModel = LoginViewModel(repository: repository)
        viewModel.email = "test@example.com"
        viewModel.password = "sifre123"

        await viewModel.signIn()

        #expect(viewModel.errorMessage != nil)
    }

    @Test
    func resetPasswordWithEmptyEmailSetsError() async {
        let repository = MockAuthRepository()
        let viewModel = LoginViewModel(repository: repository)

        await viewModel.resetPassword()

        #expect(viewModel.errorMessage != nil)
        #expect(repository.resetPasswordEmails.isEmpty)
    }

    @Test
    func resetPasswordSuccessSetsResetEmailSent() async {
        let repository = MockAuthRepository()
        let viewModel = LoginViewModel(repository: repository)
        viewModel.email = "test@example.com"

        await viewModel.resetPassword()

        #expect(viewModel.resetEmailSent == true)
        #expect(repository.resetPasswordEmails == ["test@example.com"])
    }
}
