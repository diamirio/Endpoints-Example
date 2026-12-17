// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import SwiftUI

/// Posts a JSON body. It shows a call that is created with `try`.
public struct FeedbackView: View {
    @StateObject private var model: FeedbackViewModel
    @State private var author = ""
    @State private var message = ""

    public init(client: Client) {
        _model = StateObject(wrappedValue: FeedbackViewModel(client: client))
    }

    public var body: some View {
        Form {
            Section {
                TextField("Your name", text: $author)
                TextField("Message", text: $message, axis: .vertical)
                Button("Send") {
                    Task { await model.send(author: author, message: message) }
                }
                .disabled(author.isEmpty || message.isEmpty || model.state == .sending)
            }
            switch model.state {
            case .idle:
                EmptyView()
            case .sending:
                ProgressView()
            case let .sent(text):
                Section("The server received") { Text(text) }
            case let .failed(text):
                Text(text).foregroundStyle(.red)
            }
        }
        .navigationTitle("Feedback")
    }
}
