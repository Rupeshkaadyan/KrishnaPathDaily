import LocalAuthentication
import SwiftUI

// MARK: - Journal privacy lock (Face ID / passcode)
// Opt-in in Settings. When enabled, the Journal tab shows a calm lock screen
// until biometric/passcode authentication succeeds. Falls back to the device
// passcode when biometrics fail — never locks the user out.

@MainActor
final class JournalLockManager: ObservableObject {
    static let shared = JournalLockManager()

    /// True while the journal is hidden behind the lock. Starts locked if the
    /// user enabled the lock, so a relaunch always requires re-authentication.
    @Published var isUnlocked: Bool = !AppStore.shared.profile.journalLockEnabled
    /// Honest-security state: the device has NO passcode, so a lock cannot be
    /// enforced. We never pretend to protect something we cannot protect.
    @Published var requiresPasscode: Bool = false
    /// Re-entrancy guard: LAContext must never be asked twice in parallel
    /// (rapid tab switching must not stack system dialogs).
    private var isAuthenticating = false

    func evaluateInitialLock() {
        isUnlocked = !AppStore.shared.profile.journalLockEnabled
        if !isUnlocked { refreshPasscodeRequirement() }
    }

    /// Called when authentication is requested: if the device has no passcode
    /// the lock CANNOT be enforced — surface that honestly instead of fail-open.
    private func refreshPasscodeRequirement() {
        let ctx = LAContext()
        var err: NSError?
        requiresPasscode = !ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &err)
    }

    func authenticate() {
        guard !isAuthenticating, !isUnlocked else { return }
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            // No passcode on device — the lock cannot be enforced. Show the
            // honest explanation and the way out, never a silent unlock.
            requiresPasscode = true
            return
        }
        requiresPasscode = false
        isAuthenticating = true
        context.evaluatePolicy(.deviceOwnerAuthentication,
                               localizedReason: "Unlock your private journal") { [weak self] success, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isAuthenticating = false
                self.isUnlocked = success
            }
        }
    }

    /// Turning the lock OFF must also verify identity — otherwise anyone
    /// holding an unlocked phone could strip the protection silently.
    /// Returns true when the toggle change is confirmed.
    func verifyBeforeDisabling(onConfirmed: @escaping @MainActor () -> Void) {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            // No passcode: cannot verify — surface the honest state instead.
            requiresPasscode = true
            isUnlocked = false
            return
        }
        isAuthenticating = true
        context.evaluatePolicy(.deviceOwnerAuthentication,
                               localizedReason: "Confirm to turn off Journal Lock") { [weak self] success, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isAuthenticating = false
                if success {
                    onConfirmed()
                    self.refreshPasscodeRequirement()
                }
            }
        }
    }

    /// The user confirmed (with identity) to disable the lock from the
    /// "no passcode" screen.
    func disableLockFromSettings() {
        AppStore.shared.profile.journalLockEnabled = false
        AppStore.shared.persist()
        isUnlocked = true
        requiresPasscode = false
    }
}

/// Calm lock screen shown over the Journal tab when locked.
struct JournalLockView: View {
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            if JournalLockManager.shared.requiresPasscode { noPasscodeView } else { lockedView }
        }
    }

    /// The device has no passcode — the lock cannot protect anything. Say so
    /// plainly and offer the way out (disable the lock). Never fake security.
    private var noPasscodeView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "exclamationmark.lock")
                .font(.system(size: 36))
                .foregroundColor(.adaptiveGold)
                .padding(26)
                .background(Circle().fill(Color.adaptiveGold.opacity(0.12)))
            Text(isHi ? "डायरी लॉक के लिए डिवाइस पासकोड ज़रूरी है"
                      : "Journal Lock requires a device passcode.")
                .font(.custom("Georgia", size: 19).bold())
                .foregroundColor(.adaptiveText)
                .multilineTextAlignment(.center)
            Text(isHi ? "बिना पासकोड के लॉक सुरक्षा नहीं दे सकता। पासकोड सेट करें (सेटिंग्स) या लॉक बंद करें।"
                      : "Without a passcode this lock cannot protect your journal. Set a passcode in Settings, or turn the lock off.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
            Button {
                JournalLockManager.shared.verifyBeforeDisabling { @MainActor in
                    JournalLockManager.shared.disableLockFromSettings()
                }
            } label: {
                Text(isHi ? "लॉक बंद करें" : "Turn off journal lock")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.adaptiveText)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(Capsule().stroke(Color.adaptiveGold, lineWidth: 1))
            }
            .accessibilityLabel(isHi ? "डायरी लॉक बंद करें" : "Turn off journal lock")
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 30)
    }

    private var lockedView: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image(systemName: "lock.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.adaptiveGold)
                    .padding(28)
                    .background(Circle().fill(Color.adaptiveGold.opacity(0.12)))
                Text(isHi ? "आपकी डायरी सुरक्षित है" : "Your journal is protected")
                    .font(.custom("Georgia", size: 20).bold())
                    .foregroundColor(.adaptiveText)
                Text(isHi ? "प्राइवेसी के लिए लॉक किया गया। केवल आपके लिए।"
                          : "Locked for your privacy. For your eyes only.")
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveSecondary)
                    .multilineTextAlignment(.center)
                Button {
                    JournalLockManager.shared.authenticate()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "faceid")
                        Text(isHi ? "अनलॉक करें" : "Unlock")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(width: 160, height: 46)
                    .background(Capsule().fill(Color.adaptiveGold))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "फेस आईडी से डायरी अनलॉक करें" : "Unlock journal with Face ID")
                Spacer()
                Spacer()
            }
            .padding(.horizontal, 30)
        }
    }
}
