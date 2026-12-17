// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

/// Stores the access token and fetches a new one when the server rejects it.
///
/// `AuthMiddleware` makes the refresh single flight. When several requests fail with 401 at the same
/// time, it calls `refreshToken` once and lets the others wait for the result. This actor therefore
/// needs no task cache of its own.
public actor SessionTokens: TokenProvider {
    private var token: String?
    private let fetchToken: @Sendable () async throws -> String

    /// - Parameter fetchToken: Gets a new access token. A real app exchanges the refresh token from
    ///   the keychain here. Send that request outside the client that uses `AuthMiddleware`, or mark
    ///   its call `[.noAuthentication]`, otherwise a rejected refresh waits for itself.
    public init(token: String? = nil, fetchToken: @escaping @Sendable () async throws -> String) {
        self.token = token
        self.fetchToken = fetchToken
    }

    public func currentToken() async throws -> String? {
        token
    }

    public func refreshToken(replacing _: String?) async throws -> String {
        try await signIn()
    }

    @discardableResult
    func signIn() async throws -> String {
        let fresh = try await fetchToken()
        token = fresh
        return fresh
    }

    func signOut() {
        token = nil
    }
}
