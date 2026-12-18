import ClerkKit
import SwiftData
import SwiftUI

private enum AppTab: Hashable {
    case tools
    case logbook
    case colour
    case account
}

@MainActor
public struct ContentView: View {
    @State private var store = ProStore()
    @State private var tab: AppTab = .logbook

    public init() {}

    public var body: some View {
        TabView(selection: $tab) {
            Tab("Tools", systemImage: "wrench.and.screwdriver", value: AppTab.tools) {
                ToolsView()
            }
            Tab("Logbook", systemImage: "map", value: AppTab.logbook) {
                LogbookView()
            }
            Tab("Colour", systemImage: "drop.fill", value: AppTab.colour) {
                ColourFixView()
            }
            Tab("Account", systemImage: "person.crop.circle", value: AppTab.account) {
                AccountView()
            }
        }
        .tint(Sea.teal)
        .preferredColorScheme(.dark)
        .modifier(PinTabBar())
        .background {
            AccountEntitlementSync()
        }
        .environment(store)
        .environment(Clerk.shared)
        .modelContainer(for: [DiveTrip.self, DiveSite.self, DiveEntry.self, DivePhoto.self])
        .onOpenURL { url in
            Task { await SnapSharkClerk.handle(url) }
        }
        .task {
            await store.start()
        }
    }
}

private struct AccountEntitlementSync: View {
    @Environment(Clerk.self) private var clerk
    @Environment(ProStore.self) private var store

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
            .task(id: clerk.user?.id) {
                await store.syncAccount()
            }
    }
}

private struct PinTabBar: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.tabBarMinimizeBehavior(.never)
        } else {
            content
        }
    }
}
