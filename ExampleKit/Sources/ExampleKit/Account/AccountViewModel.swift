// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

@MainActor
final class AccountViewModel: ObservableObject {
    @Published private(set) var token: String?
    @Published private(set) var output = ""

    private let client: Client
    private let tokens: SessionTokens

    init(client: Client, tokens: SessionTokens) {
        self.client = client
        self.tokens = tokens
    }

    func refreshState() async {
        token = try? await tokens.currentToken()
    }

    func signIn() async {
        do {
            try await tokens.signIn()
            output = "Signed in."
        } catch {
            output = error.localizedDescription
        }
        await refreshState()
    }

    func signOut() async {
        await tokens.signOut()
        output = "Signed out."
        await refreshState()
    }

    func checkSession() async {
        await run {
            let status = try await self.client.send(GetSessionStatus()).value
            return "The server accepted the token \(status.token)."
        }
    }

    func callPublicEndpoint() async {
        await run {
            let info = try await self.client.send(GetPublicInfo()).value
            let sent = info.headers["Authorization"] != nil
            return sent ? "The request carried a token." : "The request carried no token."
        }
    }

    private func run(_ work: () async throws -> String) async {
        do {
            output = try await work()
        } catch is CancellationError {
            return
        } catch {
            // EndpointsError is a LocalizedError, so its description is enough for this screen.
            output = "Failed: \(error.localizedDescription)"
        }
        await refreshState()
    }
}
