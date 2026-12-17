// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import Foundation
import Testing
@testable import ExampleKit

@MainActor
struct PokemonTests {
    // Raw snake case JSON from the real API. `MockResponse.json(model)` would encode camel case keys and
    // skip the conversion that this test is about.
    private let pikachuJSON = #"{"id": 25, "name": "pikachu", "base_experience": 112, "height": 4, "weight": 60}"#

    @Test func decodesSnakeCaseKeysAndResolvesBelowTheBasePath() async throws {
        let (client, mock) = makeClient(
            baseURL: PokemonAPI.baseURL,
            stubs: [.request(.get, "pokemon/pikachu", respond: [.json(pikachuJSON)])]
        )

        let response = try await client.send(GetPokemon(name: "pikachu"))

        #expect(response.value == Pokemon(id: 25, name: "pikachu", height: 4, weight: 60, baseExperience: 112))
        #expect(response.statusCode == 200)
        // "v2" survives because the base URL ends with a slash and the path has no leading slash.
        #expect(await mock.requests.first?.url?.absoluteString == "https://pokeapi.co/api/v2/pokemon/pikachu")
    }

    @Test func showsTheErrorCodeOfAFailedResponse() async {
        let (client, _) = makeClient(
            baseURL: PokemonAPI.baseURL,
            stubs: [.call(GetPokemon.self, respond: [.json(#"{"status": 404, "message": "Not Found"}"#, status: 404)])]
        )
        let model = PokemonViewModel(client: client)

        await model.load(name: "nope")

        #expect(model.state == .failed("PokeAPI answered 404: Not Found"))
    }

    @Test func fallsBackToTheStatusCodeWhenTheBodyIsNotJSON() async {
        let (client, _) = makeClient(
            baseURL: PokemonAPI.baseURL,
            stubs: [.call(GetPokemon.self, respond: [.text("Bad Gateway", status: 502)])]
        )
        let model = PokemonViewModel(client: client)

        await model.load(name: "pikachu")

        #expect(model.state == .failed("The server answered 502."))
    }

    @Test func reportsAnOfflineNetwork() async {
        let (client, _) = makeClient(
            baseURL: PokemonAPI.baseURL,
            stubs: [.call(GetPokemon.self, respond: [.failure(URLError(.notConnectedToInternet))])]
        )
        let model = PokemonViewModel(client: client)

        await model.load(name: "pikachu")

        #expect(model.state == .failed("You are offline."))
    }

    @Test func reportsAnUnexpectedBody() async {
        let (client, _) = makeClient(
            baseURL: PokemonAPI.baseURL,
            stubs: [.call(GetPokemon.self, respond: [.json(#"{"unexpected": true}"#)])]
        )
        let model = PokemonViewModel(client: client)

        await model.load(name: "pikachu")

        #expect(model.state == .failed("The response was not in the expected format."))
    }

    @Test func cancellationIsNotAnError() async {
        let (client, _) = makeClient(
            baseURL: PokemonAPI.baseURL,
            stubs: [.call(GetPokemon.self, respond: [.json(pikachuJSON)])]
        )
        let model = PokemonViewModel(client: client)

        let task = Task { await model.load(name: "pikachu") }
        task.cancel()
        await task.value

        #expect(model.state == .idle)
    }
}
