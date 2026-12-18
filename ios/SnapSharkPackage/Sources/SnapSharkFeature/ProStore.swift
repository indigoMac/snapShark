import ClerkKit
import Foundation
import StoreKit
import UIKit

@MainActor
@Observable
final class ProStore {
    static let monthlyProductID = "com.snapshark.ios.pro.monthly"

    private(set) var storeKitPro = false
    private(set) var accountIsPro = false
    private(set) var accountBilling: ProAccess.Billing = .none
    private(set) var signedInUserId: String?
    private(set) var accountCheckFailed = false
    private(set) var product: Product?
    private(set) var statusMessage: String?

    var access: ProAccess.Snapshot {
        let account = signedInUserId == nil
            ? nil
            : ProAccess.Account(isPro: accountIsPro, billing: accountBilling.rawValue)
        return ProAccess.combine(storeKitPro: storeKitPro, account: account)
    }

    var isPro: Bool { access.isPro }
    var billing: ProAccess.Billing { access.billing }

    func start() async {
        await refreshStoreKit()
        await loadProduct()
        await syncAccount()
        for await update in Transaction.updates {
            guard let transaction = try? update.payloadValue else { continue }
            await transaction.finish()
            await refreshStoreKit()
            await syncAccount()
        }
    }

    func loadProduct() async {
        do {
            product = try await Product.products(for: [Self.monthlyProductID]).first
            if product == nil {
                statusMessage = "The Pro subscription isn't on the App Store yet. The price will show here when it is."
            } else if statusMessage == "The Pro subscription isn't on the App Store yet. The price will show here when it is." {
                statusMessage = nil
            }
        } catch {
            statusMessage = "SnapShark couldn't reach the App Store. Check the connection and try again."
        }
    }

    func purchase() async {
        await syncAccount()
        if isPro {
            statusMessage = "SnapShark Pro is already active on this account."
            return
        }
        if Clerk.shared.user != nil, accountCheckFailed {
            statusMessage = "SnapShark couldn't check the Pro plan on this account. Check the connection before subscribing, so you are not charged twice."
            return
        }
        guard let product else { return }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard let transaction = try? verification.payloadValue else { return }
                await transaction.finish()
                await refreshStoreKit()
                await syncAccount()
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            statusMessage = "The purchase didn't finish. Nothing was charged."
        }
    }

    func manageSubscription() async {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first else {
            statusMessage = "Open Settings > Apple Account > Subscriptions to manage SnapShark Pro."
            return
        }
        do {
            try await AppStore.showManageSubscriptions(in: scene)
            await refreshStoreKit()
            await syncAccount()
        } catch {
            statusMessage = "SnapShark couldn't open subscriptions. Use Settings > Apple Account > Subscriptions."
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshStoreKit()
            await syncAccount()
            if accountCheckFailed {
                return
            }
            if !isPro {
                statusMessage = "No SnapShark Pro subscription was found for this Apple Account."
            } else {
                statusMessage = nil
            }
        } catch {
            statusMessage = "SnapShark couldn't restore purchases. Try again in a moment."
        }
    }

    func syncAccount() async {
        guard let userId = Clerk.shared.user?.id else {
            signedInUserId = nil
            accountIsPro = false
            accountBilling = .none
            accountCheckFailed = false
            return
        }
        guard let session = Clerk.shared.session else {
            accountCheckFailed = true
            restoreCache(userId)
            return
        }

        let token: String
        do {
            guard let value = try await session.getToken(), !value.isEmpty else {
                accountCheckFailed = true
                restoreCache(userId)
                return
            }
            token = value
        } catch {
            accountCheckFailed = true
            restoreCache(userId)
            return
        }

        let signed = await signedTransactions()
        do {
            let account = try await loadedAccount(token: token, signedTransactions: signed)
            accountCheckFailed = false
            apply(account, userId: userId)
        } catch EntitlementAPI.Failure.linkedToAnotherAccount {
            accountCheckFailed = false
            statusMessage = "This App Store subscription is already on another SnapShark account."
            if let account = try? await EntitlementAPI.fetch(token: token) {
                apply(account, userId: userId)
            } else {
                restoreCache(userId)
            }
        } catch {
            accountCheckFailed = true
            restoreCache(userId)
            if storeKitPro, !signed.isEmpty {
                statusMessage = "SnapShark Pro is active on this \(ThisDevice.name). It will unlock on snap-shark.com once this account can reach the server."
            } else if !isPro {
                statusMessage = "SnapShark couldn't check the Pro plan on this account. Check the connection and try again."
            }
        }
    }

    private func refreshStoreKit() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? result.payloadValue else { continue }
            if transaction.productID == Self.monthlyProductID, transaction.revocationDate == nil {
                unlocked = true
            }
        }
        storeKitPro = unlocked
    }

    private func signedTransactions() async -> [String] {
        guard let result = await Transaction.latest(for: Self.monthlyProductID) else { return [] }
        guard case .verified = result else { return [] }
        return [result.jwsRepresentation]
    }

    private func loadedAccount(token: String, signedTransactions: [String]) async throws -> ProAccess.Account {
        if signedTransactions.isEmpty {
            return try await EntitlementAPI.fetch(token: token)
        }
        return try await EntitlementAPI.register(token: token, signedTransactions: signedTransactions)
    }

    private func apply(_ account: ProAccess.Account, userId: String) {
        signedInUserId = userId
        accountIsPro = account.isPro
        accountBilling = ProAccess.Billing(rawValue: account.billing ?? "") ?? (account.isPro ? .website : .none)
        AccountEntitlementCache.save(account, userId: userId)
    }

    private func restoreCache(_ userId: String) {
        guard let account = AccountEntitlementCache.load(userId: userId) else {
            signedInUserId = userId
            accountIsPro = false
            accountBilling = .none
            return
        }
        apply(account, userId: userId)
    }
}
