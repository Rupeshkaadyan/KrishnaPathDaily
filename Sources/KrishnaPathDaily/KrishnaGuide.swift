import SwiftUI

// MARK: - Guide message model
struct GuideMessage: Identifiable {
    let id = UUID()
    let isUser: Bool
    let text: String
    let verse: GitaVerse?
}

// MARK: - Local Gita wisdom engine (fully offline, no API)
// Maps what the user is feeling/asking to real Bhagavad Gita verses
// with a short, practical reflection — always grounded in scripture.
//
// Matching is SCORED, not first-match, and it counts distinct PHRASES rather
// than keyword hits: "I can't sleep before my exam" used to score 2 for sleep
// (both "sleep" and "can't sleep" matched the same words) against 1 for exam,
// so the sleep opener answered an exam question. Overlapping matches now merge
// into one, and a tie goes to the topic matched LATEST in the sentence — in
// "…before my exam", the trailing clause is what is actually being asked.
// Every reply then cites the verse it drew and applies it: the answer names
// its source, and both the opener and the citation follow the user's language.
@MainActor
enum KrishnaGuideEngine {

    private struct Topic {
        let keys: [String]     // English keywords (lowercased)
        let hiKeys: [String]   // Devanagari keywords — matched against raw input
        let moods: [String]
        let intro: String      // English opener
        let introHi: String    // the opener in Hindi — without it a Hindi reply
                               // opened in English and then cited in Hindi
    }

    // Suggested follow-up chips shown after each reply (topic = keys[0])
    static let suggestedChips: [(label: String, query: String)] = [
        ("I feel stressed", "I feel stressed and overwhelmed"),
        ("I'm angry", "I am angry at someone"),
        ("I can't sleep", "I can't sleep at night"),
        ("Fear of failure", "I have fear of failure in my exam"),
        ("Career confusion", "I am confused about my career path"),
        ("Family tension", "There is tension in my family"),
        ("I feel alone", "I feel lonely and sad"),
        ("Why meditate?", "Why should I meditate daily"),
        ("How to focus?", "How do I focus while studying"),
        ("Grief and loss", "I am grieving the loss of a loved one"),
        ("How to forgive?", "How do I forgive someone who hurt me"),
        ("Finding purpose", "I want to find my purpose in life")
    ]

