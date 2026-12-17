// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import Foundation

public enum PokemonAPI {
    // The base URL ends with a slash. Without it, resolving "pokemon/pikachu" would replace "v2"
    // instead of appending to it.
    public static let baseURL = URL(string: "https://pokeapi.co/api/v2/")!
}

struct Pokemon: Decodable, Sendable, Equatable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int

    // The JSON key is "base_experience". JSONParser converts snake case keys, so the property needs no
    // CodingKeys. A CodingKeys case with the raw key would stop matching, because the decoder converts
    // the key before it looks it up.
    let baseExperience: Int?
}

struct GetPokemon: Call {
    typealias Parser = JSONParser<Pokemon>

    let name: String

    var request: URLRequestEncodable {
        // No leading slash. "/pokemon/pikachu" would replace the whole path of the base URL.
        Request(.get, "pokemon/\(name)")
    }
}

/// The body of a failed PokeAPI response, such as `{"status":404,"message":"Not Found"}`.
struct PokemonAPIError: Decodable, Sendable {
    /// PokeAPI repeats the HTTP status as the error code of its body.
    let status: Int
    let message: String
}
