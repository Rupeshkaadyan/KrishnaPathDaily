import SwiftUI

// MARK: - Screen 2: Verse Detail View (renders in place — same page as mood picker)
struct VerseView: View {
    let mood: MoodItem
    let onBack: () -> Void
    
    // Verse content keyed by mood name
    private var verses: [(hindi: String, english: String, ref: String)] {
        switch mood.titleEn {
        case "Sad":
            return [
                ("जब मन उदास हो, तो ईश्वर को याद करो। उनकी कृपा से मन फिर से प्रफुल्लित होता है।", "When the mind feels sad, remember God. His grace brings the heart back to life.", "Daily Reflection"),
                ("दुख में भी वही शक्ति देते हैं जो हमें थके हुए नहीं छोड़ते।", "Even in sorrow, God gives strength that does not let us stay broken.", "Daily Reflection"),
                ("उदासी अस्थायी है, पर ईश्वर का प्यार हमेशा के लिए रहता है।", "Sadness is temporary, but God's love stays forever.", "Daily Reflection")
            ]
        case "Angry":
            return [
                ("क्रोध मन को अन्धा कर देता है। शांत होकर देखो, तब सही रास्ता दिखता है।", "Anger blinds the mind. Calm down, and the right path becomes clear.", "Daily Reflection"),
                ("क्रोध में यह सोच मत कि तुम्हें न्याय मिलना चाहिए। पहले खुद को शांत करो।", "In anger, do not keep thinking about what is fair. First become calm.", "Daily Reflection"),
                ("जो लोग मजबूत हैं, वे क्रोध को दबाते नहीं, पर उस पर काबू पाते हैं।", "The strong do not suppress anger carelessly, but they master it.", "Daily Reflection")
            ]
        case "Worried":
            return [
                ("चिंता भविष्य नहीं बदल सकती, पर शांत मन सही कदम बढ़ा सकता है।", "Worry cannot change the future, but a calm mind can take the right step.", "Daily Reflection"),
                ("जो तुम्हारे कर्तव्य की अवधारणा रखते हैं, उन्हें छोड़कर चिंता मत करो।", "Let go of worry about results; focus on what is yours to do.", "Daily Reflection"),
                ("ईश्वर पर भरोसा रखने से मन हल्का होता है।", "Trust in God lightens the mind.", "Daily Reflection")
            ]
        case "Tired":
            return [
                ("थकान सिर्फ शारीरिक नहीं होती। कभी-कभी मन भी आराम चाहता है।", "Tiredness is not always physical. Sometimes the mind also needs rest.", "Daily Reflection"),
                ("रुककर एक गहरी साँस लो। थोड़ी शांति से रास्ता फिर से स्पष्ट होता है।", "Pause and take one deep breath. A little peace makes the path clear again.", "Daily Reflection"),
                ("थके हुए मन को सबसे पहले छोटी उम्मीद चाहिए, बड़ी सलाह नहीं।", "A tired mind first needs a small hope, not big advice.", "Daily Reflection")
            ]
        case "Lost":
            return [
                ("रास्ता खो सकते हो, पर असली दिशा तुम्हारे अंदर होती है।", "You may lose the road, but the true direction is within you.", "Daily Reflection"),
                ("जो दिखाई नहीं दे, तब भी वह तुम्हारे साथ होता है।", "Even when guidance is not visible, God is still with you.", "Daily Reflection"),
                ("होशियारी यह नहीं कि हमेशा आगे दिखे, बल्कि यह कि अपना उद्देश्य भूल न जाएँ।", "Wisdom is not always seeing ahead; it is not forgetting your purpose.", "Daily Reflection")
            ]
        case "Peaceful":
            return [
                ("शांति मिलने पर उसे चुपचाप महसूस करो। शब्दों की जरूरत नहीं।", "When peace comes, feel it quietly. Words are not needed.", "Daily Reflection"),
                ("शांत मन ही सही चीज़ों को पहचानता है।", "Only a calm mind recognizes what is right.", "Daily Reflection"),
                ("शांति कोई शोर नहीं, एक गहरी शांत स्थिति है।", "Peace is not noise; it is a deep, quiet stillness.", "Daily Reflection")
            ]
        case "Grateful":
            return [
                ("कृतज्ञता मन को हल्का बनाती है और दिल को धन्य बनाती है।", "Gratitude lightens the mind and makes the heart thankful.", "Daily Reflection"),
                ("जो तुम्हारे पास है, उसे जीना सीखो। यही सबसे बड़ी कृपा है।", "Learn to live with what you have. That itself is a great blessing.", "Daily Reflection"),
                ("छोटी चीज़ों के लिए धन्यवाद कहना मन को मीठा बनाता है।", "Saying thank you for small things makes the heart sweeter.", "Daily Reflection")
            ]
        default: // Focus
            return [
                ("ध्यान वही रहता है, जिस पर हम बार-बार वापस जाते हैं।", "Attention stays with what we keep returning to.", "Daily Reflection"),
                ("एक काम, एक समय। मन को बिखरने से बचाओ।", "One task, one moment. Avoid scattering the mind.", "Daily Reflection"),
                ("शांति के साथ काम करो। जल्दबाजी से बेहतरी नहीं, स्पष्टता मिलती है।", "Work with calm. Speed does not bring better results; clarity does.", "Daily Reflection")
            ]
        }
    }
    
