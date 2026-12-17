// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import Foundation
@testable import ExampleKit

// Every client in these tests ends with a MockMiddleware, whose default is to fail on a request that no stub
// matches. A test that forgets a stub fails instead of reaching the network.

func makeClient(baseURL: URL, middleware: [any Middleware] = [], stubs: [MockStub]) -> (Client, MockMiddleware) {
    let mock = MockMiddleware(stubs)
    return (Client(baseURL: baseURL, middleware: middleware + [mock]), mock)
}

/// Counts how often something happened. Used to count token refreshes across concurrent requests.
actor Counter {
    private(set) var value = 0

    func increment() {
        value += 1
    }
}
