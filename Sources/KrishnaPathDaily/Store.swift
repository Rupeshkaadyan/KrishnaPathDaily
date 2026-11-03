import StoreKit
import SwiftUI

// MARK: - Paywall store (StoreKit 2). Verses stay free forever —
// Pro unlocks the wellness layer: 4 premium soundscapes (rain, forest,
// tanpura, birds) + more coming (offline audio, unlimited reflections).
@MainActor
final class PaywallStore: ObservableObject {
    static let shared = PaywallStore()

    static let monthlyID = "com.krishnapathensemble.krishnapathdaily.pro.monthly"
    static let yearlyID  = "com.krishnapathensemble.krishnapathdaily.pro.yearly"
    static let lifetimeID = "com.krishnapathensemble.krishnapathdaily.pro.lifetime"
    static let productIDs: Set<String> = [monthlyID, yearlyID, lifetimeID]

    @Published var isPro = false
    @Published var products: [Product] = []
    @Published var purchasedIDs: Set<String> = []
    @Published var showPaywall = false
    @Published var paywallReason: PaywallReason = .proSound

    enum PaywallReason {
        case proSound
        case narration
        case longMeditation
        case collections
        // Wave 6 reasons — added in the phase that first gates each one.
        case wordByWordExpanded
        case alarmAdvanced
        case challengePacks
        case recitation

        var headline: String {
            switch self {
            case .proSound: return loc(.upgrade)
            case .narration: return "Listen to the Gita"
            case .longMeditation: return "Go deeper"
            case .collections: return "Keep every collection"
            case .wordByWordExpanded: return "Learn every word"
            case .alarmAdvanced: return "Wake to the Gita, your way"
            case .challengePacks: return "Deepen the daily challenge"
            case .recitation: return "Listen to the chapters"
            }
        }
        var detail: String {
            switch self {
            case .proSound: return "This soundscape is part of Pro. Scripture, moods and journaling stay free — forever."
            case .narration: return "Soft spoken narration of every shloka is part of Pro. Verses stay free to read — forever."
            case .longMeditation: return "20 and 30 minute sessions are part of Pro. 3–15 minutes stay free — forever."
            case .collections: return "Unlimited saved collections are part of Pro. Your first three stay free — forever."
            case .wordByWordExpanded: return "Every seeded word is free to read — scripture and basic word meanings stay free, forever. Pro adds the expanded learning layer on top."
            case .alarmAdvanced: return "One daily wake alarm stays free. Extra alarms and wake customization are part of Pro."
            case .challengePacks: return "Today's challenge, streaks and progress stay free. Extra practice packs and deep analytics are part of Pro."
            case .recitation: return "Chapter recitation playback arrives with licensed recordings. Pro will carry the extended recitation experience — scripture itself is never paywalled."
            }
        }
    }

    private var updatesTask: Task<Void, Never>?

    /// Internal (not private) so unit tests can construct isolated stores.
    init() {
        updatesTask = Task.detached { [weak self] in
            for await update in StoreKit.Transaction.updates {
                await self?.handle(update)
            }
        }
        Task { await load() }
        #if DEBUG
        // Developer convenience: restore local Pro flag (debug unlock persists).
        if UserDefaults.standard.bool(forKey: "debug.pro.unlocked") {
            isPro = true
        }
        #endif
    }

    deinit { updatesTask?.cancel() }

    func requestPaywall(reason: PaywallReason) {
        paywallReason = reason
        showPaywall = true
    }

    func load() async {
        do {
            products = try await Product.products(for: Self.productIDs)
                .sorted { ($0.price as NSDecimalNumber).doubleValue < ($1.price as NSDecimalNumber).doubleValue }
        } catch {
            products = []
        }
        await refreshEntitlements()
    }

    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            if case .verified(let t) = verification {
                await t.finish()
            }
            await refreshEntitlements()
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }

    func restore() async {
        try? await StoreKit.AppStore.sync()
        await refreshEntitlements()
    }

    private func handle(_ update: VerificationResult<StoreKit.Transaction>) async {
        if case .verified(let t) = update {
            await t.finish()
            await refreshEntitlements()
        }
    }

    private func refreshEntitlements() async {
        var owned: Set<String> = []
        for await entitlement in Transaction.currentEntitlements {
            if case .verified(let t) = entitlement, Self.productIDs.contains(t.productID) {
                owned.insert(t.productID)
            }
        }
        purchasedIDs = owned
        isPro = !owned.isEmpty
        UserDefaults.standard.set(isPro, forKey: "pro.entitled") // fast sync-check for UI
    }

    func product(for id: String) -> Product? {
        products.first { $0.id == id }
    }

    #if DEBUG
    /// Developer-only: unlock Pro locally to test every paid surface without
    /// StoreKit. Compiled ONLY into debug builds — never ships to TestFlight
    /// or the App Store. Shown as a long-press action on the Profile header.
    func debugTogglePro() {
        isPro.toggle()
        UserDefaults.standard.set(isPro, forKey: "debug.pro.unlocked")
    }

    #endif

    /// Localized price display (falls back to list price when StoreKit hasn't loaded).
    func displayPrice(_ id: String, fallback: String) -> String {
        if let p = product(for: id) { return p.displayPrice }
        return fallback
    }
}

// MARK: - Paywall overlay (presentation-safe)
// The paywall is shown as a layer INSIDE whatever screen asked for it, never as
// a nested sheet: a sheet presented from within a fullScreenCover gets dropped by
// UIKit (dead speaker button) and, once dismissed, can tear down the cover with
// it (losing the verse you were reading). A layer has none of those failure modes.
struct PaywallOverlay: View {
    @ObservedObject private var paywall = PaywallStore.shared

