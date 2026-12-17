// Copyright © 2026 DIAMIR. All Rights Reserved.

import Foundation

/// httpbin.org is a public service that echoes requests, so the Feedback and Account screens need no account.
public enum HTTPBin {
    // The trailing slash keeps the base URL consistent with every other client. Its paths are relative: "post", "get".
    public static let baseURL = URL(string: "https://httpbin.org/")!
}
