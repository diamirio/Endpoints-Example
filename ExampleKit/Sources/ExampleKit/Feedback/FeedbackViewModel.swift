// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

@MainActor
final class FeedbackViewModel: ObservableObject {
    enum State: Equatable {
        case idle
        case sending
        case sent(String)
        case failed(String)
    }

    @Published private(set) var state = State.idle

    private let client: Client

    init(client: Client) {
        self.client = client
    }

    func send(author: String, message: String) async {
        state = .sending
        do {
            let call = try SendFeedback(feedback: Feedback(author: author, message: message))
            let response = try await client.send(call)
            state = .sent(response.value.json.message)
        } catch is CancellationError {
            state = .idle
        } catch {
            // This is an EndpointsError from `send`, or the EncodingError that `SendFeedback.init` throws.
            // Both are LocalizedError, so their description is enough for this screen.
            state = .failed(error.localizedDescription)
        }
    }
}