    private static let topics: [Topic] = [
        Topic(keys: ["stress", "stressed", "pressure", "overwhelm", "burnout"], hiKeys: ["तनाव", "दबाव"],
              moods: ["Worried", "Tired"],
              intro: "I hear you. When the weight feels heavy, remember this:",
              introHi: "मैं समझता हूँ। जब भार भारी लगे, तब यह याद रखिए:"),
        Topic(keys: ["anxious", "anxiety", "worry", "worried", "panic", "overthinking"], hiKeys: ["चिंता", "घबरा"],
              moods: ["Worried", "Lost"],
              intro: "Do not carry tomorrow's burden today. Hear this:",
              introHi: "कल का बोझ आज मत उठाइए। यह सुनिए:"),
        Topic(keys: ["afraid", "fear", "scared", "terrified"], hiKeys: ["डर", "भय"],
              moods: ["Worried", "Sad"],
              intro: "Fear loses size when you look at it beside the soul. Hear this:",
              introHi: "जब आप भय को आत्मा के पास रखकर देखते हैं, तब वह छोटा हो जाता है। यह सुनिए:"),
        Topic(keys: ["sad", "sadness", "depress", "cry", "tears", "heartbroken", "breakup"], hiKeys: ["दुख", "उदास", "रो"],
              moods: ["Sad"],
              intro: "Even Arjuna despaired on the battlefield — and he found light. So will you:",
              introHi: "अर्जुन भी युद्धभूमि में टूटे थे — और उन्हें प्रकाश मिला। आपको भी मिलेगा:"),
        Topic(keys: ["lonely", "alone", "nobody", "isolated", "no friends"], hiKeys: ["अकेल"],
              moods: ["Sad", "Grateful"],
              intro: "You are not as alone as the silence suggests. Hear this:",
              introHi: "आप उतने अकेले नहीं हैं जितना यह मौन कहता है। यह सुनिए:"),
        Topic(keys: ["grief", "grieving", "lost someone", "passed away", "died", "mourning"], hiKeys: ["शोक", "खो दिया"],
              moods: ["Sad", "Lost"],
              intro: "What you love has not perished — only changed form. This is the deepest consolation:",
              introHi: "जिससे आप प्रेम करते हैं वह नष्ट नहीं हुआ — केवल रूप बदला है। यह गहरी सांत्वना है:"),
        Topic(keys: ["angry", "anger", "rage", "furious", "irritated", "frustrated", "mad at", "resent"], hiKeys: ["गुस्सा", "क्रोध"],
              moods: ["Angry"],
              intro: "Anger is fire that burns its own vessel first. The Gita teaches:",
              introHi: "क्रोध वह अग्नि है जो पहले अपने ही पात्र को जलाती है। गीता सिखाती है:"),
        Topic(keys: ["tired", "exhausted", "no energy", "give up", "quit", "can't go on", "drained"], hiKeys: ["थक"],
              moods: ["Tired"],
              intro: "Rest, but do not abandon the path. Even a little effort protects you:",
              introHi: "विश्राम कीजिए, पर मार्ग मत छोड़िए। थोड़ा-सा प्रयास भी आपकी रक्षा करता है:"),
        Topic(keys: ["lost", "direction", "purpose", "confused", "what should i do", "which way", "meaning of life"], hiKeys: ["उद्देश्य", "रास्ता", "भटक"],
              moods: ["Lost", "Focus"],
              intro: "When the road is unclear, your own road is always the right one:",
              introHi: "जब रास्ता स्पष्ट न हो, तब अपना रास्ता ही सही रास्ता होता है:"),
        Topic(keys: ["career", "job", "work stress", "boss", "office", "interview", "promotion"], hiKeys: ["नौकरी", "करियर"],
              moods: ["Lost", "Focus"],
              intro: "Your work is your offering — the result was never yours to carry:",
              introHi: "आपका कर्म ही आपका अर्पण है — फल कभी आपका बोझ नहीं था:"),
        Topic(keys: ["peace", "calm", "quiet", "still", "peaceful mind"], hiKeys: ["शांति", "सुकून"],
              moods: ["Peaceful"],
              intro: "Peace is not found — it is uncovered, beneath the noise:",
              introHi: "शांति मिलती नहीं — वह शोर के नीचे से खुलती है:"),
        Topic(keys: ["focus", "distracted", "concentrate", "study", "studying", "procrastinat", "discipline", "mind wanders"], hiKeys: ["एकाग्र", "ध्यान नहीं"],
              moods: ["Focus"],
              intro: "The restless mind is tamed by practice, not by force:",
              introHi: "चंचल मन अभ्यास से वश में आता है, बल से नहीं:"),
        Topic(keys: ["exam", "test", "marks", "result", "failure", "fail", "failures"], hiKeys: ["परीक्षा", "पेपर"],
              moods: ["Focus", "Worried"],
              intro: "Equal in success and failure — that evenness is Yoga itself:",
              introHi: "सफलता और असफलता में समान रहना — वही योग है:"),
        Topic(keys: ["grateful", "gratitude", "thank", "blessed", "happy", "joy"], hiKeys: ["कृतज्ञ", "खुश"],
              moods: ["Grateful"],
              intro: "A grateful heart is already walking with Me:",
              introHi: "कृतज्ञ हृदय मेरे साथ चल रहा है:"),
        Topic(keys: ["love", "relationship", "partner", "marriage", "girlfriend", "boyfriend", "fight with"], hiKeys: ["प्यार", "रिश्ता"],
              moods: ["Peaceful", "Sad"],
              intro: "Act with love, release the fruit of it. This holds for all bonds:",
              introHi: "प्रेम से कर्म कीजिए, फल छोड़ दीजिए। यह हर रिश्ते पर लागू होता है:"),
        Topic(keys: ["family", "parents", "mother", "father", "children", "household", "home tension"], hiKeys: ["परिवार", "माता", "पिता"],
              moods: ["Peaceful", "Angry"],
              intro: "Family is where karma teaches its hardest lessons with its softest faces. Hold this:",
              introHi: "परिवार वहीं है जहाँ कर्म सबसे कठिन पाठ सबसे कोमल चेहरों से सिखाता है। यह थामिए:"),
        Topic(keys: ["forgive", "forgiveness", "grudge", "hate someone", "can't let go"], hiKeys: ["माफ", "क्षमा"],
              moods: ["Angry", "Peaceful"],
              intro: "Forgiveness frees the one who gives it most of all. Hear this:",
              introHi: "क्षमा सबसे अधिक उसे मुक्त करती है जो क्षमा करता है। यह सुनिए:"),
        Topic(keys: ["duty", "karma", "dharma", "responsibility", "obligation"], hiKeys: ["कर्तव्य", "धर्म"],
              moods: ["Focus", "Worried"],
              intro: "Do your part fully — the rest was never your burden:",
              introHi: "अपना हिस्सा पूरा कीजिए — शेष कभी आपका बोझ नहीं था:"),
        Topic(keys: ["death", "dying", "die", "immortal", "soul", "afterlife"], hiKeys: ["मृत्यु", "आत्मा"],
              moods: ["Lost"],
              intro: "The soul is never slain. This is the deepest consolation:",
              introHi: "आत्मा कभी मारी नहीं जाती। यह गहरी सांत्वना है:"),
        Topic(keys: ["ego", "pride", "arrogant", "humble", "humility", "jealous", "envy", "comparison"], hiKeys: ["अहंकार", "ईर्ष्या"],
              moods: ["Peaceful"],
              intro: "The one free of ego is dear to Me. Reflect on this:",
              introHi: "जो अहंकार से मुक्त है, वही मुझे प्रिय है। इस पर विचार कीजिए:"),
        Topic(keys: ["god", "krishna", "devotion", "bhakti", "pray", "prayer", "faith", "believe"], hiKeys: ["भक्ति", "प्रार्थना", "ईश्वर"],
              moods: ["Grateful"],
              intro: "Whatever you do, do it as an offering — and I receive it with love:",
              introHi: "जो भी करें, उसे अर्पण समझकर करें — मैं उसे प्रेम से स्वीकार करता हूँ:"),
        Topic(keys: ["success", "win", "achieve", "ambition", "goals"], hiKeys: ["सफल", "लक्ष्य"],
              moods: ["Focus", "Grateful"],
              intro: "Act with an even mind, and success follows without disturbing you:",
              introHi: "समान मन से कर्म कीजिए, सफलता बिना विचलित किए पीछे आएगी:"),
        Topic(keys: ["sleep", "insomnia", "restless night", "can't sleep", "awake at night"], hiKeys: ["नींद", "अनिद्रा"],
              moods: ["Tired", "Peaceful"],
              intro: "A mind held in the present rests easily. Before sleep, hold this:",
              introHi: "वर्तमान में टिका मन सहज आराम पाता है। सोने से पहले यह थामिए:"),
        Topic(keys: ["meditate", "meditation", "why meditate", "how to meditate"], hiKeys: ["ध्यान"],
              moods: ["Peaceful", "Focus"],
              intro: "Meditation is the art of coming home to yourself. Begin here:",
              introHi: "ध्यान स्वयं के घर लौटने की कला है। यहाँ से आरंभ कीजिए:"),
        Topic(keys: ["health", "illness", "sick", "pain", "body", "disease"], hiKeys: ["बीमार", "स्वास्थ्य", "दर्द"],
              moods: ["Tired", "Sad"],
              intro: "The body has its seasons — the soul remains untouched. Hold this:",
              introHi: "शरीर के अपने मौसम हैं — आत्मा अछूती रहती है। यह थामिए:"),
        Topic(keys: ["money", "debt", "financial", "poor", "broke", "wealth"], hiKeys: ["पैसा", "कर्ज", "धन"],
              moods: ["Worried", "Grateful"],
              intro: "Wealth comes and goes; what you are remains. Steady yourself with this:",
              introHi: "धन आता-जाता है; जो आप हैं वह रहता है। इससे स्वयं को स्थिर कीजिए:"),
        Topic(keys: ["discipline", "lazy", "laziness", "motivation", "can't start", "habit"], hiKeys: ["आलस", "आदत"],
              moods: ["Focus", "Tired"],
              intro: "Discipline is remembering what you want. Begin small, begin now:",
              introHi: "अनुशासन यह याद रखना है कि आप क्या चाहते हैं। छोटा आरंभ कीजिए, अभी:"),
        Topic(keys: ["guilt", "regret", "ashamed", "my fault", "mistake"], hiKeys: ["पछतावा", "अपराध"],
              moods: ["Sad", "Lost"],
              intro: "The boat of knowledge carries every repentant heart. Hear this:",
              introHi: "ज्ञान की नौका हर पश्चातापी हृदय को पार लगाती है। यह सुनिए:")
    ]

