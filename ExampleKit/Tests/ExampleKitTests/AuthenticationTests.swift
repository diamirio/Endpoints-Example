// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import Foundation
import Testing
@testable import ExampleKit

struct AuthenticationTests {
    /// The stub answers like a server that accepts only the token "fresh".
    private let server = MockStub.request(.get, "bearer", respond: { request in
        request.value(forHTTPHeaderField: "Authorization") == "Bearer fresh"
            ? .json(#"{"authenticated": true, "token": "fresh"}"#)
            : .status(401)
    })

    @Test func refreshesAnExpiredTokenOnceForRequestsThatFailTogether() async throws {
        let refreshes = Counter()
        let tokens = SessionTokens(token: "expired", fetchToken: {
            await refreshes.increment()
            try await Task.sleep(nanoseconds: 50_000_000) // long enough for the other requests to fail meanwhile
            return "fresh"
        })
        // AuthMiddleware comes first and the mock last, as in the app.
        let (client, _) = makeClient(
            baseURL: HTTPBin.baseURL,
            middleware: [AuthMiddleware(provider: tokens)],
            stubs: [server]
        )

        let statusCodes = try await withThrowingTaskGroup(of: Int.self) { group in
            for _ in 0 ..< 5 {
                group.addTask { try await client.send(GetSessionStatus()).statusCode }
            }
            return try await group.reduce(into: []) { $0.append($1) }
        }

        #expect(statusCodes == Array(repeating: 200, count: 5))
        #expect(await refreshes.value == 1)
        #expect(try await tokens.currentToken() == "fresh")
    }

    @Test func aPublicCallCarriesNoTokenAndNeverRefreshes() async throws {
        let refreshes = Counter()
        let tokens = SessionTokens(token: "expired", fetchToken: {
            await refreshes.increment()
            return "fresh"
        })
        let (client, mock) = makeClient(
            baseURL: HTTPBin.baseURL,
            middleware: [AuthMiddleware(provider: tokens)],
            stubs: [.request(.get, "get", respond: [.json(#"{"headers": {}}"#)])]
        )

        _ = try await client.send(GetPublicInfo())

        #expect(await mock.requests.first?.value(forHTTPHeaderField: "Authorization") == nil)
        #expect(await refreshes.value == 0)
    }

    @Test func aSignedOutUserIsNotRefreshed() async throws {
        let refreshes = Counter()
        let tokens = SessionTokens(token: nil, fetchToken: {
            await refreshes.increment()
            return "fresh"
        })
        let (client, _) = makeClient(
            baseURL: HTTPBin.baseURL,
            middleware: [AuthMiddleware(provider: tokens)],
            stubs: [server]
        )

        await #expect(throws: EndpointsError.self) {
            try await client.send(GetSessionStatus())
        }
        #expect(await refreshes.value == 0)
    }

    @Test func aSecondRejectionIsReportedAsAStatusError() async throws {
        let tokens = SessionTokens(token: "expired", fetchToken: { "still-wrong" })
        let (client, _) = makeClient(
            baseURL: HTTPBin.baseURL,
            middleware: [AuthMiddleware(provider: tokens)],
            stubs: [server]
        )

        do {
            _ = try await client.send(GetSessionStatus())
            Issue.record("Expected the request to fail")
        } catch let error as EndpointsError {
            guard case .status = error.reason else {
                Issue.record("Expected .status, got \(error.reason)")
                return
            }
            #expect(error.statusCode == 401)
        }
    }
}
