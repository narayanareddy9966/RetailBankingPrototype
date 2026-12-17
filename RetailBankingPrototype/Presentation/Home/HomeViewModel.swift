//
//  HomeViewModel.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var customer: User?
    private(set) var accounts: [BankAccount] = []
    private(set) var isLoading = false
    private(set) var hasError = false
    private let profileUseCase: any FetchCustomerProfileUseCaseProtocol
    private let accountsUseCase: any FetchAccountsUseCaseProtocol
    private var isActive = true
    private var hasLoadedSuccessfully = false

    init(profileUseCase: any FetchCustomerProfileUseCaseProtocol, accountsUseCase: any FetchAccountsUseCaseProtocol) {
        self.profileUseCase = profileUseCase
        self.accountsUseCase = accountsUseCase
    }

    /// Loads once per authenticated session; refresh explicitly reloads the data.
    func loadIfNeeded() async {
        guard !hasLoadedSuccessfully else { return }
        await load()
    }

    func refresh() async {
        await load()
    }

    /// Discards session data and prevents in-flight requests from restoring it after logout.
    func invalidate() {
        isActive = false
        customer = nil
        accounts = []
    }

    private func load() async {
        guard isActive, !isLoading else { return }
        isLoading = true
        hasError = false
        defer { isLoading = false }
        do {
            async let fetchedCustomer = profileUseCase.execute()
            async let fetchedAccounts = accountsUseCase.execute()
            let (customer, accounts) = try await (fetchedCustomer, fetchedAccounts)
            // Logout or task cancellation may occur while either request is suspended.
            guard isActive, !Task.isCancelled else { return }
            self.customer = customer
            self.accounts = accounts
            hasLoadedSuccessfully = true
        } catch {
            guard isActive, !Task.isCancelled else { return }
            hasError = true
        }
    }
}
