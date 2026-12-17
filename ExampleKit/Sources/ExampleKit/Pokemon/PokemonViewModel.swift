// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

@MainActor
final class PokemonViewModel: ObservableObject {
    enum State: Equatable {
        case idle
        case loading
        case loaded(Pokemon, statusCode: Int)
        case failed(String)
    }

    @Published private(set) var state = State.idle

    private let client: Client

    init(client: Client) {
        self.client = client
    }

    func load(name: String) async {
        let name = name.trimmingCharacters(in: .whitespaces).lowercased()
        guard !name.isEmpty else { return }

        state = .loading
        do {
            let response = try await client.send(GetPokemon(name: name))
            state = .loaded(response.value, statusCode: response.statusCode)
        } catch is CancellationError {
            // The task was cancelled, for example because the screen went away. There is no message to show.
            state = .idle
        } catch let error as EndpointsError {
            state = .failed(message(for: error))
        } catch {
            // `send` uses plain `throws`, so the compiler needs this catch. It never runs for a Client.
            state = .failed("Something unexpected went wrong.")
        }
    }

    /// Every case is listed, so a new reason in Endpoints is a compile error here instead of a silent default.
    private func message(for error: EndpointsError) -> String {
        switch error.reason {
        case .status:
            // The client validates before it parses, so the call's parser never sees an error response.
            // The error still carries the body, and `decodeBody` reads it with the same snake case rules.
            if let body = try? error.decodeBody(PokemonAPIError.self) {
                return "PokeAPI answered \(body.status): \(body.message)"
            }
            return "The server answered \(error.statusCode ?? 0)."
        case let .transport(urlError):
            return urlError.code == .notConnectedToInternet
                ? "You are offline."
                : "The network failed (\(urlError.code.rawValue))."
        case .parsing:
            return "The response was not in the expected format."
        case .encoding, .invalidResponse, .validation, .middleware:
            return "The request could not be completed."
        }
    }
}
