# Endpoints Example

An iOS app that shows how to use [Endpoints](https://github.com/diamirio/Endpoints) 5. It has three small screens. Each one talks to a public test API, so the app needs no account and no key.

| Screen | API | What it shows |
|---|---|---|
| Pokédex | [PokeAPI](https://pokeapi.co) | A `Codable` response with a snake case key, a base URL with a path, and the API error code of a failed response |
| Feedback | [httpbin](https://httpbin.org) | A request with a JSON body that is created with `try` |
| Account | [httpbin](https://httpbin.org) | `AuthMiddleware` with a token provider, a public call, and `LoggingMiddleware` with header redaction |

## Where to look

| Feature | File |
|---|---|
| `Client(baseURL:middleware:validators:)` | [RootView.swift](ExampleKit/Sources/ExampleKit/RootView.swift) |
| `client.send(call)` and `Response` | [PokemonViewModel.swift](ExampleKit/Sources/ExampleKit/Pokemon/PokemonViewModel.swift) |
| `Call` with `JSONParser` and a snake case key | [PokemonAPI.swift](ExampleKit/Sources/ExampleKit/Pokemon/PokemonAPI.swift) |
| `JSONEncodedBody(encodable:)`, which throws | [FeedbackAPI.swift](ExampleKit/Sources/ExampleKit/Feedback/FeedbackAPI.swift) |
| `TokenProvider` actor | [SessionTokens.swift](ExampleKit/Sources/ExampleKit/Account/SessionTokens.swift) |
| `AuthMiddleware` and a call with `[.noAuthentication]` | [AccountAPI.swift](ExampleKit/Sources/ExampleKit/Account/AccountAPI.swift), [RootView.swift](ExampleKit/Sources/ExampleKit/RootView.swift) |
| `LoggingMiddleware` with header redaction | [RootView.swift](ExampleKit/Sources/ExampleKit/RootView.swift) |
| `CancellationError`, `EndpointsError.reason` and `decodeBody` | [PokemonViewModel.swift](ExampleKit/Sources/ExampleKit/Pokemon/PokemonViewModel.swift) |
| Previews with `MockMiddleware` | [ExampleKitPreviews](ExampleKit/Sources/ExampleKitPreviews) |
| Offline tests with `MockMiddleware` | [ExampleKitTests](ExampleKit/Tests/ExampleKitTests) |
| A base URL with a trailing slash | [PokemonAPI.swift](ExampleKit/Sources/ExampleKit/Pokemon/PokemonAPI.swift) |

## How the project is split

- `EndpointsExample` is the app target. It only starts `RootView` and links `ExampleKit`.
- `ExampleKit` is a local Swift package with the clients, calls and screens. It depends on `Endpoints`.
- `ExampleKitPreviews` holds the SwiftUI previews. It is the only non-test target that depends on `EndpointsTesting`, and it is not a product, so the app cannot link it.
- `ExampleKitTests` depends on `EndpointsTesting` too. Every client in the tests ends with a `MockMiddleware`, so the tests never use the network.

Open `EndpointsExample.xcodeproj` and run the `EndpointsExample` scheme. Open a file in `ExampleKitPreviews` to use its previews.

## Requirements

Xcode 26 or later with Swift 6.2. The app builds in Swift 6 language mode and targets iOS 16.

Endpoints 5 is not released yet, so `ExampleKit/Package.swift` depends on the branch `leonardstruck-diamir-docc`. It will depend on a version once Endpoints 5.0.0 is tagged.
