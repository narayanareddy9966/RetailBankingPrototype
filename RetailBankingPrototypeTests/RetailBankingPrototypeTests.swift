//
//  RetailBankingPrototypeTests.swift
//  RetailBankingPrototypeTests
//
//  Created by Narayana Reddy on 17/12/26.
//
import Foundation
import Testing
@testable import RetailBankingPrototype

private let sampleUser = User(id: 1, name: "Narayana Reddy", username: "narayana",
                              email: "pnreddy9966@gmail.com", phone: "99962989966",
                              address: "Example address", company: "Nisum")

private struct AuthStub: AuthRepository {
    func login(username: String, password: String) async throws -> AuthSession {
        guard username == "narayana", password == "Reddy9966" else {
            throw BankingError.invalidCredentials
        }
        return AuthSession(username: username)
    }
}

@MainActor
private final class UserStub: UserRepository {
    var calls = 0
    var shouldFail = false
    var continuation: CheckedContinuation<User, any Error>?
    var suspend = false

    func fetchCustomer() async throws -> User {
        calls += 1
        if shouldFail { throw BankingError.invalidResponse }
        if suspend {
            return try await withCheckedThrowingContinuation { continuation = $0 }
        }
        return sampleUser
    }
}

private struct AccountStub: AccountRepository {
    func fetchAccounts() async throws -> [BankAccount] {
        [BankAccount(id: "current", name: "Current Account", maskedNumber: "**** 1234", balance: 5250)]
    }
}

@MainActor
private final class SessionSpy: SessionManaging {
    private(set) var session: AuthSession?

    func signIn(_ session: AuthSession) {
        self.session = session
    }
}

@MainActor
private struct LoginUseCaseStub: LoginUseCaseProtocol {
    let result: AuthSession

    func execute(username: String, password: String) async throws -> AuthSession {
        result
    }
}

@MainActor
@Suite struct LoginViewModelTests {
    @Test func loginUsesInjectedInterfaces() async {
        let session = AuthSession(username: "example")
        let manager = SessionSpy()
        let model = LoginViewModel(useCase: LoginUseCaseStub(result: session), sessionManager: manager)
        model.username = "example"
        model.password = "password"

        await model.login()

        #expect(manager.session == session)
        #expect(model.error == nil)
    }

    private func makeModel() -> (LoginViewModel, AppState) {
        let state = AppState {
            HomeViewModel(profileUseCase: FetchCustomerProfileUseCase(repository: UserStub()),
                          accountsUseCase: FetchAccountsUseCase(repository: AccountStub()))
        }
        return (LoginViewModel(useCase: LoginUseCase(repository: AuthStub()), sessionManager: state), state)
    }

    @Test func emptyFieldsShowValidation() async {
        let (model, state) = makeModel()
        await model.login()
        #expect(model.error != nil)
        #expect(state.session == nil)
    }

    @Test func invalidCredentialsShowError() async {
        let (model, state) = makeModel()
        model.username = "narayana"
        model.password = "wrong"
        await model.login()
        #expect(model.error != nil)
        #expect(model.password.isEmpty)
        #expect(state.session == nil)
    }

    @Test func validCredentialsAuthenticate() async {
        let (model, state) = makeModel()
        model.username = "narayana"
        model.password = "Reddy9966"
        await model.login()
        #expect(state.session == AuthSession(username: "narayana"))
        #expect(model.password.isEmpty)
        #expect(model.error == nil)
    }
}

@MainActor
@Suite struct HomeViewModelTests {
    private func makeModel(_ users: UserStub) -> HomeViewModel {
        HomeViewModel(profileUseCase: FetchCustomerProfileUseCase(repository: users),
                      accountsUseCase: FetchAccountsUseCase(repository: AccountStub()))
    }

    @Test func loadsCustomerAndAccountsOnlyOnceOnReappearance() async {
        let users = UserStub()
        let model = makeModel(users)
        await model.loadIfNeeded()
        await model.loadIfNeeded()
        #expect(model.customer == sampleUser)
        #expect(model.accounts.count == 1)
        #expect(users.calls == 1)
        #expect(!model.hasError)
    }

    @Test func failureAndRetryRecovery() async {
        let users = UserStub()
        users.shouldFail = true
        let model = makeModel(users)
        await model.loadIfNeeded()
        #expect(model.hasError)
        #expect(model.customer == nil)
        users.shouldFail = false
        await model.refresh()
        #expect(!model.hasError)
        #expect(model.customer == sampleUser)
        #expect(users.calls == 2)
    }

    @Test func logoutDiscardsInFlightResult() async {
        let users = UserStub()
        users.suspend = true
        let state = AppState { makeModel(users) }
        state.signIn(AuthSession(username: "narayana"))
        let model = try! #require(state.homeViewModel)
        let task = Task { await model.loadIfNeeded() }
        while users.continuation == nil { await Task.yield() }
        state.logout()
        users.continuation?.resume(returning: sampleUser)
        await task.value
        #expect(state.session == nil)
        #expect(state.homeViewModel == nil)
        #expect(model.customer == nil)
        #expect(model.accounts.isEmpty)
    }
}
