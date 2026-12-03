import ClerkKit
import Foundation

@MainActor
public enum SnapSharkClerk {
    /// Configures the shared Clerk instance once. The publishable key is the same one the website uses.
    public static func start(publishableKey: String) {
        guard publishableKey.hasPrefix("pk_") else { return }
        _ = Clerk.configure(publishableKey: publishableKey)
    }

    public static func handle(_ url: URL) async {
        _ = try? await Clerk.shared.handle(url)
    }
}
