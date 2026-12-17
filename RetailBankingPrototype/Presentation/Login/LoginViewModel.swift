//
//  LoginViewModel.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation
import Observation

@MainActor
protocol SessionManaging: AnyObject {
    func signIn(_ session: AuthSession)
}

@MainActor
@Observable
final class LoginViewModel {
    var username = ""
    var password = ""
    private(set) var error: LocalizedStringResource?
    private(set) var isLoading = false
    private let useCase: any LoginUseCaseProtocol
    private let sessionManager: any SessionManaging

    init(useCase: any LoginUseCaseProtocol, sessionManager: any SessionManaging) {
        self.useCase = useCase
        self.sessionManager = sessionManager
    }

    func login() async {
        guard !isLoading else { return }
        let username = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !username.isEmpty, !password.isEmpty else {
            error = "Enter your username and password."
            password = ""
            return
        }
        // Keep the password in the form only until the login attempt begins.
        let submittedPassword = password
        password = ""
        error = nil
        isLoading = true
        defer { isLoading = false }
        do {
            let session = try await useCase.execute(username: username, password: submittedPassword)
            sessionManager.signIn(session)
        } catch {
            self.error = "Username or password is incorrect."
        }
    }
}
