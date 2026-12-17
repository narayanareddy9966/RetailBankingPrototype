//
//  Repositories.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation

protocol AuthRepository {
    func login(username: String, password: String) async throws -> AuthSession
}

protocol UserRepository {
    func fetchCustomer() async throws -> User
}

protocol AccountRepository {
    func fetchAccounts() async throws -> [BankAccount]
}

@MainActor
protocol LoginUseCaseProtocol {
    func execute(username: String, password: String) async throws -> AuthSession
}

@MainActor
protocol FetchCustomerProfileUseCaseProtocol {
    func execute() async throws -> User
}

@MainActor
protocol FetchAccountsUseCaseProtocol {
    func execute() async throws -> [BankAccount]
}

struct LoginUseCase: LoginUseCaseProtocol {
    let repository: any AuthRepository

    func execute(username: String, password: String) async throws -> AuthSession {
        try await repository.login(username: username, password: password)
    }
}

struct FetchCustomerProfileUseCase: FetchCustomerProfileUseCaseProtocol {
    let repository: any UserRepository

    func execute() async throws -> User {
        try await repository.fetchCustomer()
    }
}

struct FetchAccountsUseCase: FetchAccountsUseCaseProtocol {
    let repository: any AccountRepository

    func execute() async throws -> [BankAccount] {
        try await repository.fetchAccounts()
    }
}
