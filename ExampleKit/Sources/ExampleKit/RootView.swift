// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import SwiftUI

public struct RootView: View {
    @State private var services = Services()

    public init() {}

    public var body: some View {
        NavigationStack {
            List {
                NavigationLink("Pokédex") { PokemonView(client: services.pokeAPI) }
                NavigationLink("Feedback") { FeedbackView(client: services.httpBin) }
                NavigationLink("Account") { AccountView(client: services.httpBin, tokens: services.tokens) }
            }
            .navigationTitle("Endpoints")
        }
    }
}

/// The clients of the real app. Previews and tests build their own with `MockMiddleware`.
struct Services {
    let pokeAPI: Client
    let httpBin: Client
    let tokens: SessionTokens

    init() {
        // Before Endpoints 5, each API needed a `Session` and a `Client` type that overrode `encode` and
        // `validate`. Now one `Client` is configured with values: middleware wraps the network call and
        // validators check each response before it is parsed.
        pokeAPI = Client(
            baseURL: PokemonAPI.baseURL,
            middleware: [LoggingMiddleware()],
            // This is the default. Add your own ResponseValidator here, for example for a maintenance page.
            validators: [StatusCodeValidator()]
        )

        // httpbin issues no tokens. This stands in for the call that exchanges a refresh token.
        let tokens = SessionTokens(fetchToken: { "token-\(UUID().uuidString.prefix(8))" })
        self.tokens = tokens

        httpBin = Client(
            baseURL: HTTPBin.baseURL,
            middleware: [
                // The first middleware is the outermost.
                DefaultHeadersMiddleware(["Accept": "application/json", "X-Session-Id": UUID().uuidString]),
                AuthMiddleware(provider: tokens, onAuthenticationFailure: { _ in await tokens.signOut() }),
                // Logging comes after AuthMiddleware, so it sees the Authorization header that is sent and
                // the retry after a refresh. Authorization is redacted by default. The session id is added.
                LoggingMiddleware(
                    redactedHeaders: LoggingMiddleware.defaultRedactedHeaders.union(["X-Session-Id"])
                )
            ]
        )
    }
}