    /// Test seam. A topic without a Hindi opener produces a reply that opens in
    /// English and cites in Hindi, so the count of translated openers is part of
    /// the engine's contract, not a private detail — asserted in
    /// KrishnaGuideEngineTests.
    static var debugOpenerCount: (total: Int, translated: Int) {
        (topics.count, topics.filter { !$0.introHi.isEmpty }.count)
    }

    /// Stable across launches — String.hashValue is seeded per-process, so the
    /// old rotation handed a different verse for the same question every run.
    private static func stableHash(_ s: String) -> Int {
        s.unicodeScalars.reduce(5381) { ($0 &* 33 &+ Int($1.value)) & 0x7FFFFFFF }
    }    /// How well one topic answers a question: how many DISTINCT regions of it
    /// the question matches, and how late the last region sits.
    ///
    /// The regions matter more than the raw hits. "I can't sleep before my
    /// exam" contains both "sleep" and "can't sleep", and counting keys
    /// separately scored the sleep topic 2 — beating exam's 1 — on a question
    /// that is really about the exam. All overlapping matches are merged into
    /// one region and the count is regions, so double-matching the same words
    /// cannot inflate a score. A tie goes to the topic matched LATEST in the
    /// sentence: in "…before my exam", the trailing clause is what is asked.
    /// Offsets from the Hindi haystack are only compared when a question mixes
    /// scripts, which is rare and only affects the tiebreak.
    private static func score(_ topic: Topic, in q: String, raw: String)
    -> (phrases: Int, last: Int) {
        var spans: [(start: Int, end: Int)] = []
        for (haystack, keys) in [(q, topic.keys), (raw, topic.hiKeys)] {
            for key in keys {
                var from = haystack.startIndex
                while let found = haystack.range(of: key, range: from..<haystack.endIndex) {
                    spans.append((haystack.distance(from: haystack.startIndex,
                                                    to: found.lowerBound),
                                  haystack.distance(from: haystack.startIndex,
                                                    to: found.upperBound)))
                    from = found.upperBound
                }
            }
        }
        guard !spans.isEmpty else { return (0, -1) }

        spans.sort { $0.start < $1.start }
        var merged: [(start: Int, end: Int)] = []
        for span in spans {
            if var current = merged.last, span.start <= current.end {
                current.end = max(current.end, span.end)
                merged[merged.count - 1] = current
            } else {
                merged.append(span)
            }
        }
        return (merged.count, merged.last!.end)
    }

