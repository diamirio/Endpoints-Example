// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import Foundation
import Testing
@testable import ExampleKit

@MainActor
struct FeedbackTests {
    @Test func sendsTheFeedbackAsAJSONBody() async throws {
        let (client, mock) = makeClient(
            baseURL: HTTPBin.baseURL,
            stubs: [.request(.post, "post", respond: { request in
                // Echo the body like httpbin does.
                .json(#"{"json": \#(String(decoding: request.httpBody ?? Data(), as: UTF8.self))}"#)
            })]
        )
        let model = FeedbackViewModel(client: client)

        await model.send(author: "Ada", message: "Hello")

        #expect(model.state == .sent("Hello"))
        let request = try #require(await mock.requests.first)
        #expect(request.httpMethod == "POST")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        let body = try JSONDecoder().decode(Feedback.self, from: try #require(request.httpBody))
        #expect(body == Feedback(author: "Ada", message: "Hello"))
    }

    @Test func showsAServerError() async {
        let (client, _) = makeClient(
            baseURL: HTTPBin.baseURL,
            stubs: [.request(.post, "post", respond: [.status(500)])]
        )
        let model = FeedbackViewModel(client: client)

        await model.send(author: "Ada", message: "Hello")

        guard case .failed = model.state else {
            Issue.record("Expected a failure, got \(model.state)")
            return
        }
    }
}
