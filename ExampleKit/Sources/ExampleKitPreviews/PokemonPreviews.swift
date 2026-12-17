// Copyright © 2026 DIAMIR. All Rights Reserved.

import Endpoints
import EndpointsTesting
import ExampleKit
import SwiftUI

// A trimmed PokeAPI response. The keys are snake case on purpose, so the preview runs the same decoding as the app.
private let pikachu = """
{"id": 25, "name": "pikachu", "base_experience": 112, "height": 4, "weight": 60, "is_default": true}
"""

#Preview("Found") {
    NavigationStack {
        PokemonView(client: pokeAPIClient([
            .request(.get, "pokemon/pikachu", respond: [.json(pikachu)])
        ]))
    }
}

#Preview("Not found") {
    NavigationStack {
        PokemonView(client: pokeAPIClient([
            .request(.get, "pokemon/pikachu", respond: [.json(#"{"status": 404, "message": "Not Found"}"#, status: 404)])
        ]))
    }
}

#Preview("Offline") {
    NavigationStack {
        PokemonView(client: pokeAPIClient([
            .request(.get, "pokemon/pikachu", respond: [.failure(URLError(.notConnectedToInternet))])
        ]))
    }
}