    var body: some View {
        if paywall.showPaywall {
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.25)) { paywall.showPaywall = false }
                    }
                    // Deliberately not "Close …": the sheet's own Close button is
                    // labelled "Close", and two matching labels made automated
                    // taps ambiguous.
                    .accessibilityLabel(LanguageManager.shared.current == .hindi ? "अपग्रेड शीट बंद करें" : "Dismiss upgrade sheet")
                    .accessibilityAddTraits(.isButton)

                NavigationStack {
                    PaywallView(onClose: {
                        withAnimation(.easeOut(duration: 0.25)) { paywall.showPaywall = false }
                    })
                }
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
                    .padding(.top, 46)
                    .padding(.bottom, 10)
                    .ignoresSafeArea(edges: .bottom)
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .zIndex(40)
        }
    }
}

// MARK: - Paywall screen (calm, gold, honest — scripture stays free)
struct PaywallView: View {
    /// Supplied when the paywall is shown as a layer instead of a presentation:
    /// `dismiss()` there would tear down the screen underneath it.
    var onClose: (() -> Void)? = nil
    @ObservedObject private var store = PaywallStore.shared
    @Environment(\.dismiss) private var dismiss
    @State private var purchasing = false
    @State private var message: String?

    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                // Lotus emblem
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color.adaptiveGold.opacity(0.25), .clear],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: 110, height: 110)
                    Image("IconLotus")
                        .resizable().scaledToFit()
                        .frame(width: 52, height: 52)
                        .foregroundColor(.adaptiveGold)
                }
                .padding(.top, 30)

                VStack(spacing: 6) {
                    Text(store.paywallReason.headline)
                        .font(.custom("Georgia", size: 24).bold())
                        .foregroundColor(.adaptiveText)
                    Text(store.paywallReason.detail)
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }

                // What Pro adds (never scripture)
                VStack(alignment: .leading, spacing: 12) {
                    perk(icon: "water.wave.fill", text: "Rain, Forest, Tanpura & Morning Birds soundscapes")
                    perk(icon: "speaker.wave.2.fill", text: "Soft voice narration of every verse")
                    perk(icon: "clock.arrow.circlepath", text: "20 & 30 minute deep meditation sessions")
                    perk(icon: "square.on.square", text: "Premium share-card themes for your verses")
                    perk(icon: "folder.badge.plus", text: "Unlimited verse collections")
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .padding(.horizontal, 22)

                if store.isPro {
                    VStack(spacing: 10) {
                        Text(loc(.proOwned))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.adaptiveGold)
                        Button { close() } label: {
                            Text(loc(.close))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Capsule().fill(Color.adaptiveGold))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .padding(.horizontal, 22)
                    }
                } else {
                    // Plans
                    VStack(spacing: 10) {
                        planButton(title: "Yearly  ·  MOST POPULAR", price: store.displayPrice(PaywallStore.yearlyID, fallback: "$29.99"),
                                   note: "Best value — 2 months free", id: PaywallStore.yearlyID, highlight: true)
                        planButton(title: "Monthly", price: store.displayPrice(PaywallStore.monthlyID, fallback: "$4.99"),
                                   note: "Cancel anytime", id: PaywallStore.monthlyID, highlight: false)
                        planButton(title: "Lifetime", price: store.displayPrice(PaywallStore.lifetimeID, fallback: "$59.99"),
                                   note: "One payment, forever", id: PaywallStore.lifetimeID, highlight: false)
                    }
                    .padding(.horizontal, 22)

                    Button {
                        purchasing = true
                        Task { await store.restore(); purchasing = false; message = store.isPro ? loc(.proOwned) : nil }
                    } label: {
                        Text(loc(.restore))
                            .font(.system(size: 13))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    .padding(.top, 4)
                }

                if let message {
                    Text(message)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.adaptiveGold)
                }

                Text(loc(.scriptureFree))
                    .font(.system(size: 11, weight: .medium))
                    .tracking(0.6)
                    .foregroundColor(.adaptiveSecondary)

                HStack(spacing: 18) {
                    Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Link("Privacy Policy", destination: URL(string: "https://www.apple.com/privacy/")!)
                }
                .font(.system(size: 11))
                .tint(.adaptiveSecondary)
                .padding(.top, 6)
                .padding(.bottom, 26)
            }
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(loc(.proTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { close() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.adaptiveSecondary)
                        .accessibilityLabel(LanguageManager.shared.current == .hindi ? "पेवॉल बंद करें" : "Close paywall")
                }
                .accessibilityLabel(loc(.close))
            }
        }
    }

    private func perk(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.adaptiveGold)
                .frame(width: 22)
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func planButton(title: String, price: String, note: String, id: String, highlight: Bool) -> some View {
        Button {
            guard let product = store.product(for: id) else {
                message = "Store unavailable — try Restore."
                return
            }
            selectedPlan = id
            purchasing = true
            Task {
                try? await store.purchase(product)
                purchasing = false
                if store.isPro {
                    Haptics.success()
                    message = loc(.proOwned)
                }
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    Text(note)
                        .font(.system(size: 11))
                        .foregroundColor(.adaptiveSecondary)
                }
                Spacer()
                if purchasing && selectedPlan == id {
                    ProgressView().tint(.adaptiveGold)
                } else {
                    Text(price)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.adaptiveGold)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 62)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(highlight ? Color.adaptiveGold.opacity(0.12) : Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(highlight ? Color.adaptiveGold : Color.adaptiveHairline,
                        lineWidth: highlight ? 1.6 : 1))
        }
        .buttonStyle(SmoothPressStyle())
    }

    @State private var selectedPlan: String?
}
