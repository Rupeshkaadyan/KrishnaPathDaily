import SwiftUI

// MARK: - Privacy Policy (in-app)
// Honest policy for a 100% on-device app: no accounts, no analytics,
// no tracking, no ads. Journal/moods/settings never leave the device.

struct PrivacyPolicyView: View {
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Shield header
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color.adaptiveGold.opacity(0.12))
                            .frame(width: 84, height: 84)
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 34))
                            .foregroundColor(.adaptiveGold)
                    }
                    Text(isHi ? "आपकी आध्यात्मिक यात्रा आपकी है" : "Your journey stays yours")
                        .font(.custom("Georgia", size: 21).bold())
                        .foregroundColor(.adaptiveText)
                        .multilineTextAlignment(.center)
                    Text(isHi
                         ? "कृष्ण पाथ डेली आपके फ़ोन से बाहर कुछ भी नहीं भेजती।"
                         : "Krishna Path Daily never sends anything off your phone.")
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 12)

                policySection(
                    title: isHi ? "हम क्या एकत्र करते हैं" : "What we collect",
                    icon: "tray.fill",
                    body: isHi
                        ? "कुछ नहीं। कोई खाता नहीं, कोई विश्लेषण (analytics) नहीं, कोई विज्ञापन नहीं, कोई ट्रैकिंग नहीं।"
                        : "Nothing. No account, no analytics, no ads, no tracking of any kind.")

                policySection(
                    title: isHi ? "आपका डेटा कहाँ रहता है" : "Where your data lives",
                    icon: "iphone.gen3",
                    body: isHi
                        ? "आपकी जर्नल, मूड हिस्ट्री, माला गिनती, ध्यान सत्र और सेटिंग्स — सब कुछ केवल आपके डिवाइस पर सुरक्षित है। ऐप डिलीट करने पर सब हमेशा के लिए मिट जाता है।"
                        : "Your journal, mood history, japa mala counts, meditation sessions, and settings — all stored only on this device. Delete the app and everything is gone for good.")

                policySection(
                    title: isHi ? "अनुमतियाँ" : "Permissions",
                    icon: "hand.raised.fill",
                    body: isHi
                        ? "नोटिफिकेशन: केवल दैनिक श्लोक रिमाइंडर हेतु, जब आप चाहें बंद करें। फ़ोटो: केवल जब आप वॉलपेपर सेव करें। कोई अन्य अनुमति नहीं माँगी जाती।"
                        : "Notifications: only for your daily verse reminders, and only if you opt in — off anytime. Photos: only when you save a verse wallpaper. Nothing else is asked.")

                policySection(
                    title: isHi ? "इंटरनेट कनेक्शन" : "Internet connection",
                    icon: "wifi.slash",
                    body: isHi
                        ? "ऐप को इंटरनेट की ज़रूरत नहीं है। सारे श्लोक, ध्वनियाँ और सुविधाएँ ऑफ़लाइन काम करती हैं।"
                        : "The app works fully offline. Every verse, sound, and feature functions without any network.")

                policySection(
                    title: isHi ? "बच्चों की गोपनीयता" : "Children's privacy",
                    icon: "figure.and.child.holdinghands",
                    body: isHi
                        ? "कोई डेटा एकत्र न होने के कारण यह ऐप सभी आयु के लिए सुरक्षित है।"
                        : "Because no data is ever collected, the app is safe for all ages.")

                policySection(
                    title: isHi ? "संपर्क" : "Contact",
                    icon: "envelope.fill",
                    body: isHi
                        ? "किसी भी प्रश्न के लिए: rupeshjat5@gmail.com"
                        : "Questions about this policy: rupeshjat5@gmail.com")

                Text(isHi
                     ? "अंतिम अपडेट: सितंबर 2026"
                     : "Last updated: September 2026")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary.opacity(0.8))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
                    .padding(.bottom, 30)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(loc(.privacy))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar { ToolbarItem(placement: .navigationBarLeading) { NavigationBackButton() } }
    }

    private func policySection(title: String, icon: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(.adaptiveGold)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.adaptiveText)
            }
            Text(body)
                .font(.custom("Georgia", size: 14))
                .lineSpacing(4)
                .foregroundColor(.adaptiveText.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard.opacity(0.7)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}
