// Copyright © 2025 DIAMIR. All Rights Reserved.

import ExampleKit
import SwiftUI

// The app target links only ExampleKit. The clients, calls and screens live there, and so do the previews
// and tests that use EndpointsTesting.
@main
struct EndpointsExampleApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