    static func respond(to input: String) -> GuideMessage {
        let isHi = LanguageManager.shared.current == .hindi
        let q = input.lowercased()

        // 1 — Score every topic; the best answer to what was actually asked
        //    wins, with ties going to the latest match.
        var best: (topic: Topic, phrases: Int, last: Int)?
        for topic in topics {
            let (phrases, last) = score(topic, in: q, raw: input)
            guard phrases > 0 else { continue }
            if best == nil || phrases > best!.phrases
                || (phrases == best!.phrases && last > best!.last) {
                best = (topic, phrases, last)
            }
        }

        if let hit = best, let verse = pickVerse(for: hit.topic.moods, seed: input) {
            return grounded(isHi ? hit.topic.introHi : hit.topic.intro, verse: verse, isHi: isHi)
        }

        // 2 — Greetings & identity
        if ["hi", "hello", "hey", "namaste", "hare krishna", "pranam", "good morning", "good evening", "good night"].contains(where: { q.contains($0) }) {
            let name = AppStore.shared.profile.name
            return GuideMessage(isUser: false,
                                text: isHi
                                    ? "नमस्ते, \(name). मैं यहीं हूँ — बताइए, आज मन पर क्या है।"
                                    : "Namaste, \(name). I am here with you — tell me what weighs on your heart today.",
                                verse: nil)
        }

        // 3 — Text match: even unlisted topics deserve a RELEVANT verse, not a
        // random one. The question's own words are looked up in the verses.
        if let matched = matchVerseText(q) {
            return grounded(isHi
                            ? "यह सुनकर अच्छा लगा। इस पर गीता का उत्तर सुनिए:"
                            : "Thank you for naming it. Here is what the Gita says to that:",
                            verse: matched, isHi: isHi)
        }

        // 4 — Fallback: a rotating verse of comfort from the whole Gita set.
        let all = gitaVersesByMood.values.flatMap { $0 }
        let v = all[stableHash(q) % all.count]
        return grounded(isHi
                        ? "जो भी मन में है, गीता के पास उसके लिए एक दीपक है। इसे थोड़ी देर साथ रखिए:"
                        : "Whatever is on your heart, the Gita has a lamp for it. Sit with this for a moment:",
                        verse: v, isHi: isHi)
    }

