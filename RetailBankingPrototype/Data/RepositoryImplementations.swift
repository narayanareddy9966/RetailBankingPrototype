//
//  RepositoryImplementations.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation

/// Mirrors the remote JSON structure before mapping it to the domain model.
struct UserDTO: Decodable {
    struct Address: Decodable {
        let street: String
        let suite: String
        let city: String
        let zipcode: String
    }

    struct Company: Decodable {
        let name: String
    }

    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String
    let address: Address
    let company: Company

    func toUser() -> User {
        User(id: id, name: name, username: username, email: email, phone: phone,
             address: [address.suite, address.street, address.city, address.zipcode].joined(separator: ", "),
             company: company.name)
    }
}

struct MockAuthRepository: AuthRepository {
    func login(username: String, password: String) async throws -> AuthSession {
        guard username == "testuser", password == "Password123." else {
            throw BankingError.invalidCredentials
        }
        return AuthSession(username: username)
    }
}

struct RemoteUserRepository: UserRepository {
    let apiClient: any APIClientProtocol

    func fetchCustomer() async throws -> User {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else {
            throw BankingError.invalidResponse
        }
        let users = try await apiClient.request(URLRequest(url: url), as: [UserDTO].self)
        guard let user = users.first else { throw BankingError.noCustomer }
        return user.toUser()
    }
}

struct MockAccountRepository: AccountRepository {
    func fetchAccounts() async throws -> [BankAccount] {
        [
            BankAccount(id: "current", name: "Current Account", maskedNumber: "**** 1234", balance: 5250),
            BankAccount(id: "savings", name: "Savings Account", maskedNumber: "**** 5678", balance: 12750),
            BankAccount(id: "credit", name: "Credit Card", maskedNumber: "**** 9012", balance: 1200)
        ]
    }
}
