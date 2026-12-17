// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import SwiftUI

/// Looks up a Pokémon by name. It shows a call with a snake case response and a readable API error.
public struct PokemonView: View {
    @StateObject private var model: PokemonViewModel
    @State private var name = "pikachu"

    // The screen gets its client from outside, so a preview or a test can pass one with a mock.
    public init(client: Client) {
        _model = StateObject(wrappedValue: PokemonViewModel(client: client))
    }

    public var body: some View {
        Form {
            Section {
                TextField("Name", text: $name)
                    .onSubmit(search)
                Button("Look up", action: search)
            }
            Section("Result") {
                result
            }
        }
        .navigationTitle("Pokédex")
        .task { await model.load(name: name) }
    }

    @ViewBuilder
    private var result: some View {
        switch model.state {
        case .idle:
            Text("Enter a name.").foregroundStyle(.secondary)
        case .loading:
            ProgressView()
        case let .loaded(pokemon, statusCode):
            LabeledContent("Name", value: pokemon.name.capitalized)
            LabeledContent("Number", value: "#\(pokemon.id)")
            LabeledContent("Base experience", value: pokemon.baseExperience.map(String.init) ?? "unknown")
            LabeledContent("Height", value: "\(pokemon.height) dm")
            LabeledContent("Weight", value: "\(pokemon.weight) hg")
            Text("HTTP \(statusCode)").font(.caption).foregroundStyle(.secondary)
        case let .failed(message):
            Text(message).foregroundStyle(.red)
        }
    }

    private func search() {
        Task { await model.load(name: name) }
    }
}
