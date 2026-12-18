import AuthenticationServices
import ClerkKit
import CryptoKit
import StoreKit
import SwiftData
import SwiftUI

@MainActor
struct AccountView: View {
    @Environment(Clerk.self) private var clerk
    @Environment(ProStore.self) private var store
    @Query private var photos: [DivePhoto]
    @State private var showPaywall = false
    @State private var isWorking = false
    @State private var confirmDelete = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        LabeledContent("Plan", value: store.isPro ? "SnapShark Pro" : "Free")
                            .font(.headline)
                        LabeledContent("Logbook photos", value: photoCount)
                        LabeledContent("Export", value: store.isPro ? "Original size" : "\(PlanLimits.freeExportLongEdge)px")
                        if let product = store.product, !store.isPro {
                            LabeledContent("Monthly", value: product.displayPrice)
                        }
                        if store.isPro && store.billing != .website {
                            Button("Manage subscription") {
                                Task { await store.manageSubscription() }
                            }
                        }
                        if store.isPro && (store.billing == .website || store.billing == .both) {
                            Link("Manage website plan", destination: AccountLinks.account)
                        }
                        if !store.isPro {
                            Button {
                                showPaywall = true
                            } label: {
                                Text("See SnapShark Pro")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                        }
                    }
                    .padding(.vertical, 6)
                } footer: {
                    Text(store.statusMessage ?? planFooter)
                }

                accountSection

                Section {
                    Button("Restore purchases") {
                        Task { await store.restore() }
                    }
                    .accessibilityIdentifier("accountRestoreButton")
                    .seaRow()
                    Link("Privacy policy", destination: AccountLinks.privacy)
                        .accessibilityIdentifier("privacyPolicyLink")
                        .seaRow()
                    Link("Support", destination: AccountLinks.support)
                        .seaRow()
                } footer: {
                    if clerk.instanceType == .development {
                        Text("This build uses the development SnapShark account.")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .seaScreen()
            .navigationTitle("Account")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environment(clerk)
                    .environment(store)
            }
            .confirmationDialog(
                "Delete this SnapShark account?",
                isPresented: $confirmDelete,
                titleVisibility: .visible
            ) {
                Button("Delete account", role: .destructive) {
                    Task { await deleteAccount() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This deletes the account you use on snap-shark.com, including that website logbook. Photos and dives saved in this app stay on this iPhone.")
            }
        }
    }

    @ViewBuilder
    private var accountSection: some View {
        Section {
            if let user = clerk.user {
                signedIn(user)
            } else {
                signedOut
            }
        } header: {
            Text("SnapShark account")
        } footer: {
            Text("Photos and dives in this app stay on this \(ThisDevice.name). Signing in does not upload them. It unlocks Pro when this account already pays for it.")
        }
    }

    private func signedIn(_ user: User) -> some View {
        Group {
            VStack(alignment: .leading, spacing: 4) {
                Text(displayName(for: user))
                    .font(.title3.weight(.semibold))
                if let email = user.primaryEmailAddress?.emailAddress,
                   email != displayName(for: user) {
                    Text(email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .seaRow()

            Button("Sign out") {
                Task { await signOut() }
            }
            .disabled(isWorking)
            .seaRow()

            Button("Delete account", role: .destructive) {
                confirmDelete = true
            }
            .disabled(isWorking)
            .seaRow()

            if isWorking {
                ProgressView("Working")
                    .seaRow()
            }
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .seaRow()
            }
        }
    }

    private var signedOut: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Same account as snap-shark.com. Sign in to use Pro you already pay for on the website.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            SignInWithAppleButton(.continue) { request in
                request.requestedScopes = [.fullName, .email]
                request.nonce = AppleSignInNonce.make()
            } onCompletion: { result in
                Task { await finishApple(result) }
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 44)
            .disabled(isWorking)

            Button {
                Task { await continueWithGoogle() }
            } label: {
                Text("Continue with Google")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.roundedRectangle(radius: 8))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .disabled(isWorking)
            .accessibilityIdentifier("continueWithGoogleButton")

            if !clerk.isLoaded || isWorking {
                ProgressView(isWorking ? "Working" : "Checking your account")
            }
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .listRowBackground(Color.clear)
    }

    private var planFooter: String {
        switch store.billing {
        case .website:
            return "SnapShark Pro is already paid on snap-shark.com. You will not be charged again on this \(ThisDevice.name)."
        case .both:
            return "This account is paying both Apple and snap-shark.com. Cancel the plan you do not want. Pro stays on until that plan ends."
        case .apple, .none:
            return "SnapShark Pro is billed by Apple. Photos stay on this \(ThisDevice.name)."
        }
    }

    private var photoCount: String {
        if store.isPro {
            photos.count.formatted()
        } else {
            "\(photos.count.formatted()) of \(PlanLimits.freeLogbookPhotos)"
        }
    }

    private func displayName(for user: User) -> String {
        let parts = [user.firstName, user.lastName]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !parts.isEmpty {
            return parts.joined(separator: " ")
        }
        if let email = user.primaryEmailAddress?.emailAddress, !email.isEmpty {
            return email
        }
        return "Signed in"
    }

    private func continueWithGoogle() async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        message = nil
        do {
            let result = try await clerk.auth.signInWithOAuth(provider: .google)
            try await activate(result)
        } catch {
            record(error)
        }
    }

    private func finishApple(_ result: Result<ASAuthorization, Error>) async {
        guard !isWorking else { return }
        switch result {
        case .failure(let error):
            record(error)
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let token = credential.identityToken.flatMap({ String(data: $0, encoding: .utf8) }),
                  !token.isEmpty else {
                message = "Apple did not return a sign-in token."
                return
            }
            isWorking = true
            defer { isWorking = false }
            message = nil
            do {
                let flow = try await appleFlow(
                    token: token,
                    firstName: credential.fullName?.givenName,
                    lastName: credential.fullName?.familyName
                )
                try await activate(flow)
            } catch {
                record(error)
            }
        }
    }

    /// New people go through sign-up so Apple's name is saved. An existing account transfers to sign-in.
    private func appleFlow(token: String, firstName: String?, lastName: String?) async throws -> TransferFlowResult {
        do {
            return try await clerk.auth.signUpWithIdToken(
                token,
                provider: .apple,
                firstName: firstName,
                lastName: lastName
            )
        } catch {
            return try await clerk.auth.signInWithIdToken(token, provider: .apple)
        }
    }

    private func activate(_ result: TransferFlowResult) async throws {
        let sessionId: String?
        let finished: Bool
        switch result {
        case .signIn(let signIn):
            sessionId = signIn.createdSessionId
            finished = signIn.status == .complete
        case .signUp(let signUp):
            sessionId = signUp.createdSessionId
            finished = signUp.status == .complete
        }
        guard finished else {
            message = "This account needs another step. Finish it at snap-shark.com, then try again."
            return
        }
        if clerk.user == nil, let sessionId {
            try await clerk.auth.setActive(sessionId: sessionId)
        }
        if clerk.user == nil {
            message = "Clerk accepted the sign-in, but this iPhone did not open the session."
        }
    }

    private func signOut() async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        message = nil
        do {
            try await clerk.auth.signOut()
        } catch {
            record(error)
        }
    }

    private func deleteAccount() async {
        guard !isWorking, let user = clerk.user else { return }
        isWorking = true
        defer { isWorking = false }
        message = nil
        do {
            _ = try await user.delete()
        } catch {
            record(error)
        }
    }

    private func record(_ error: Error) {
        if isCancellation(error) { return }
        message = error.localizedDescription
    }

    private func isCancellation(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == ASAuthorizationError.errorDomain,
           nsError.code == ASAuthorizationError.canceled.rawValue {
            return true
        }
        return nsError.localizedDescription.localizedCaseInsensitiveContains("cancel")
    }
}

private enum AccountLinks {
    static let privacy = URL(string: "https://www.snap-shark.com/legal/privacy")!
    static let support = URL(string: "https://www.snap-shark.com/about")!
    static let account = URL(string: "https://www.snap-shark.com/account")!
}

/// Matches Clerk's Apple request nonce so the identity token is accepted.
private enum AppleSignInNonce {
    static func make() -> String {
        let data = Data((0..<32).map { _ in UInt8.random(in: .min ... .max) })
        let hashed = SHA256.hash(data: data)
        return Data(hashed).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
