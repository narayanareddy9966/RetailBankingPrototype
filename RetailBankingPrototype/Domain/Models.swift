//
//  Models.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation

struct User: Equatable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String
    let address: String
    let company: String
}

struct BankAccount: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let maskedNumber: String
    let balance: Decimal
}

struct AuthSession: Equatable, Sendable {
    let username: String
}

enum BankingError: Error {
    case invalidCredentials
    case invalidResponse
    case noCustomer
}
