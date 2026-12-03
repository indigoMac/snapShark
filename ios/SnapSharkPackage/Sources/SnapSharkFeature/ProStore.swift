import Foundation
import StoreKit
import UIKit

@MainActor
@Observable
final class ProStore {
    static let monthlyProductID = "com.snapshark.ios.pro.monthly"

    private(set) var isPro = false
    private(set) var product: Product?
    private(set) var statusMessage: String?

    func start() async {
        await refreshEntitlement()
        await loadProduct()
        for await update in Transaction.updates {
            guard let transaction = try? update.payloadValue else { continue }
            await transaction.finish()
            await refreshEntitlement()
        }
    }

    func loadProduct() async {
        do {
            product = try await Product.products(for: [Self.monthlyProductID]).first
            if product == nil {
                statusMessage = "The Pro subscription isn't on the App Store yet. The price will show here when it is."
            } else {
                statusMessage = nil
            }
        } catch {
            statusMessage = "SnapShark couldn't reach the App Store. Check the connection and try again."
        }
    }

    func purchase() async {
        guard let product else { return }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard let transaction = try? verification.payloadValue else { return }
                await transaction.finish()
                await refreshEntitlement()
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
            await refreshEntitlement()
        } catch {
            statusMessage = "SnapShark couldn't open subscriptions. Use Settings > Apple Account > Subscriptions."
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshEntitlement()
            if !isPro {
                statusMessage = "No SnapShark Pro subscription was found for this Apple Account."
            }
        } catch {
            statusMessage = "SnapShark couldn't restore purchases. Try again in a moment."
        }
    }

    private func refreshEntitlement() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? result.payloadValue else { continue }
            if transaction.productID == Self.monthlyProductID, transaction.revocationDate == nil {
                unlocked = true
            }
        }
        isPro = unlocked
    }
}
