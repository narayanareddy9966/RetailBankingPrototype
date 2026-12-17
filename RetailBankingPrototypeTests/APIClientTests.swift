//
//  APIClientTests.swift
//  RetailBankingPrototypeTests
//
//  Created by Narayana Reddy on 17/12/26.
//

import Foundation
import Testing
@testable import RetailBankingPrototype

private final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        do {
            guard let handler = Self.handler else {
                throw URLError(.unknown)
            }
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

@MainActor
@Suite(.serialized)
struct APIClientTests {
    private struct Example: Decodable, Equatable {
        let name: String
    }

    private let url = URL(string: "https://example.com/test")!

    private func makeClient() -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(session: URLSession(configuration: configuration))
    }

    @Test func decodesSuccessfulResponse() async throws {
        StubURLProtocol.handler = { request in
            #expect(request.url?.path == "/test")
            let response = try #require(HTTPURLResponse(url: request.url!, statusCode: 200,
                                                       httpVersion: nil, headerFields: nil))
            return (response, Data(#"{"name":"Example"}"#.utf8))
        }
        let result = try await makeClient().request(URLRequest(url: url), as: Example.self)
        #expect(result == Example(name: "Example"))
    }

    @Test func rejectsHTTPError() async throws {
        StubURLProtocol.handler = { request in
            let response = try #require(HTTPURLResponse(url: request.url!, statusCode: 500,
                                                       httpVersion: nil, headerFields: nil))
            return (response, Data())
        }
        do {
            _ = try await makeClient().request(URLRequest(url: url), as: Example.self)
            Issue.record("Expected an HTTP error")
        } catch BankingError.invalidResponse {
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func propagatesDecodingError() async throws {
        StubURLProtocol.handler = { request in
            let response = try #require(HTTPURLResponse(url: request.url!, statusCode: 200,
                                                       httpVersion: nil, headerFields: nil))
            return (response, Data("not JSON".utf8))
        }
        do {
            _ = try await makeClient().request(URLRequest(url: url), as: Example.self)
            Issue.record("Expected a decoding error")
        } catch is DecodingError {
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }
}
