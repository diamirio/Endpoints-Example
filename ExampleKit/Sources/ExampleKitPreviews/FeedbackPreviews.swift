// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import ExampleKit
import SwiftUI

#Preview("Feedback") {
    NavigationStack {
        FeedbackView(client: httpBinClient(tokens: SessionTokens(fetchToken: { "token" }), [
            // A stub can compute its answer from the request. This one echoes the JSON body like httpbin does.
            .request(.post, "post", respond: { request in
                let sent = request.httpBody.flatMap { String(data: $0, encoding: .utf8) } ?? "null"
                return .json(#"{"json": \#(sent)}"#)
            })
        ]))
    }
}
