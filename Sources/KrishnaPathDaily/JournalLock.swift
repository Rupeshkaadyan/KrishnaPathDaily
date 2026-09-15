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
    @Published var isUnlocked: Bool = false

    func evaluateInitialLock() {
        isUnlocked = !AppStore.shared.profile.journalLockEnabled
    }

    func authenticate() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            // No passcode on device — cannot enforce a lock; fail open rather than trap.
            isUnlocked = true
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication,
                               localizedReason: "Unlock your private journal") { [weak self] success, _ in
            Task { @MainActor in
                self?.isUnlocked = success
            }
        }
    }
}

/// Calm lock screen shown over the Journal tab when locked.
struct JournalLockView: View {
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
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
