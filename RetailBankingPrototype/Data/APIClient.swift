//
//  APIClient.swift
//  RetailBankingPrototype
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation

/// Sends an HTTP request and decodes a successful response into the requested type.
@MainActor
protocol APIClientProtocol {
    func request<Response: Decodable>(_ request: URLRequest, as type: Response.Type) async throws -> Response
}

struct APIClient: APIClientProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func request<Response: Decodable>(_ request: URLRequest, as type: Response.Type) async throws -> Response {
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
            throw BankingError.invalidResponse
        }
        return try JSONDecoder().decode(type, from: data)
    }
}
