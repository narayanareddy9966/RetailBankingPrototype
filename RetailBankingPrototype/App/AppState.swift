//
//  AppState.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class AppState: SessionManaging {
    private(set) var session: AuthSession?
    private(set) var homeViewModel: HomeViewModel?
    private let makeHomeViewModel: @MainActor () -> HomeViewModel

    init(makeHomeViewModel: @escaping @MainActor () -> HomeViewModel) {
        self.makeHomeViewModel = makeHomeViewModel
    }

    func signIn(_ session: AuthSession) {
        self.session = session
        homeViewModel = makeHomeViewModel()
    }

    func logout() {
        homeViewModel?.invalidate()
        homeViewModel = nil
        session = nil
    }
}

/// Composes the app's concrete dependencies at the application boundary.
@MainActor
enum AppDependencies {
    static func makeState() -> AppState {
        let users = RemoteUserRepository(apiClient: APIClient())
        let accounts = MockAccountRepository()
        return AppState {
            HomeViewModel(
                profileUseCase: FetchCustomerProfileUseCase(repository: users),
                accountsUseCase: FetchAccountsUseCase(repository: accounts)
            )
        }
    }

    static func makeLoginViewModel(state: any SessionManaging) -> LoginViewModel {
        LoginViewModel(useCase: LoginUseCase(repository: MockAuthRepository()), sessionManager: state)
    }
}

