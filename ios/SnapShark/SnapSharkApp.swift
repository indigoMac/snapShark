import SwiftUI
import SnapSharkFeature

@main
struct SnapSharkApp: App {
    init() {
        SnapSharkClerk.start(publishableKey: ClerkPublishableKey.value)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
