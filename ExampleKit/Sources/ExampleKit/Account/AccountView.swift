// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import SwiftUI

/// Calls an endpoint that needs a token and one that does not.
public struct AccountView: View {
    @StateObject private var model: AccountViewModel

    public init(client: Client, tokens: SessionTokens) {
        _model = StateObject(wrappedValue: AccountViewModel(client: client, tokens: tokens))
    }

    public var body: some View {
        Form {
            Section("Session") {
                LabeledContent("Token", value: model.token ?? "none")
                Button("Sign in") { Task { await model.signIn() } }
                Button("Sign out") { Task { await model.signOut() } }
            }
            Section("Requests") {
                Button("Check session (needs a token)") { Task { await model.checkSession() } }
                Button("Call public endpoint") { Task { await model.callPublicEndpoint() } }
            }
            if !model.output.isEmpty {
                Section("Result") { Text(model.output) }
            }
        }
        .navigationTitle("Account")
        .task { await model.refreshState() }
    }
}
