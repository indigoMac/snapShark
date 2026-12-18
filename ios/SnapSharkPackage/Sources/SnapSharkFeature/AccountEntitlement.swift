import Foundation

enum ProAccess {
    enum Billing: String, Codable, Sendable {
        case apple
        case website
        case both
        case none
    }

    struct Account: Codable, Equatable, Sendable {
        var isPro: Bool
        var billing: String?
    }

    struct Snapshot: Equatable, Sendable {
        var isPro: Bool
        var billing: Billing
    }

    /// StoreKit Pro and the account Pro are the same plan.
    /// A paid account hides a second purchase on this phone.
    static func combine(storeKitPro: Bool, account: Account?) -> Snapshot {
        let raw: String
        if let account {
            if let billing = account.billing, !billing.isEmpty {
                raw = billing
            } else {
                raw = account.isPro ? Billing.website.rawValue : Billing.none.rawValue
            }
        } else {
            raw = Billing.none.rawValue
        }
        let parsed = Billing(rawValue: raw) ?? .none
        let website = parsed == .website || parsed == .both || (account?.isPro == true && parsed == .none)
        let apple = storeKitPro || parsed == .apple || parsed == .both
        let billing: Billing
        switch (apple, website) {
        case (true, true):
            billing = .both
        case (true, false):
            billing = .apple
        case (false, true):
            billing = .website
        case (false, false):
            billing = .none
        }
        return Snapshot(isPro: apple || website, billing: billing)
    }
}

enum EntitlementAPI {
    static let root = URL(string: "https://www.snap-shark.com")!

    enum Failure: Error, Equatable {
        case linkedToAnotherAccount
        case unavailable
    }

    static func fetch(token: String) async throws -> ProAccess.Account {
        var request = URLRequest(url: root.appending(path: "api/account/entitlements"))
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 20
        return try await send(request)
    }

    static func register(token: String, signedTransactions: [String]) async throws -> ProAccess.Account {
        var request = URLRequest(url: root.appending(path: "api/account/apple-subscription"))
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20
        request.httpBody = try JSONEncoder().encode(RegisterBody(signedTransactions: signedTransactions))
        return try await send(request)
    }

    private struct RegisterBody: Encodable {
        var signedTransactions: [String]
    }

    private static func send(_ request: URLRequest) async throws -> ProAccess.Account {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.unavailable }
        if http.statusCode == 409 { throw Failure.linkedToAnotherAccount }
        guard (200..<300).contains(http.statusCode) else { throw Failure.unavailable }
        return try JSONDecoder().decode(ProAccess.Account.self, from: data)
    }
}

enum AccountEntitlementCache {
    static func save(_ account: ProAccess.Account, userId: String) {
        guard let data = try? JSONEncoder().encode(account) else { return }
        UserDefaults.standard.set(data, forKey: key(userId))
    }

    static func load(userId: String) -> ProAccess.Account? {
        guard let data = UserDefaults.standard.data(forKey: key(userId)) else { return nil }
        return try? JSONDecoder().decode(ProAccess.Account.self, from: data)
    }

    private static func key(_ userId: String) -> String {
        "snapshark.pro.\(userId)"
    }
}
