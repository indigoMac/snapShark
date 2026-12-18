import ClerkKit
import StoreKit
import SwiftUI

@MainActor
struct PaywallView: View {
    @Environment(Clerk.self) private var clerk
    @Environment(ProStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Keep every dive photo")
                            .font(.largeTitle.bold())
                        Text("Free keeps 25 photos in the logbook and exports at 2048px. Pro removes both limits. Photos still never leave this iPhone.")
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        benefit("Unlimited logbook", detail: "Free stops at 25 photos. Pro keeps the whole logbook.")
                        benefit("Full-size export", detail: "Free export is 2048px on the long edge. Pro keeps the original size.")
                    }

                    if store.isPro {
                        Text(alreadyPro)
                            .foregroundStyle(.secondary)
                    } else if let product = store.product {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(product.displayName)
                                .font(.headline)
                            Text("\(product.displayPrice) per month")
                                .font(.title2.monospacedDigit())
                            Text("Apple bills \(product.displayPrice) each month until you cancel. Cancel in Settings > Apple Account > Subscriptions.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        Button {
                            Task { await store.purchase() }
                        } label: {
                            Text("Subscribe")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .accessibilityIdentifier("subscribeButton")
                    } else {
                        Text(store.statusMessage ?? "The Pro price will show here when the subscription is on the App Store.")
                            .foregroundStyle(.secondary)
                    }

                    if clerk.user == nil, !store.isPro {
                        Text("Already paying on snap-shark.com? Sign in with the same account and Pro unlocks here.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    if let statusMessage = store.statusMessage, store.product != nil {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Button("Restore purchases") {
                        Task { await store.restore() }
                    }
                    .accessibilityIdentifier("restoreButton")

                    Button("Maybe later") {
                        dismiss()
                    }
                    .accessibilityIdentifier("paywallDismissButton")
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollContentBackground(.hidden)
            .seaScreen()
            .navigationTitle("SnapShark Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var alreadyPro: String {
        switch store.billing {
        case .website, .both:
            return "SnapShark Pro is already active on this account. You will not be charged again."
        case .apple, .none:
            return "SnapShark Pro is already active on this Apple Account."
        }
    }

    private func benefit(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: "checkmark")
                .font(.headline)
            Text(detail)
                .foregroundStyle(.secondary)
        }
    }
}