    /// The reply NAMES its source and applies the verse's own authored meaning —
    /// the scripture card below the bubble shows the verse itself.
    private static func grounded(_ intro: String, verse: GitaVerse, isHi: Bool) -> GuideMessage {
        let application = isHi ? verse.whyHi : verse.why
        let citation = isHi ? "गीता \(verse.ref) इसी बात पर:" : "Gita \(verse.ref) speaks to exactly this:"
        let text = application.isEmpty
            ? intro
            : "\(intro)\n\n\(citation) \(application)"
        return GuideMessage(isUser: false, text: text, verse: verse)
    }

    private static func pickVerse(for moods: [String], seed: String) -> GitaVerse? {
        let verses = moods.compactMap { gitaVersesByMood[$0] }.flatMap { $0 }
        guard !verses.isEmpty else { return nil }
        return verses[stableHash(seed) % verses.count]
    }

    /// Scores every verse by how many of the question's meaningful words appear
    /// in the verse's English line or its authored meaning.
    private static func matchVerseText(_ q: String) -> GitaVerse? {
        let words = q.split(separator: " ")
            .map(String.init)
            .filter { $0.count > 2 }
        guard words.count >= 2 else { return nil }
        var bestVerse: GitaVerse?
        var bestScore = 0
        for v in allGitaVerses {
            let haystack = "\(v.english) \(v.why)".lowercased()
            let score = words.reduce(0) { $0 + (haystack.contains($1) ? 1 : 0) }
            if score > bestScore { bestScore = score; bestVerse = v }
        }
        // Require more than a stray word to claim relevance.
        return bestScore >= 2 ? bestVerse : nil
    }
}

