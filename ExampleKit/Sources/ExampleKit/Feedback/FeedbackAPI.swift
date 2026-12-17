// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

struct Feedback: Codable, Sendable, Equatable {
    let author: String
    let message: String
}

/// httpbin answers a POST with the request it received. The body that was sent is in `json`.
struct Echo<Value: Decodable & Sendable>: Decodable, Sendable {
    let json: Value
}

struct SendFeedback: Call {
    typealias Parser = JSONParser<Echo<Feedback>>

    private let body: JSONEncodedBody

    // `JSONEncodedBody(encodable:)` throws when the value cannot be encoded. The call encodes in `init`,
    // so the error surfaces where the call is made, and `request` stays a plain property.
    init(feedback: Feedback) throws {
        body = try JSONEncodedBody(encodable: feedback)
    }

    var request: URLRequestEncodable {
        Request(.post, "post", body: body)
    }
}
