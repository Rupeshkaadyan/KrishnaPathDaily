import SwiftUI

// MARK: - Help & FAQ (EN/HI)
// Eight short, plain answers. New users should never wonder how something works.

struct HelpFAQView: View {
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    private struct QA: Identifiable {
        let id = UUID()
        let q: String
        let a: String
    }

    private var items: [QA] {
        if isHi {
            return [
                QA(q: "भावना चेक कैसे काम करता है?",
                   a: "होम पर अपनी भावना (उदास, गुस्सा, चिंतित…) दबाएं। कृष्ण तुरंत एक उपयुक्त गीता श्लोक और एक छोटा उपाय दिखाते हैं। आप बाएं-दाएं स्वाइप करके और श्लोक देख सकते हैं।"),
                QA(q: "संकल्प क्या है?",
                   a: "संकल्प आपका आज का छोटा इरादा है — हर सुबह एक नया। यह आपको याद दिलाता है: आज मैं कर्म करूंगा, फल की चिंता नहीं।"),
                QA(q: "जप माला कैसे गिनें?",
                   a: "माला स्क्रीन पर हर टैप = एक मनका। 108 पूरे होने पर एक घंटी बजती है और एक माला पूरी होती है। आपकी दैनिक और जीवनभर की मालाएं याद रखी जाती हैं।"),
                QA(q: "थीम कैसे बदलें (दिन/रात)?",
                   a: "प्रोफ़ाइल → Appearance। 'Auto' फोन की सेटिंग का पालन करता है। आप Day या Night भी चुन सकते हैं।"),
                QA(q: "रिमाइंडर कैसे चालू करें?",
                   a: "प्रोफ़ाइल → Notifications। हर रिमाइंडर का समय आप चुन सकते हैं। कोई स्पैम नहीं — कभी भी बंद कर सकते हैं।"),
                QA(q: "जर्नल कहाँ सुरक्षित है?",
                   a: "आपका जर्नल सिर्फ आपके फोन पर रहता है — कोई अकाउंट नहीं, कोई इंटरनेट नहीं। Profile → Export से आप उसे टेक्स्ट फाइल में बाहर भी निकाल सकते हैं।"),
                QA(q: "गलती से एंट्री डिलीट हो गई?",
                   a: "डिलीट करने पर 5 सेकंड का Undo मिलता है — तुरंत 'Undo' दबाएं और एंट्री वापस आ जाएगी।"),
                QA(q: "क्या मेरा डेटा कहीं जाता है?",
                   a: "नहीं। यह ऐप 100% ऑफ़लाइन है। कोई ट्रैकिंग, कोई विज्ञापन, कोई अकाउंट नहीं। पूरी नीति Profile → Privacy में है।")
            ]
        } else {
            return [
                QA(q: "How does the mood check work?",
                   a: "On Home, tap how you feel (Sad, Angry, Worried…). Krishna answers with a matching Gita verse and one small practice. Swipe left or right for more verses."),
                QA(q: "What is a Sankalpa?",
                   a: "Sankalpa is your small intention for the day — a fresh one every morning. It reminds you: today I act, without worrying about results."),
                QA(q: "How do I count the Japa Mala?",
                   a: "On the Mala screen, each tap = one bead. At 108 a chime sounds and a round is complete. Your daily and lifetime rounds are remembered."),
                QA(q: "How do I change the theme (Day/Night)?",
                   a: "Profile → Appearance. 'Auto' follows your phone's setting. You can also pick Day or Night."),
                QA(q: "How do I turn on reminders?",
                   a: "Profile → Notifications. Choose the time for each reminder. No spam — turn them off anytime."),
                QA(q: "Is my journal safe?",
                   a: "Your journal lives only on your phone — no account, no internet. Profile → Export saves it as a text file whenever you want."),
                QA(q: "I deleted an entry by mistake.",
                   a: "Deleting shows a 5-second Undo — tap 'Undo' right away and the entry comes back."),
                QA(q: "Does my data leave my phone?",
                   a: "Never. The app is 100% offline: no tracking, no ads, no account. The full policy is in Profile → Privacy.")
            ]
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: "question.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.adaptiveGold)
                            Text(item.q)
                                .font(.custom("Georgia", size: 15).bold())
                                .foregroundColor(.adaptiveText)
                        }
                        Text(item.a)
                            .font(.system(size: 13))
                            .lineSpacing(3)
                            .foregroundColor(.adaptiveSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveCard))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.adaptiveGold.opacity(0.15), lineWidth: 1))
                    .accessibilityElement(children: .combine)
                }

                // Still stuck? Email us — human replies.
                HStack(spacing: 8) {
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveGold)
                    Text(isHi ? "और मदद चाहिए? rupeshjat5@gmail.com पर लिखें।" : "Still need help? Email rupeshjat5@gmail.com — a human replies.")
                        .font(.system(size: 12))
                        .foregroundColor(.adaptiveSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            }
            .padding(20)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(isHi ? "सहायता" : "Help & FAQ")
        .navigationBarTitleDisplayMode(.inline)
    }
}