    @State private var verseIndex = 0
    
    var body: some View {
        let verse = verses[verseIndex]
        
        ZStack {
            // Parchment background: geometry top, Krishna garden bottom (approved design)
            Image("VerseBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .allowsHitTesting(false)
            
            // Very light cream veil so text stays readable
            Color.cardCream.opacity(0.35)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            
            VStack(spacing: 0) {
            // Top bar: back + mood tag
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.warmCharcoal)
                        .frame(width: 40, height: 40)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(mood.titleEn)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.warmCharcoal)
                    Text(mood.titleHi)
                        .font(.system(size: 10))
                        .foregroundColor(.mutedTaupe)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            
            Spacer()
            
            // The glowing cream card (like the approved feeling mockup)
            VStack(spacing: 18) {
                Text("BHAGAVAD GITA")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.0)
                    .foregroundColor(.accentGold)
                
                Text(verse.ref)
                    .font(.system(size: 12))
                    .foregroundColor(.mutedTaupe)
                
                Text(verse.hindi)
                    .font(.system(size: 19, weight: .regular))
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .foregroundColor(.warmCharcoal)
                    .padding(.horizontal, 6)
                
                Image(systemName: "spaicon")
                    .font(.system(size: 20))
                    .foregroundColor(.accentGold.opacity(0.9))
                    .padding(.vertical, 2)
                
                Text(verse.english)
                    .font(.custom("Georgia", size: 14).italic())
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .foregroundColor(.warmCharcoal.opacity(0.85))
                    .padding(.horizontal, 6)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 34)
            .frame(maxWidth: 320)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.cardCream)
                    .shadow(color: Color.accentGold.opacity(0.22), radius: 22, x: 0, y: 10)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.accentGold.opacity(0.25), lineWidth: 1)
            )
            .padding(.horizontal, 28)
            .id(verseIndex) // forces fresh transition on Next
            
            Spacer()
            
            // Next button
            Button(action: nextVerse) {
                HStack(spacing: 8) {
                    Text("Next")
                        .font(.system(size: 15, weight: .medium))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(width: 140, height: 44)
                .background(
                    Capsule().fill(Color.accentGold)
                        .shadow(color: Color.accentGold.opacity(0.35), radius: 10, x: 0, y: 4)
                )
            }
            .padding(.bottom, 120) // clears the Krishna garden art
            }
        }
        .preferredColorScheme(.light)
    }
    
    private func nextVerse() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.easeInOut(duration: 0.35)) {
            verseIndex = (verseIndex + 1) % verses.count
        }
    }
}
