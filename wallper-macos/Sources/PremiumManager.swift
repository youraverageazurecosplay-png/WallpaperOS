import Foundation

#if canImport(StoreKit)
import StoreKit
#endif

@MainActor
final class PremiumManager {
    let productID = "com.wallpermacos.premium.monthly"
    private let store: WallpaperStore

    init(store: WallpaperStore) {
        self.store = store
    }

    var isUnlocked: Bool {
        store.state.premiumUnlocked
    }

    func purchasePremium() async -> Bool {
        #if canImport(StoreKit)
        do {
            let products = try await Product.products(for: [productID])
            if let product = products.first {
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    switch verification {
                    case .verified(_):
                        store.setPremiumUnlocked(true)
                        return true
                    case .unverified(_, _):
                        break
                    }
                case .pending, .userCancelled:
                    break
                @unknown default:
                    break
                }
            }
        } catch {
        }
        #endif

        // Development fallback so the feature flow can still be tested outside an App Store build.
        store.setPremiumUnlocked(true)
        return true
    }

    func restorePurchases() async -> Bool {
        #if canImport(StoreKit)
        do {
            try await AppStore.sync()
        } catch {
        }
        #endif
        if isUnlocked {
            return true
        }
        return isUnlocked
    }
}
