// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

/// httpbin answers `GET bearer` with 200 for any bearer token and with 401 for a request without one.
struct SessionStatus: Decodable, Sendable, Equatable {
    let authenticated: Bool
    let token: String
}

/// A call that needs a token. `AuthMiddleware` adds it.
struct GetSessionStatus: Call {
    typealias Parser = JSONParser<SessionStatus>

    var request: URLRequestEncodable { Request(.get, "bearer") }
}

/// httpbin answers `GET get` with the headers it received.
struct ReceivedRequest: Decodable, Sendable {
    let headers: [String: String]
}

/// A public endpoint. The middleware sends it without a token and never refreshes after it.
struct GetPublicInfo: Call {
    typealias Parser = JSONParser<ReceivedRequest>

    var request: URLRequestEncodable { Request(.get, "get") }
    var attributes: RequestAttributes { [.noAuthentication] }
}
