// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import ExampleKit
import Foundation

// These helpers build real clients whose network is a MockMiddleware, so a preview never leaves the process.
// The mock is the last middleware. Everything before it, such as AuthMiddleware, runs as it does in the app.

func pokeAPIClient(_ stubs: [MockStub]) -> Client {
    Client(baseURL: PokemonAPI.baseURL, middleware: [MockMiddleware(stubs)])
}

func httpBinClient(tokens: SessionTokens, _ stubs: [MockStub]) -> Client {
    Client(
        baseURL: HTTPBin.baseURL,
        middleware: [AuthMiddleware(provider: tokens), MockMiddleware(stubs)]
    )
}
