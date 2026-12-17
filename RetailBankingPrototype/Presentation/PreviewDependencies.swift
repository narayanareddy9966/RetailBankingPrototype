//
//  PreviewDependencies.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

#if DEBUG
import Foundation

@MainActor
enum PreviewDependencies {
    static func makeAppState() -> AppState {
        AppState { makeHomeViewModel() }
    }

    static func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            profileUseCase: FetchCustomerProfileUseCase(repository: PreviewUserRepository()),
            accountsUseCase: FetchAccountsUseCase(repository: MockAccountRepository())
        )
    }

    static func makeLoginViewModel() -> LoginViewModel {
        AppDependencies.makeLoginViewModel(state: makeAppState())
    }
}

private struct PreviewUserRepository: UserRepository {
    func fetchCustomer() async throws -> User {
        User(
            id: 1,
            name: "Leanne Graham",
            username: "Bret",
            email: "Sincere@april.biz",
            phone: "1-770-736-8031",
            address: "Apt. 556, Kulas Light, Gwenborough, 92998-3874",
            company: "Romaguera-Crona"
        )
    }
}
#endif