// MARK: - Chat with Krishna screen
struct KrishnaGuideView: View {
    @State private var messages: [GuideMessage] = []
    @State private var input = ""
    @State private var isTyping = false
    @FocusState private var inputFocused: Bool
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        ZStack {
            // Warm chat background matching the app's palette
            Color.adaptiveBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                chatHeader
                Divider().overlay(Color.adaptiveHairline)

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            // Opening welcome (only if chat is empty)
                            if messages.isEmpty {
                                welcomeCard
                                starterChips
                            }
                            ForEach(messages) { m in
                                bubble(m).id(m.id)
                            }
                            if isTyping {
                                HStack {
                                    typingDots
                                    Spacer()
                                }
                                .padding(.leading, 20)
                            }
                        }
                        .padding(.vertical, 14)
                    }
                    .onChange(of: messages.count) {
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo(messages.last?.id, anchor: .bottom)
                        }
                    }
                    .onChange(of: isTyping) { _, t in
                        if t { proxy.scrollTo(messages.last?.id, anchor: .bottom) }
                    }
                }

                inputBar
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.adaptiveBackground, for: .navigationBar)
    }

    // MARK: Header strip (subtitle under the nav title)
    private var chatHeader: some View {
        HStack(spacing: 12) {
            Image("LogoMark")
                .resizable().scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.5), lineWidth: 1))
            VStack(alignment: .leading, spacing: 1) {
                Text(loc(.guideHeaderTitle))
                    .font(.custom("Georgia", size: 16).bold())
                    .foregroundColor(.adaptiveText)
                Text(loc(.guideHeaderSub))
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
    }

    private var welcomeCard: some View {
        VStack(spacing: 10) {
            Image("IconLotus")
                .resizable().scaledToFit()
                .frame(width: 34, height: 34)
                .foregroundColor(.adaptiveGold)
            Text(loc(.guideWelcomeTitle))
                .font(.custom("Georgia", size: 19).bold())
                .foregroundColor(.adaptiveText)
            Text(loc(.guideWelcomeSub))
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundColor(.adaptiveSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .padding(.horizontal, 20)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .padding(.horizontal, 18)
        .padding(.top, 10)
    }

    // Suggested conversation starters (tap to ask)
    private var starterChips: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(loc(.guideTryAsking))
                .font(.system(size: 11, weight: .semibold))
                .tracking(1)
                .foregroundColor(.adaptiveSecondary)
                .padding(.horizontal, 4)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(KrishnaGuideEngine.suggestedChips.prefix(6), id: \.query) { chip in
                        Button {
                            input = chip.query
                            send()
                        } label: {
                            Text(chip.label)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.adaptiveText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(Color.adaptiveCard))
                                .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.4), lineWidth: 1))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(isHi ? "पूछें: \(chip.label)" : "Ask: \(chip.label)")
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(.horizontal, 14)
    }

    // MARK: Message bubbles
    private func bubble(_ m: GuideMessage) -> some View {
        HStack(alignment: .bottom, spacing: 10) {
            if m.isUser { Spacer(minLength: 44) }

            VStack(alignment: m.isUser ? .trailing : .leading, spacing: 8) {
                Text(m.text)
                    .font(.system(size: 15))
                    .foregroundColor(m.isUser ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 11)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(m.isUser ? AnyShapeStyle(Color.adaptiveGold)
                                            : AnyShapeStyle(Color.adaptiveCard))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(m.isUser ? Color.clear : Color.adaptiveHairline, lineWidth: 1)
                    )

                // Krishna's replies carry the actual scripture card
                if let v = m.verse {
                    VStack(spacing: 8) {
                        Text(v.sanskrit)
                            .font(.system(size: 15))
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .foregroundColor(.adaptiveText)
                        Rectangle().fill(Color.adaptiveGold.opacity(0.4)).frame(width: 40, height: 1)
                        Text("\"\(v.english)\"")
                            .font(.custom("Georgia", size: 13).italic())
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .foregroundColor(.adaptiveSecondary)
                        Text(isHi ? "— भगवद् गीता · \(v.ref)" : "— Bhagavad Gita · \(v.ref)")
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(0.5)
                            .foregroundColor(.adaptiveGold)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.adaptiveCard.opacity(0.9))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color.adaptiveGold.opacity(0.12), radius: 12, y: 5)

                    // Follow-up chips after each Krishna reply
                    if m.id == messages.last?.id, !isTyping {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(KrishnaGuideEngine.suggestedChips.shuffled().prefix(3), id: \.query) { chip in
                                    Button {
                                        input = chip.query
                                        send()
                                    } label: {
                                        Text(chip.label)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(.adaptiveText)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(Capsule().fill(Color.adaptiveGold.opacity(0.10)))
                                            .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
                                    }
                                    .buttonStyle(SmoothPressStyle())
                                    .accessibilityLabel(isHi ? "पूछें: \(chip.label)" : "Ask: \(chip.label)")
                                }
                            }
                        }
                        .padding(.top, 2)
                    }
                }
            }

            if !m.isUser { Spacer(minLength: 44) }
        }
        .padding(.horizontal, 18)
    }

    private var typingDots: some View {
        HStack(spacing: 5) {
            ForEach(0..<3) { i in
                Circle()
                    .fill(Color.adaptiveSecondary)
                    .frame(width: 7, height: 7)
                    .opacity(isTyping ? 0.9 : 0.3)
                    .animation(.easeInOut(duration: 0.5).repeatForever().delay(Double(i) * 0.18), value: isTyping)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Capsule().fill(Color.adaptiveCard))
    }

    // MARK: Input bar
    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField(loc(.guideInputPlaceholder), text: $input, axis: .vertical)
                .font(.system(size: 15))
                .foregroundColor(.adaptiveText)
                .lineLimit(1...4)
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
                .background(Capsule().fill(Color.adaptiveCard))
                .overlay(Capsule().stroke(Color.adaptiveHairline, lineWidth: 1))
                .focused($inputFocused)
                .submitLabel(.send)
                .onSubmit(send)

            Button(action: send) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(Color.adaptiveGold))
            }
            .buttonStyle(SmoothPressStyle())
            .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(input.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
            .accessibilityLabel(loc(.guideSend))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.adaptiveBackground.opacity(0.96))
    }

    private func send() {
        let text = input.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !isTyping else { return }
        input = ""
        inputFocused = false
        Haptics.tap()

        messages.append(GuideMessage(isUser: true, text: text, verse: nil))
        isTyping = true

        // Small human-like delay so the moment feels considered, not instant.
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            let reply = KrishnaGuideEngine.respond(to: text)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                isTyping = false
                messages.append(reply)
            }
            Haptics.success()
        }
    }
}
