// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import ExampleKit
import SwiftUI

#Preview("Signed in") {
    let tokens = SessionTokens(token: "token-1", fetchToken: { "token-2" })
    NavigationStack {
        AccountView(
            client: httpBinClient(tokens: tokens, [
                .request(.get, "bearer", respond: [.json(#"{"authenticated": true, "token": "token-1"}"#)]),
                .request(.get, "get", respond: [.json(#"{"headers": {"Accept": "application/json"}}"#)])
            ]),
            tokens: tokens
        )
    }
}

// Tap "Check session". The server rejects "expired" with 401, AuthMiddleware fetches "token-2" and sends the
// request again. The stub decides from the Authorization header, as a real server would.
#Preview("Expired token") {
    let tokens = SessionTokens(token: "expired", fetchToken: { "token-2" })
    NavigationStack {
        AccountView(
            client: httpBinClient(tokens: tokens, [
                .request(.get, "bearer", respond: { request in
                    request.value(forHTTPHeaderField: "Authorization") == "Bearer token-2"
                        ? .json(#"{"authenticated": true, "token": "token-2"}"#)
                        : .status(401)
                })
            ]),
            tokens: tokens
        )
    }
}
