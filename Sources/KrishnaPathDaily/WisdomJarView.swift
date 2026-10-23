import SwiftUI

// MARK: - Wisdom Jar
// A physical-feel ritual: close your eyes, reach into the jar, and let one
// (or two) messages find you. Furthest thing from a slot machine: the jar
// is still, the pick is slow, and the reveal is quiet.
//
// Mood Picker = you tell the app how you feel.
// Wisdom Jar  = you stop choosing and let a message surprise you.

// MARK: - Card content
// Original Krishna Path wording. Scripture references point at the app's own
// public-domain library (Shri Purohit Swami, 1935) — never a copied translation.

struct WisdomCard: Identifiable, Hashable {
    let id: String
    let title: String
    let titleHi: String
    let message: String
    let messageHi: String
    let teaching: String
    let teachingHi: String
    let chapter: Int
    let verse: Int
    let accent: Color

    var ref: String { "Bhagavad Gita \(chapter).\(verse)" }
    var libraryVerse: GitaLibraryVerse? { GitaLibrary.verse(chapter: chapter, verse: verse) }

    func title(_ isHi: Bool) -> String { isHi ? titleHi : title }
    func message(_ isHi: Bool) -> String { isHi ? messageHi : message }
    func teaching(_ isHi: Bool) -> String { isHi ? teachingHi : teaching }

    // MARK: Today's small step
    /// One concrete action per card. Kept as a lookup keyed by id so the card
    /// literals above stay readable — and so a card can never ship without a step
    /// (a unit test asserts every card has one).
    static let steps: [String: (en: String, hi: String)] = [
        "peace": ("Choose one task. Do it fully. Leave the result alone today.",
                  "एक काम चुनो। उसे पूरा करो। आज परिणाम को छोड़ दो।"),
        "clarity": ("Write only the next single step — not the whole plan — and do that one.",
                    "केवल अगला एक कदम लिखो — पूरी योजना नहीं — और वही करो।"),
        "courage": ("Begin the thing you have been circling. Five minutes is enough to start.",
                    "जिस काम को तुम टालते रहे हो, उसे शुरू करो। पाँच मिनट पर्याप्त हैं।"),
        "patience": ("Repeat yesterday's small practice. Same size. No increase.",
                     "कल का छोटा अभ्यास दोहराओ। उतना ही। बढ़ाना नहीं।"),
        "love": ("Say one kind sentence to someone who expects nothing from you.",
                 "किसी ऐसे व्यक्ति से एक कोमल वाक्य कहो, जो तुमसे कुछ नहीं चाहता।"),
        "lettingGo": ("Name what is not yours to control, then give your time to the part that is.",
                      "जो तुम्हारे वश में नहीं है उसे नाम दो, और समय उस हिस्से को दो जो तुम्हारा है।"),
        "gratitude": ("Offer something today — water, a flower, a meal — and want nothing back.",
                      "आज कुछ अर्पित करो — जल, फूल, भोजन — और बदले में कुछ न चाहो।"),
        "focus": ("Put one thing away. Work on what remains until it is finished.",
                  "एक चीज़ हटा दो। जो बचा है उसे पूरा होने तक करो।"),
        "strength": ("When discomfort comes today, name it: 'This is weather.' Then continue.",
                     "आज जब असहजता आए, कहो: 'यह मौसम है।' फिर आगे बढ़ो।"),
        "surrender": ("Hand one worry over in words: 'I am not carrying this alone.'",
                      "एक चिंता शब्दों में सौंप दो: 'यह बोझ मैं अकेले नहीं ढो रहा।'"),
        "discipline": ("Keep the practice small enough that today you cannot fail it.",
                       "अभ्यास इतना छोटा रखो कि आज वह टूट ही न सके।"),
        "hope": ("Recall one thing you survived that you were sure you would not.",
                 "एक बात याद करो जिसे तुमने पार किया, जिसके बारे में तुम्हें लगा था कि नहीं कर पाओगे।"),
        "forgiveness": ("Bring one person to mind. Say silently: 'I release what I no longer need to carry.'",
                        "एक व्यक्ति का स्मरण करो। मन में कहो: 'जो अब ढोना नहीं है, उसे छोड़ता हूँ।'"),
        "beginAgain": ("Pick the smallest version of the practice you stopped. Do only that much today.",
                       "जो अभ्यास छूट गया, उसका सबसे छोटा रूप चुनो। आज बस उतना ही करो।"),
        "anger": ("Before you answer the thing that is burning, take one slow breath and say: 'Not yet.'",
                  "जो बात जल रही है, उसका उत्तर देने से पहले एक धीमी साँस लो और कहो: 'अभी नहीं।'"),
        "grief": ("Let yourself feel it for two minutes. Then do one ordinary kind thing for your body.",
                  "दो मिनट उसे महसूस करने दो। फिर शरीर के लिए एक साधारण प्रेम का काम करो।"),
        "comparison": ("Close the app you compare yourself in for the rest of today. Do one thing that is only yours.",
                       "जिस ऐप में तुम तुलना करते हो, आज के लिए बंद रखो। एक काम करो जो केवल तुम्हारा है।"),
        "worry": ("Write the worry in one line. Under it write the one thing you can do about it today.",
                  "चिंता को एक पंक्ति में लिखो। उसके नीचे लिखो कि आज तुम क्या कर सकते हो।"),
        "service": ("Do one small useful thing for someone today without telling them it was you.",
                    "आज किसी के लिए एक छोटा उपयोगी काम करो, और बताओ भी नहीं।"),
        "silence": ("Keep ten minutes of today wordless — no screen, no talking. Just listen.",
                    "आज दस मिनट बिना बोले रहो — न स्क्रीन, न बात। बस सुनो।")
    ]

    var stepEn: String { Self.steps[id]?.en ?? "" }
    var stepHi: String { Self.steps[id]?.hi ?? "" }
    func step(_ isHi: Bool) -> String { isHi ? stepHi : stepEn }

    static let all: [WisdomCard] = [
        WisdomCard(id: "peace", title: "PEACE", titleHi: "शांति",
                   message: "You do not have to solve everything today. A steady effort, offered without fear, is already enough.",
                   messageHi: "आज सब कुछ सुलझाना ज़रूरी नहीं। भय के बिना किया गया स्थिर प्रयास ही पर्याप्त है।",
                   teaching: "Peace is not the absence of difficulty. It is meeting difficulty evenly — doing what is yours to do, and leaving the rest.",
                   teachingHi: "शांति कठिनाई के अभाव में नहीं है। वह कठिनाई को समभाव से मिलने में है — जो तुम्हारा कर्म है वह करो, शेष छोड़ दो।",
                   chapter: 2, verse: 48, accent: Color(red: 0.42, green: 0.36, blue: 0.66)),
        WisdomCard(id: "clarity", title: "CLARITY", titleHi: "स्पष्टता",
                   message: "When the mind grows still, the next step becomes visible. Do only what belongs to today.",
                   messageHi: "मन जब शांत होता है, अगला कदम दिखने लगता है। केवल आज का काम करो।",
                   teaching: "Clarity is not a flash of genius. It is what remains when the noise settles — one honest next step.",
                   teachingHi: "स्पष्टता कोई चमत्कार नहीं है। वह शोर थमने पर बची हुई एक सच्ची दिशा है।",
                   chapter: 2, verse: 50, accent: Color(red: 0.20, green: 0.36, blue: 0.58)),
        WisdomCard(id: "courage", title: "COURAGE", titleHi: "साहस",
                   message: "You do not need certainty before you begin. Act with steadiness, and let the result rest where it belongs.",
                   messageHi: "शुरू करने से पहले निश्चितता ज़रूरी नहीं। स्थिर होकर कर्म करो, फल को वहीं रहने दो जहाँ वह है।",
                   teaching: "Courage is not confidence in the outcome. It is willingness to act while the outcome is still unknown.",
                   teachingHi: "साहस परिणाम पर विश्वास नहीं है। साहस अनिश्चितता में भी कर्म करने का साहस है।",
                   chapter: 2, verse: 47, accent: Color(red: 0.74, green: 0.44, blue: 0.22)),
        WisdomCard(id: "patience", title: "PATIENCE", titleHi: "धैर्य",
                   message: "Let growth take its own time. A quiet step, repeated, is still progress.",
                   messageHi: "विकास अपना समय लेता है। धीरे-धीरे दोहराया गया कदम भी प्रगति है।",
                   teaching: "The mind is trained by repetition, not by intensity. What you do gently, daily, becomes your nature.",
                   teachingHi: "मन तीव्रता से नहीं, अभ्यास से सधता है। जो तुम धीरे-धीरे रोज़ करते हो, वही तुम्हारा स्वभाव बन जाता है।",
                   chapter: 6, verse: 35, accent: Color(red: 0.34, green: 0.55, blue: 0.42)),
        WisdomCard(id: "love", title: "LOVE", titleHi: "प्रेम",
                   message: "Let the next small thing you do be kind. That alone is enough for this moment.",
                   messageHi: "अगला छोटा-सा काम प्रेम से करो। इस क्षण के लिए इतना ही बहुत है।",
                   teaching: "Devotion rarely arrives as a great gesture. It arrives in ordinary kindness, offered without wanting anything back.",
                   teachingHi: "भक्ति बड़े कर्मों में नहीं आती। वह रोज़ की छोटी दया में आती है, बिना कुछ पाने की चाह के।",
                   chapter: 12, verse: 13, accent: Color(red: 0.78, green: 0.43, blue: 0.54)),
        WisdomCard(id: "lettingGo", title: "LETTING GO", titleHi: "छोड़ना",
                   message: "Give your full effort, then release what was never yours to control.",
                   messageHi: "पूरा प्रयास करो, फिर जो तुम्हारे वश में नहीं था उसे छोड़ दो।",
                   teaching: "Effort is yours. Timing, praise, loss and gain are not. Holding both at once is what tires the heart.",
                   teachingHi: "प्रयास तुम्हारा है। समय, प्रशंसा, हानि और लाभ तुम्हारे नहीं। दोनों को एक साथ पकड़े रहना ही मन को थकाता है।",
                   chapter: 18, verse: 63, accent: Color(red: 0.54, green: 0.45, blue: 0.30)),
        WisdomCard(id: "gratitude", title: "GRATITUDE", titleHi: "कृतज्ञता",
                   message: "Notice one thing that is already good. Gratitude softens the edges of a hard day.",
                   messageHi: "जो पहले से अच्छा है, उसे देखो। कृतज्ञता कठिन दिन को कोमल बना देती है।",
                   teaching: "Whatever is offered with a sincere heart — a leaf, water, a flower — is received. Nothing small is wasted.",
                   teachingHi: "जो शुद्ध भाव से अर्पित हो — पत्ता, जल, फूल — वह स्वीकार किया जाता है। छोटा कुछ भी व्यर्थ नहीं जाता।",
                   chapter: 9, verse: 26, accent: Color(red: 0.84, green: 0.66, blue: 0.24)),
        WisdomCard(id: "focus", title: "FOCUS", titleHi: "एकाग्रता",
                   message: "Return to the work in front of you. One sincere action outweighs ten scattered ones.",
                   messageHi: "सामने रखे काम पर लौट आओ। एक सच्चा कर्म दस बिखरे प्रयासों से बड़ा है।",
                   teaching: "Attention is the offering. Whatever your hands are doing, let your mind be there too.",
                   teachingHi: "ध्यान ही अर्पण है। जो काम हाथ कर रहे हैं, मन भी वहीं रहे।",
                   chapter: 3, verse: 19, accent: Color(red: 0.22, green: 0.56, blue: 0.58)),
        WisdomCard(id: "strength", title: "STRENGTH", titleHi: "बल",
                   message: "What comes and goes is weather. You are the sky it moves through.",
                   messageHi: "जो आता-जाता है वह मौसम है। तुम वह आकाश हो जिससे वह गुज़रता है।",
                   teaching: "Heat and cold, pleasure and pain, praise and blame — all touch the body and pass. The one who watches them is not shaken.",
                   teachingHi: "सर्दी-गर्मी, सुख-दुःख, प्रशंसा-निंदा — सब शरीर को छूकर चले जाते हैं। जो इन्हें देखता है, वह विचलित नहीं होता।",
                   chapter: 2, verse: 14, accent: Color(red: 0.36, green: 0.42, blue: 0.68)),
        WisdomCard(id: "surrender", title: "SURRENDER", titleHi: "समर्पण",
                   message: "You are not carrying this alone. Set it down, and let the way be shown to you.",
                   messageHi: "यह बोझ अकेले नहीं उठाया जा रहा। उसे रख दो, मार्ग दिखा दिया जाएगा।",
                   teaching: "Surrender is not giving up. It is finally putting down the weight you were never meant to hold alone.",
                   teachingHi: "समर्पण हारना नहीं है। यह उस बोझ को रख देना है जो अकेले उठाने के लिए नहीं था।",
                   chapter: 18, verse: 66, accent: Color(red: 0.62, green: 0.50, blue: 0.24)),
        WisdomCard(id: "discipline", title: "DISCIPLINE", titleHi: "अनुशासन",
                   message: "Steady practice, kindly repeated, is what trains the mind. Not intensity — consistency.",
                   messageHi: "धीरे-धीरे दोहराया गया अभ्यास ही मन को साधता है। तीव्रता नहीं — नियमितता।",
                   teaching: "A little, often, with kindness toward yourself, goes further than a great effort that exhausts you and stops.",
                   teachingHi: "थोड़ा-थोड़ा, नियमित रूप से, अपने प्रति कोमलता के साथ — यह उस बड़े प्रयास से आगे जाता है जो थका कर रुक जाता है।",
                   chapter: 6, verse: 16, accent: Color(red: 0.46, green: 0.38, blue: 0.58)),
        WisdomCard(id: "hope", title: "HOPE", titleHi: "आशा",
                   message: "What you truly are has never been damaged. Nothing real in you can be lost.",
                   messageHi: "जो तुम सच में हो, वह कभी क्षतिग्रस्त नहीं हुआ। तुम्हारे भीतर का सच्चा कुछ खो नहीं सकता।",
                   teaching: "The deepest part of you was not born and does not die. Setbacks touch the story, never that.",
                   teachingHi: "तुम्हारा सबसे गहरा हिस्सा न जन्मता है न मरता है। उतार-चढ़ाव केवल कहानी को छूते हैं, उसे नहीं।",
                   chapter: 2, verse: 20, accent: Color(red: 0.28, green: 0.50, blue: 0.62)),
        WisdomCard(id: "forgiveness", title: "FORGIVENESS", titleHi: "क्षमा",
                   message: "You are allowed to put it down. Forgiveness is not approval — it is refusing to carry someone else's mistake any further.",
                   messageHi: "उसे रख देने की अनुमति तुम्हें है। क्षमा स्वीकृति नहीं — यह किसी और की भूल को और आगे ढोने से इनकार है।",
                   teaching: "The Gita counts forgiveness among the marks of a steady person — not because the harm was small, but because the heart holding it is the one that keeps suffering.",
                   teachingHi: "गीता क्षमा को स्थिर व्यक्ति के लक्षणों में गिनती है — इसलिए नहीं कि कष्ट छोटा था, बल्कि इसलिए कि उसे पकड़े रहने वाला हृदय ही कष्ट पाता है।",
                   chapter: 16, verse: 2, accent: Color(red: 0.58, green: 0.42, blue: 0.46)),
        WisdomCard(id: "beginAgain", title: "BEGIN AGAIN", titleHi: "फिर से आरंभ",
                   message: "Nothing you have done is wasted, and nothing is finished. Begin again from exactly where you are.",
                   messageHi: "तुमने जो किया वह व्यर्थ नहीं गया, और कुछ समाप्त भी नहीं हुआ। जहाँ हो, वहीं से फिर आरंभ करो।",
                   teaching: "Krishna tells Arjuna that no one who does good comes to ruin. A sincere effort is never cancelled by a gap — it only waits for you to return.",
                   teachingHi: "कृष्ण अर्जुन से कहते हैं कि जो अच्छा करता है उसका कभी अहित नहीं होता। सच्चा प्रयास विराम से समाप्त नहीं होता — वह केवल लौटने की प्रतीक्षा करता है।",
                   chapter: 6, verse: 40, accent: Color(red: 0.72, green: 0.52, blue: 0.26)),
        WisdomCard(id: "anger", title: "ANGER", titleHi: "क्रोध",
                   message: "Anger itself is not the problem. Acting from it is. Let it cool before you speak or decide.",
                   messageHi: "क्रोध स्वयं समस्या नहीं है। उससे प्रेरित होकर कर्म करना समस्या है। बोलने या निर्णय से पहले उसे ठंडा होने दो।",
                   teaching: "Krishna traces the chain plainly: from anger comes confusion, from confusion a loss of memory, and from that a loss of judgment. The break has to happen at the beginning — or not at all.",
                   teachingHi: "कृष्ण यह श्रृंखला स्पष्ट कहते हैं: क्रोध से मोह आता है, मोह से स्मृति भ्रमित होती है, और बुद्धि नष्ट हो जाती है। रोक आरंभ में लगती है — या कहीं नहीं।",
                   chapter: 2, verse: 63, accent: Color(red: 0.66, green: 0.30, blue: 0.28)),
        WisdomCard(id: "grief", title: "GRIEF", titleHi: "शोक",
                   message: "Grief is not a failure. You can mourn fully and still stand steady — those two have always lived together.",
                   messageHi: "शोक कमज़ोरी नहीं है। तुम पूरा शोक कर सकते हो और फिर भी स्थिर खड़े रह सकते हो — दोनों सदा साथ रहते हैं।",
                   teaching: "The Gita's first instruction is a tender one: it asks what is worth grieving for, and what is not. Honest sorrow is allowed; being crushed by it is not required.",
                   teachingHi: "गीता का पहला उपदेश कोमल है: वह पूछता है किसका शोक उचित है और किसका नहीं। सच्चा दुःख उचित है; उसमें टूट जाना अनिवार्य नहीं।",
                   chapter: 2, verse: 11, accent: Color(red: 0.38, green: 0.44, blue: 0.58)),
        WisdomCard(id: "comparison", title: "COMPARISON", titleHi: "तुलना",
                   message: "Another person's path is not your measure. Your own path, done imperfectly, is still yours.",
                   messageHi: "दूसरे का मार्ग तुम्हारा मापदंड नहीं है। अपना मार्ग, अधूरे ढंग से भी, तुम्हारा ही है।",
                   teaching: "Krishna says it plainly: better to do your own duty imperfectly than another's well. Comparison is a road with no end and no home.",
                   teachingHi: "कृष्ण स्पष्ट कहते हैं: दूसरे का कर्म भली-भाँति करने से अपना कर्तव्य अधूरे रूप में करना श्रेष्ठ है। तुलना के मार्ग का न अंत है, न घर।",
                   chapter: 3, verse: 35, accent: Color(red: 0.36, green: 0.34, blue: 0.62)),
        WisdomCard(id: "worry", title: "WORRY", titleHi: "चिंता",
                   message: "Worry rehearses a future you cannot hold. Do today's part, and let tomorrow arrive on its own.",
                   messageHi: "चिंता उस भविष्य का अभ्यास करती है जो तुम्हारे हाथ में नहीं। आज का हिस्सा करो, कल स्वयं आएगा।",
                   teaching: "Krishna's promise to those who keep him close is not that nothing will be hard — it is that what is needed will be carried and preserved. The next step, not the whole map.",
                   teachingHi: "जो कृष्ण को निकट रखते हैं, उन्हें वह वचन देते हैं: जो अभाव है उसे वहन करूँगा, और जो है उसे सुरक्षित रखूँगा। पूरा नक्शा नहीं — अगला कदम।",
                   chapter: 9, verse: 22, accent: Color(red: 0.22, green: 0.42, blue: 0.56)),
        WisdomCard(id: "service", title: "SERVICE", titleHi: "सेवा",
                   message: "Whatever your hands are doing today can be an offering. Nothing ordinary is wasted when it is given.",
                   messageHi: "आज तुम्हारे हाथ जो भी कर रहे हैं, वह अर्पण बन सकता है। दिया गया साधारण कर्म भी व्यर्थ नहीं जाता।",
                   teaching: "Krishna does not ask for special actions — eating, giving, even resting can be offered. Service begins exactly where the day already is.",
                   teachingHi: "कृष्ण विशेष कर्म नहीं माँगते — भोजन, दान, विश्राम भी अर्पित हो सकते हैं। सेवा वहीं शुरू होती है जहाँ दिन पहले से है।",
                   chapter: 9, verse: 27, accent: Color(red: 0.26, green: 0.52, blue: 0.40)),
        WisdomCard(id: "silence", title: "SILENCE", titleHi: "मौन",
                   message: "Not every thought needs to be spoken. Some clarity only arrives in the quiet you make for it.",
                   messageHi: "हर विचार कहा जाना आवश्यक नहीं। कुछ स्पष्टता उसी मौन में आती है जो तुम उसके लिए बनाते हो।",
                   teaching: "The Gita counts calm speech, and a mind at peace, among the forms of discipline. Silence is not absence — it is where you hear better.",
                   teachingHi: "गीता शांत वाणी और शांत मन को तप के रूपों में गिनती है। मौन शून्यता नहीं — वह स्थान है जहाँ सुनना सच्चा होता है।",
                   chapter: 17, verse: 16, accent: Color(red: 0.32, green: 0.50, blue: 0.52))
    ]
}

// MARK: - Session state machine (pure — unit-testable)

struct WisdomJarSession {
    enum Phase: Equatable { case entry, picking, revealing, result }

    /// How many cards the user asked to receive (1 or 2).
    private(set) var mode: Int = 1
    private(set) var phase: Phase = .entry
    /// Indexes into `WisdomCard.all`, in the order they were drawn.
    private(set) var drawn: [Int] = []

    static let maxCards = 2

    var pickedCards: [WisdomCard] { drawn.map { WisdomCard.all[$0] } }
    var cardsRemainingToPick: Int { max(mode - drawn.count, 0) }
    var canPickAnother: Bool { drawn.count < mode }
    /// True once the ritual has delivered what the user asked for.
    var isComplete: Bool { drawn.count >= mode }

    mutating func setMode(_ newMode: Int) {
        mode = min(max(newMode, 1), Self.maxCards)
        // Shrinking from two cards to one after a draw keeps the first card only.
        if drawn.count > mode { drawn = Array(drawn.prefix(mode)) }
    }

    mutating func beginPicking() {
        drawn = []
        phase = .picking
    }

    /// Draw one card that has not been drawn in this ritual yet.
    /// Returns `nil` when the ritual is already complete.
    @discardableResult
    mutating func pick<R: RandomNumberGenerator>(using generator: inout R) -> WisdomCard? {
        guard canPickAnother else { return nil }
        let pool = WisdomCard.all.indices.filter { !drawn.contains($0) }
        guard let idx = pool.randomElement(using: &generator) else { return nil }
        drawn.append(idx)
        phase = .revealing
        return WisdomCard.all[idx]
    }

    mutating func pick() -> WisdomCard? {
        var generator = SystemRandomNumberGenerator()
        return pick(using: &generator)
    }

    /// The reveal animation has finished — show the message.
    mutating func revealFinished() { phase = .result }

    /// Continuing the SAME hand (two-card mode) — back to the jar, keeping what was drawn.
    mutating func pickAnother() { phase = .picking }

    /// A fresh reach after the ritual is complete. The hand empties, so the jar can
    /// give again — without this, "Pick another card" left two cards in hand and the
    /// jar became untappable (the pick was refused as a duplicate).
    mutating func newHand() {
        drawn = []
        phase = .picking
    }

    /// App went to the background mid-reveal: never come back to a half-drawn
    /// card, settle on the message instead.
    mutating func reconcileAfterBackground() {
        if phase == .revealing { phase = .result }
    }

    mutating func reset() {
        drawn = []
        phase = .entry
    }
}

// MARK: - Hand-drawn card art (no bitmaps: crisp at any size, theme-adaptive)

struct WisdomCardBack: View {
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.12, green: 0.24, blue: 0.45),
                                              Color(red: 0.035, green: 0.067, blue: 0.12)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color(red: 0.91, green: 0.73, blue: 0.40), lineWidth: 2)
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(Color(red: 0.91, green: 0.73, blue: 0.40).opacity(0.45), lineWidth: 1)
                .padding(9)
            VStack(spacing: 14) {
                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 52, height: 52)
                    .foregroundColor(Color(red: 0.91, green: 0.73, blue: 0.40))
                Text(isHi ? "कृष्ण पाथ" : "KRISHNA PATH")
                    .font(.custom("Georgia", size: 15).bold())
                    .tracking(1.0)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundColor(Color(red: 1.0, green: 0.97, blue: 0.90))
                Text(isHi ? "विस्डम जार" : "WISDOM JAR")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(3)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundColor(Color(red: 0.91, green: 0.73, blue: 0.40))
            }
            .padding(14)
        }
        .aspectRatio(0.72, contentMode: .fit)
        .shadow(color: .black.opacity(0.5), radius: 26, x: 0, y: 18)
    }
}

/// The face of a drawn card: the blessing itself, in the card's own colour.
struct WisdomCardFace: View {
    let card: WisdomCard
    let isHi: Bool

    var body: some View {
        ZStack {
            // Thickness, so the card is a slab in the hand rather than a print.
            // The face is turned in 3D as it rises, so the edge has to exist as
            // real geometry behind it or the turn reveals a paper-thin sheet.
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.5))
                .offset(y: 3)
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.32))
                .offset(y: 1.5)
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(LinearGradient(colors: [card.accent.opacity(0.92),
                                              Color(red: 0.05, green: 0.08, blue: 0.16)],
                                     startPoint: .top, endPoint: .bottom))
            // Rim light: gold, bright along the top-left edge, deepening as it
            // wraps away from the light.
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [Color(red: 1.0, green: 0.90, blue: 0.62),
                                            Color(red: 0.91, green: 0.73, blue: 0.40),
                                            Color(red: 0.42, green: 0.30, blue: 0.12)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 2)
            VStack(spacing: 14) {
                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 42, height: 42)
                    .foregroundColor(Color(red: 0.98, green: 0.88, blue: 0.64))
                Text(card.title(isHi))
                    .font(.custom("Georgia", size: 26).bold())
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundColor(.white)
                Rectangle()
                    .fill(Color(red: 0.91, green: 0.73, blue: 0.40).opacity(0.8))
                    .frame(width: 54, height: 1)
                Text(card.message(isHi))
                    .font(.system(size: 12.5))
                    .lineSpacing(4)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.94))
                    .lineLimit(5)
                    .minimumScaleFactor(0.75)
            }
            .padding(20)
        }
        .aspectRatio(0.72, contentMode: .fit)
        .shadow(color: .black.opacity(0.45), radius: 24, x: 0, y: 16)
    }
}

// MARK: - Physical depth
//
// The jar and its rising card already move in three dimensions, but the card
// *body* was a flat stroked rectangle, so it read as a panel printed on the
// screen rather than an object lifted out of a jar. This gives any surface the
// three cues that make a card read as physical:
//
//   1. an extruded edge on the far side (the card's thickness),
//   2. a rim light that is bright where the light falls and falls into shade
//      on the opposite edge,
//   3. a specular sheen that slides across the face as the phone tilts.
//
// Everything is driven by `tilt` and nothing animates on its own, so a still
// phone is a still card — and with Reduce Motion on, `tilt` is zero and the card
// becomes an ordinary flat surface again with no extra work at the call site.
struct PhysicalCard: ViewModifier {
    let accent: Color
    /// Normalised tilt, about -1...1 on each axis.
    let tilt: CGSize
    let cornerRadius: CGFloat
    /// Extra presence while the card is being looked at closely.
    var lift: CGFloat = 0

    /// Kept small on purpose: past a few degrees the text starts to shimmer,
    /// which looks like a rendering fault rather than depth.
    private var maxDegrees: Double { 3.2 }

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    // Thickness. Two offset slabs rather than one, so the edge has
                    // a lit lip and a darker underside.
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.black.opacity(0.55))
                        .offset(y: 4 + lift * 0.15)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.black.opacity(0.38))
                        .offset(y: 2)
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [
                            Color.white.opacity(0.5),
                            accent.opacity(0.4),
                            Color.black.opacity(0.35)
                        ], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1.1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(colors: [.clear, Color.white.opacity(0.10), .clear],
                                       startPoint: UnitPoint(x: 0.5 + tilt.width * 0.55, y: 0),
                                       endPoint: UnitPoint(x: 0.5 + tilt.width * 0.55, y: 1))
                    )
                    .blendMode(.plusLighter)
                    .allowsHitTesting(false)
            )
            .rotation3DEffect(.degrees(Double(tilt.height) * maxDegrees),
                              axis: (x: 1, y: 0, z: 0), perspective: 0.55)
            .rotation3DEffect(.degrees(Double(-tilt.width) * maxDegrees),
                              axis: (x: 0, y: 1, z: 0), perspective: 0.55)
            // The shadow slides against the tilt, so the card is lit from a fixed
            // direction while the card itself moves.
            .shadow(color: .black.opacity(0.45), radius: 24 - lift * 8,
                    x: -tilt.width * 6, y: 13 - tilt.height * 5)
    }
}

extension View {
    /// Reads as a physical card — see `PhysicalCard`.
    func physicalCard(accent: Color, tilt: CGSize,
                      cornerRadius: CGFloat, lift: CGFloat = 0) -> some View {
        modifier(PhysicalCard(accent: accent, tilt: tilt,
                              cornerRadius: cornerRadius, lift: lift))
    }
}

// MARK: - The screen

struct WisdomJarView: View {
    /// Provided by whoever presents the Jar (Home, More, the mood flow, the iPad
    /// sidebar cover, the kpd:// deep-link shell) so dismissal is a deterministic
    /// callback, never an environment lookup — `dismiss()` resolves against the
    /// nearest presentation context, which the pushed-sidebar path got wrong. The
    /// ritual also hides all system chrome, so it has always needed to own its own
    /// exit.
    var onClose: (() -> Void)? = nil

    /// Preferred dismissal channel: the presenter's own presentation binding.
    /// A closure can go stale when SwiftUI re-creates the cover's body (app
    /// resume, notification relaunch) — writing the binding cannot, because the
    /// presenter's `@State` IS the thing SwiftUI observes. `onClose` stays for
    /// presenters that also want to react to the exit.
    var isPresented: Binding<Bool>? = nil

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var parallax = ParallaxMotion.shared

    @State private var session = WisdomJarSession()
    @State private var artIndex = 0
    /// 0 → card still inside the jar, 1 → card risen and settled.
    @State private var rise: CGFloat = 0
    @State private var flip: Double = 0
    @State private var jarNudge: CGFloat = 0
    @State private var breathing = false
    @State private var shareCard: WisdomCard?
    /// Answer to "Did this land?" for this ritual — replaced by a quiet thank-you.
    @State private var landedAnswer: Bool?
    /// Butterfly emission (see `ButterflySwarm`). New id per burst so identical
    /// colours still re-trigger the animation.
    @State private var burst: ButterflyBurst?
    @State private var burstID = 0

    // MARK: Physical state
    /// Live drag translation. The jar leans with the hand and springs back.
    @State private var drag: CGSize = .zero
    /// Where the pick is in the reach: settle → shuffle → rise → turn → reveal.
    @State private var stage: PickStage = .idle
    /// Tiny offset applied to the rest of the deck while one card is chosen.
    @State private var shuffle: CGFloat = 0

    enum PickStage: Equatable { case idle, settling, shuffling, rising, turning, revealed }

    private var isHi: Bool { lang.current == .hindi }
    private var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    /// The one way out of the ritual. The binding wins (it is the presenter's
    /// source of truth), then the explicit closure, then the environment.
    private func close() {
        parallax.stop()
        if let isPresented {
            isPresented.wrappedValue = false
        } else if let onClose {
            onClose()
        } else {
            dismiss()
        }
    }

    /// Tilt used to light and angle the cards, normalised to roughly -1...1.
    ///
    /// Two sources are blended: where the *phone* is pointing (device motion,
    /// already running for the parallax) and where the user's *hand* has dragged
    /// the jar. Device motion dominates, because the card should feel like it is
    /// in the room rather than glued to the finger.
    ///
    /// Returns zero under Reduce Motion, which turns every depth effect off at
    /// once — the whole point of routing them through a single value.
    private var cardTilt: CGSize {
        guard !reduceMotion else { return .zero }
        let motion = CGSize(width: parallax.offset.width / 7, height: parallax.offset.height / 7)
        let dragN = CGSize(width: min(max(drag.width / 240, -1), 1),
                           height: min(max(drag.height / 240, -1), 1))
        return CGSize(width: motion.width * 0.65 + dragN.width * 0.35,
                      height: motion.height * 0.65 + dragN.height * 0.35)
    }

    /// The four supplied jar artworks — different finishes of the same ritual.
    /// (Chosen before the reach, never mid-pick: during picking the jar is one
    /// physical object, and the drag moves *it* rather than swapping pictures.)
    private let artworks = ["WisdomJarWarm", "WisdomJarNight", "WisdomJarPeacock", "WisdomJarLotus"]
    private var artwork: String { artworks[artIndex] }

    /// True while the jar is mid-reach — the user should not fight the animation.
    private var isReaching: Bool {
        stage == .settling || stage == .shuffling || stage == .rising || stage == .turning
    }

    /// The colour of the message screen is the colour of the card the user drew —
    /// physical card → message continuity. Two cards blend both accents.
    private var resultAccent: Color {
        let cards = session.pickedCards
        guard let first = cards.first else { return Color(red: 0.93, green: 0.77, blue: 0.45) }
        guard cards.count > 1 else { return first.accent }
        return blend(first.accent, cards[1].accent)
    }

    private func blend(_ a: Color, _ b: Color) -> Color {
        let ua = UIColor(a), ub = UIColor(b)
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        ua.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        ub.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return Color(red: Double((r1 + r2) / 2), green: Double((g1 + g2) / 2), blue: Double((b1 + b2) / 2))
    }

    var body: some View {
        ZStack {
            scene
            content
            // Butterflies fly over everything, from the jar's mouth. The whole
            // swarm is one Canvas layer — see JarParticles.swift.
            if !reduceMotion {
                ButterflySwarm(burst: burst)
                    .ignoresSafeArea()
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(false)
        // The ritual owns the whole screen, whether it arrives as a cover from
        // Home or is pushed from the More menu — no tab bar, no nav chrome.
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            // Day theme opens on the warm jar, night theme on the night jar.
            if scheme == .light { artIndex = 0 } else { artIndex = 1 }
            if !reduceMotion { parallax.start() } else { parallax.stop() }
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) { breathing = true }
        }
        .onDisappear { parallax.stop() }
        // Fail-safe exit: the edge-swipe must always work, even if an overlay
        // bug ever swallows the chevron's tap again.
        .gesture(
            DragGesture(minimumDistance: 18, coordinateSpace: .global)
                .onEnded { value in
                    let swipe = value.translation.width
                    let backish = value.startLocation.x < 44 && swipe > 60
                    let downish = value.translation.height > 140 && abs(swipe) < 80
                    if (backish || downish) && !isReaching { close() }
                }
        )
        .onChange(of: scenePhase) { _, phase in
            // Coming back from the background must never show a half-drawn card:
            // reconcile HERE (real backgrounding only), not inside settle() —
            // settle() also runs at the end of every pick, where converting
            // .revealing -> .result would end a two-card hand after card one.
            if phase == .active {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
                    session.reconcileAfterBackground()
                    settle()
                }
            }
        }
        // The save/remove confirmation must live INSIDE the ritual: the root
        // ContentView mounts its ToastOverlay one full-screen cover below, so a
        // toast fired for the jar drew behind the jar and nobody saw it (proven
        // by screenshot during the v15 wave). Mirroring ToastCenter's shared
        // state here renders the same toast above the cover while the jar is
        // up; when the jar is gone, this copy unmounts with it and the root
        // instance — unchanged — still serves every other screen. The low
        // bottomPad seats the toast under the action buttons, so its hit area
        // never intercepts a fast second tap on Save while it is visible.
        .overlay { ToastOverlay(bottomPad: 24) }
        .sheet(item: $shareCard) { card in
            shareSheet(for: card)
        }
    }

    // MARK: Background scene (the supplied artwork, with device-tilt depth)

    private var scene: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 0.02, green: 0.03, blue: 0.06)
                // The jar leans with the hand. Depth comes from layers moving at
                // different rates — art, halo, glass reflection — never from
                // swapping pictures, so the jar stays one physical object.
                Image(artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .scaleEffect(1.14) // headroom so tilt never reveals an edge
                    .rotation3DEffect(.degrees(Double(drag.width) * 0.05),
                                      axis: (x: 0, y: 1, z: 0), perspective: 0.5)
                    .rotation3DEffect(.degrees(Double(-drag.height) * 0.02),
                                      axis: (x: 1, y: 0, z: 0), perspective: 0.5)
                    .offset(x: parallax.offset.width + drag.width * 0.14,
                            y: parallax.offset.height + drag.height * 0.06
                               + (breathing ? 5 : -5)) // idle float — the jar is never frozen
                    .animation(.easeInOut(duration: 0.6), value: artwork)

                // Candlelight halo — it leads the art a little, so the light reads
                // as sitting in front of the glass rather than painted on it.
                RadialGradient(colors: [Color(red: 0.95, green: 0.72, blue: 0.35).opacity(0.16), .clear],
                               center: UnitPoint(x: 0.5 + Double(drag.width) / 2600 + (breathing ? 0.012 : -0.012),
                                                 y: 0.52),
                               startRadius: 20, endRadius: geo.size.height * 0.45)
                    .blendMode(.plusLighter)

                LinearGradient(colors: [Color.black.opacity(0.45), Color.black.opacity(0.08),
                                        Color.black.opacity(0.62)],
                               startPoint: .top, endPoint: .bottom)

                // A soft glass reflection sliding the OTHER way — the tell that
                // something solid just moved in front of the user.
                LinearGradient(colors: [.clear, Color.white.opacity(0.07), .clear],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .rotationEffect(.degrees(12))
                    .offset(x: -drag.width * 0.22)
                    .allowsHitTesting(false)

                // Dust with depth: the far layer moves at half the drag, the near
                // layer overshoots it — parallax is what places them in space.
                if !reduceMotion {
                    DepthMotes(count: 14, drag: drag, depth: 0.5, opacity: 0.10)
                    DepthMotes(count: 10, drag: drag, depth: 1.6, opacity: 0.15)
                    // Dim residents keep the jar alive while it waits.
                    if session.phase == .entry || session.phase == .picking {
                        ButterflySwarm(ambient: true)
                    }
                }
            }
            .ignoresSafeArea()
        }
        .ignoresSafeArea()
        .contentShape(Rectangle())
        // The scene is the jar's body: drag it and it leans, then springs back on
        // its own weight. Past the threshold it keeps a little of the lean.
        .simultaneousGesture(
            DragGesture(minimumDistance: 14)
                .onChanged { value in
                    guard session.phase != .result else { return }
                    drag = value.translation
                }
                .onEnded { value in
                    guard session.phase != .result else { return }
                    if abs(value.translation.width) > 90 && !isReaching {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.62)) {
                            drag = CGSize(width: value.translation.width * 0.12, height: 0)
                        }
                    }
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) { drag = .zero }
                }
        )
    }

    @ViewBuilder
    private var content: some View {
        VStack(spacing: 0) {
            header
            switch session.phase {
            case .entry: entry
            case .picking, .revealing: picking
            // Fill the space under the header: the result is the only branch tall
            // enough to matter, and a non-filling ScrollView here starts below the
            // screen's midpoint, where automated scroll gestures (screen centre)
            // cannot reach it.
            case .result: result.frame(maxHeight: .infinity, alignment: .top)
            }
        }
    }

    /// The sequence the user reads as "the jar just gave me something":
    /// settle → the deck shifts → the card climbs → it turns → it is revealed.
    /// Reduce Motion keeps the same order with fades instead of travel.
    private func runPickSequence() {
        let quick = reduceMotion
        Task { @MainActor in
            stage = .settling
            Haptics.tap()
            withAnimation(.easeOut(duration: 0.18)) { jarNudge = 3 }
            try? await Task.sleep(nanoseconds: 180_000_000)
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) { jarNudge = 0 }

            stage = .shuffling
            withAnimation(.easeInOut(duration: quick ? 0.15 : 0.26)) { shuffle = 7 }
            try? await Task.sleep(nanoseconds: quick ? 150_000_000 : 260_000_000)
            withAnimation(.easeInOut(duration: quick ? 0.15 : 0.24)) { shuffle = -4 }
            Haptics.tap()
            try? await Task.sleep(nanoseconds: quick ? 150_000_000 : 240_000_000)
            withAnimation(.easeInOut(duration: 0.2)) { shuffle = 0 }

            stage = .rising
            let riseAnimation: Animation = quick ? .easeOut(duration: 0.25)
                                               : .spring(response: 1.05, dampingFraction: 0.78)
            withAnimation(riseAnimation) { rise = 1 }
            try? await Task.sleep(nanoseconds: quick ? 300_000_000 : 850_000_000)

            stage = .turning
            Haptics.medium()
            let flipAnimation: Animation = quick ? .easeOut(duration: 0.25)
                                              : .spring(response: 0.7, dampingFraction: 0.85)
            withAnimation(flipAnimation) { flip = 1 }
            try? await Task.sleep(nanoseconds: quick ? 300_000_000 : 900_000_000)

            stage = .revealed
            Haptics.success()
            settle()
            // A drawn card is the jar ritual, done — remember it for tomorrow's
            // one-tap continue. (The background-reconcile path via the scenePhase
            // handler must not record: no genuine pick happened there.)
            AppStore.shared.recordLastRitual(.jar)
        }
    }

    // MARK: Header

    private var header: some View {
        HStack {
            Button {
                Haptics.tap()
                close()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    // Plain fill, not `.glassEffect(.interactive())`: the iOS 26
                    // interactive glass has a real record of swallowing taps inside
                    // full-screen covers, and this button is the ritual's only exit.
                    .background(Circle().fill(Color.white.opacity(0.14)))
                    .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityLabel(isHi ? "विस्डम जार बंद करें" : "Close Wisdom Jar")

            Spacer()

            // The header strip is itself a way out: a wide, forgiving target
            // beside the 40pt chevron. Cheap insurance against a dead chevron.
            // Height MUST be fixed: an unframed Color is greedily flexible in
            // both axes, so inside the header HStack it stretched to absorb all
            // leftover space (hundreds of points), pushing the message screen's
            // ScrollView below the screen's midpoint — out of reach of any
            // centre-anchored scroll gesture.
            Color.clear
                .frame(height: 40)
                .contentShape(Rectangle())
                .onTapGesture { close() }
                .accessibilityHidden(true)

            VStack(spacing: 3) {
                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 26, height: 26)
                    .foregroundColor(Color(red: 0.93, green: 0.77, blue: 0.45))
                Text(isHi ? "विस्डम जार" : "Wisdom Jar")
                    .font(.custom("Georgia", size: 18))
                    .foregroundColor(.white)
            }

            Spacer()

            // Symmetry spacer
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }

    // MARK: Entry

    private var entry: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 10)
            jarStage(interactive: false)
            Spacer(minLength: 10)
            VStack(spacing: 8) {
                Text(isHi ? "कभी-कभी सही संदेश स्वयं तुम तक आ जाता है।" : "Sometimes the right message finds you.")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
                Text(isHi ? "आँखें बंद करो। 1 या 2 कार्ड चुनो।" : "Close your eyes. Pick 1 or 2 cards.")
                    .font(.custom("Georgia", size: 17))
                    .foregroundColor(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 26)

            // Jar finishes. Chosen here, before the reach — during the pick the jar
            // is one physical object, so nothing about it changes mid-ritual.
            HStack(spacing: 12) {
                ForEach(artworks.indices, id: \.self) { i in
                    Button {
                        Haptics.tap()
                        withAnimation(.easeInOut(duration: 0.45)) { artIndex = i }
                    } label: {
                        Circle()
                            .fill(Color.white.opacity(i == artIndex ? 0.85 : 0.28))
                            .frame(width: i == artIndex ? 9 : 6, height: i == artIndex ? 9 : 6)
                            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.5))
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityLabel(isHi ? "जार रूप \(i + 1)" : "Jar finish \(i + 1)")
                    .accessibilityAddTraits(i == artIndex ? [.isSelected] : [])
                }
            }
            .padding(.top, 12)

            Text(isHi ? "जार को छूकर खींचो — वह झुकेगा" : "Drag the jar — it leans with your hand")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.45))
                .padding(.top, 8)

            goldButton(isHi ? "मैं तैयार हूँ" : "I'm ready") {
                Haptics.medium()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { session.beginPicking() }
            }
            .padding(.horizontal, 28)
            .padding(.top, 18)
            .padding(.bottom, 22)
        }
    }

    // MARK: Picking (and revealing)

    private var picking: some View {
        VStack(spacing: 0) {
            Text(session.phase == .revealing
                 ? (isHi ? "…" : "…")
                 : (isHi ? "आँखें बंद करो… जार को टैप करो।" : "Close your eyes… tap the jar."))
                .font(.custom("Georgia", size: 16))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.top, 6)
                .padding(.horizontal, 24)

            Spacer(minLength: 4)

            jarStage(interactive: session.phase == .picking)

            Spacer(minLength: 4)

            if session.phase == .picking {
                // One card or two — the choice before the reach, never during it.
                HStack(spacing: 8) {
                    modeChip(1, label: isHi ? "एक कार्ड" : "One card")
                    modeChip(2, label: isHi ? "दो कार्ड" : "Two cards")
                }
                .padding(.bottom, 10)

                Text(session.drawn.isEmpty
                     ? (isHi ? "टैप करो और छोड़ दो — जो आए, उसे स्वीकार करो।" : "Tap, and accept whatever comes.")
                     : (isHi ? "दूसरा कार्ड चुनो — पहले वाला दोबारा नहीं आएगा।" : "Pick your second card — never the same one twice."))
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 24)
            } else {
                Color.clear.frame(height: 58)
            }
        }
    }

    private func modeChip(_ value: Int, label: String) -> some View {
        let selected = session.mode == value
        return Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                session.setMode(value)
            }
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(selected ? Color(red: 0.13, green: 0.10, blue: 0.05) : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(Capsule().fill(selected ? Color(red: 0.93, green: 0.77, blue: 0.45)
                                                     : Color.white.opacity(0.14)))
                .overlay(Capsule().stroke(Color(red: 0.93, green: 0.77, blue: 0.45).opacity(selected ? 0 : 0.4),
                                          lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(label)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    // MARK: The jar + the rising card

    private func jarStage(interactive: Bool) -> some View {
        GeometryReader { geo in
            let screenH = geo.size.height
            // The jar sits dead-centre in all four artworks and spans ~46% of the
            // artwork width, which (scaledToFill, portrait) is ~35% of the height.
            let jarWidth = screenH * 0.35
            let jarTop = screenH * 0.20

            ZStack {
                // Invisible, generously-sized target over the jar itself.
                Color.clear
                    .frame(width: jarWidth * 1.5, height: jarWidth * 2.0)
                    .contentShape(Rectangle())
                    .offset(y: jarWidth * 0.15)
                    .onTapGesture { drawCard() }
                    .allowsHitTesting(!isReaching)
                    .accessibilityElement()
                    .accessibilityLabel(isHi ? "जार से कार्ड चुनें" : "Pick a card from the jar")
                    .accessibilityAddTraits(interactive ? .isButton : [])

                // A soft breathing ring — "here is the jar, breathe, then reach".
                if interactive {
                    Circle()
                        .stroke(Color(red: 0.93, green: 0.77, blue: 0.45).opacity(0.35), lineWidth: 1.2)
                        .frame(width: jarWidth * 1.15, height: jarWidth * 1.15)
                        .scaleEffect(breathing ? 1.06 : 0.94)
                        .opacity(breathing ? 0.25 : 0.6)
                        .offset(y: jarWidth * 0.15)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                // The deck's top card rests inside the jar until one is drawn —
                // the physical anchor the rising card lifts away from.
                if session.phase == .entry || session.phase == .picking {
                    // Sized to sit exactly over the card the artwork already shows,
                    // so the jar looks like one deck with a real top card.
                    ZStack {
                        // The cards underneath. Each layer is offset a little
                        // further and moves a little more with the hand, which is
                        // what tells the eye this is a stack rather than a slot.
                        ForEach(0..<3, id: \.self) { layer in
                            let depth = CGFloat(3 - layer)
                            WisdomCardBack()
                                .frame(width: min(jarWidth * 0.80, 230))
                                .rotationEffect(.degrees(-1.6 * Double(depth) + Double(shuffle) * 0.2))
                                .offset(x: -depth * 1.8 + drag.width * (0.014 + 0.010 * depth),
                                        y: depth * 2.6 + drag.height * (0.008 + 0.005 * depth) + shuffle * 0.4)
                                .opacity(0.42 + 0.14 * CGFloat(layer))
                                .blur(radius: depth * 0.45)
                        }
                        WisdomCardBack()
                            .frame(width: min(jarWidth * 0.80, 230))
                            .rotationEffect(.degrees(2 + Double(shuffle) * 0.4))
                            .offset(x: drag.width * 0.05 + shuffle * 0.6, y: jarWidth * 0.16 + shuffle)
                            .physicalCard(accent: Color(red: 0.91, green: 0.73, blue: 0.40),
                                          tilt: cardTilt, cornerRadius: 18, lift: 0.5)
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .transition(.opacity)
                }

                // The drawn card rises out of the mouth of the jar.
                if let card = session.pickedCards.last, session.phase == .revealing || session.phase == .result {
                    cardView(card)
                        .frame(width: min(jarWidth * 0.92, 260))
                        .rotation3DEffect(.degrees(flip * 180), axis: (x: 0, y: 1, z: 0))
                        .offset(x: drag.width * 0.03,
                                y: -jarTop * 0.05 + (1 - rise) * (screenH * 0.18))
                        .scaleEffect(0.62 + 0.38 * rise)
                        .opacity(Double(rise))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .frame(height: 380)
        .offset(x: jarNudge)
        // The card stack leans a touch further than the glass — the near layer
        // moving more than the far one is what makes the stack feel inside it.
        .rotation3DEffect(.degrees(Double(drag.width) * 0.02), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
    }

    @ViewBuilder
    private func cardView(_ card: WisdomCard) -> some View {
        // Flip is a cheap, honest card turn: back for the first half, face after.
        if flip < 0.5 {
            WisdomCardBack()
        } else {
            WisdomCardFace(card: card, isHi: isHi)
        }
    }

    // MARK: Result

    private var result: some View {
        let accent = resultAccent
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                // The glow behind the lotus is the colour of the card the user drew.
                ZStack {
                    RadialGradient(colors: [accent.opacity(0.55), accent.opacity(0.12), .clear],
                                   center: .center, startRadius: 2, endRadius: 130)
                        .frame(height: 150)
                    Image("IconLotus")
                        .resizable().scaledToFit()
                        .frame(width: 36, height: 36)
                        .foregroundColor(Color(red: 0.98, green: 0.88, blue: 0.64))
                }
                .padding(.top, 14)

                ForEach(session.pickedCards) { card in
                    cardPanel(card)
                }

                if session.pickedCards.count == 2 {
                    Text(isHi
                         ? "दो संदेश, एक दिन। शांति ने जगह दी, और साहस ने कदम उठाया।"
                         : "Two messages, one day. Sometimes peace gives us the space to act with courage.")
                        .font(.custom("Georgia", size: 13).italic())
                        .foregroundColor(.white.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 26)
                }

                // Did this land? One tap, no score, no streak — it only teaches the
                // app which cards actually help this person.
                if let first = session.pickedCards.first {
                    Group {
                        if landedAnswer == nil {
                            HStack(spacing: 10) {
                                Text(isHi ? "क्या यह काम आया?" : "Did this land?")
                                    .font(.system(size: 12.5))
                                    .foregroundColor(.white.opacity(0.7))
                                Spacer(minLength: 0)
                                Button {
                                    Haptics.tap()
                                    store.logJarCard(first.id, landed: true)
                                    withAnimation(.easeOut(duration: 0.25)) { landedAnswer = true }
                                } label: {
                                    Text(isHi ? "हाँ" : "Yes")
                                        .font(.system(size: 12.5, weight: .semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(Color.white.opacity(0.14)))
                                        .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
                                }
                                .buttonStyle(SmoothPressStyle())
                                .accessibilityLabel(isHi ? "हाँ, यह काम आया" : "Yes, this landed")

                                Button {
                                    Haptics.tap()
                                    store.logJarCard(first.id, landed: false)
                                    withAnimation(.easeOut(duration: 0.25)) { landedAnswer = false }
                                } label: {
                                    Text(isHi ? "ठीक-ठीक नहीं" : "Not really")
                                        .font(.system(size: 12.5, weight: .semibold))
                                        .foregroundColor(.white.opacity(0.85))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(Color.white.opacity(0.08)))
                                        .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                                }
                                .buttonStyle(SmoothPressStyle())
                                .accessibilityLabel(isHi ? "ठीक-ठीक नहीं" : "Not really")
                            }
                            .padding(.horizontal, 20)
                        } else {
                            Text(isHi ? "धन्यवाद — यह तुम्हारे पास ही रहता है।"
                                      : "Thank you — this stays on your device.")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.horizontal, 20)
                        }
                    }
                    .padding(.top, 2)
                }

                // Save / Share for the first (or only) card.
                // Save only exists when there is a verse: bookmarks are keyed by
                // verse ref, so a card without scripture has nothing to save —
                // the old silent no-op read as a broken button.
                if let first = session.pickedCards.first {
                    HStack(spacing: 12) {
                        if first.libraryVerse != nil {
                            Button {
                                guard let v = first.libraryVerse else { return }
                                Haptics.success()
                                store.toggleSaved(v.ref, text: v.english)
                                ToastCenter.shared.show(
                                    store.isSaved(v.ref)
                                        ? (isHi ? "श्लोक सेव हो गया 🔖" : "Verse saved 🔖")
                                        : (isHi ? "सेव हटा दिया" : "Removed from saved"),
                                    seconds: 2.2)
                            } label: {
                                Label(isHi ? "सेव" : "Save", systemImage: savedIcon(for: first))
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    // Same de-glassing as the back chevron above: standard
                                    // hit-testing over iOS 26 interactive glass.
                                    .background(Capsule().fill(Color.white.opacity(0.14)))
                                    .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityLabel(isHi ? "श्लोक सहेजें" : "Save this verse")
                        }

                        Button {
                            shareCard = first
                        } label: {
                            Label(isHi ? "शेयर" : "Share", systemImage: "square.and.arrow.up")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                // Same de-glassing as the back chevron above: standard
                                // hit-testing over iOS 26 interactive glass.
                                .background(Capsule().fill(Color.white.opacity(0.14)))
                                .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 1))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(isHi ? "श्लोक शेयर करें" : "Share this verse")
                    }
                    .padding(.top, 4)
                }

                goldButton(isHi ? "एक और कार्ड" : "Pick another card") {
                    Haptics.medium()
                    parallax.start()
                    rise = 0
                    flip = 0
                    shuffle = 0
                    landedAnswer = nil
                    stage = .idle
                    // A new reach, not a continuation — see WisdomJarSession.newHand().
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { session.newHand() }
                }
                .padding(.top, 2)

                Button {
                    Haptics.tap()
                    close()
                } label: {
                    Text(isHi ? "आज के लिए बस इतना" : "I'm done for today")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.vertical, 10)
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "आज के लिए समाप्त" : "Done for today")

                Spacer(minLength: 30)
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: The message panel — the card's colour carried through, sections named

    private func cardPanel(_ card: WisdomCard) -> some View {
        VStack(spacing: 14) {
            Text(card.title(isHi))
                .font(.custom("Georgia", size: 30).bold())
                .foregroundColor(.white)
                .shadow(color: card.accent.opacity(0.85), radius: 10)

            Text("“\(card.message(isHi))”")
                .font(.custom("Georgia", size: 17))
                .lineSpacing(5)
                .multilineTextAlignment(.center)
                .foregroundColor(Color(red: 0.98, green: 0.86, blue: 0.60))
                .padding(.horizontal, 6)

            rule(card.accent)

            // Krishna Path's own reflection — labelled as ours, never presented as
            // the literal words of Krishna. The scripture block below is separate.
            sectionLabel(isHi ? "एक शांत चिंतन" : "A QUIET REFLECTION")
            Text(card.teaching(isHi))
                .font(.system(size: 13.5))
                .lineSpacing(4)
                .multilineTextAlignment(.center)
                .foregroundColor(.white.opacity(0.85))
                .padding(.horizontal, 4)

            if let v = card.libraryVerse {
                rule(card.accent.opacity(0.65))
                sectionLabel(isHi ? "श्लोक" : "SCRIPTURE")
                Text(v.sanskrit)
                    .font(.system(size: 15, weight: .medium))
                    .lineSpacing(7)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.99, green: 0.93, blue: 0.78))
                Text(v.transliteration)
                    .font(.custom("Georgia", size: 13).italic())
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.94, green: 0.86, blue: 0.68).opacity(0.85))
                Text(v.english)
                    .font(.custom("Georgia", size: 13.5).italic())
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.75))

                // Hindi sits under the English rather than replacing it, so the
                // meaning is never missing whatever language the app is set to.
                //
                // This is Krishna Path's own plain-word Hindi, written against the
                // public-domain Sanskrit — the same footing as every other Hindi
                // string in the app, and the same footing as the English edition
                // above. It is labelled as ours so it is never mistaken for a
                // licensed translation.
                if let hi = v.hindi {
                    Text(hi)
                        .font(.system(size: 14))
                        .lineSpacing(7)
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color(red: 0.96, green: 0.90, blue: 0.76))
                        .padding(.top, 6)
                        .accessibilityLabel("\(isHi ? "" : "Hindi meaning. ")\(hi)")
                }

                Text("— \(card.ref) —")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.55))
                    .padding(.top, 2)
            }

            if !card.step(isHi).isEmpty {
                VStack(spacing: 7) {
                    sectionLabel(isHi ? "आज का छोटा कदम" : "TODAY'S SMALL STEP")
                    Text(card.step(isHi))
                        .font(.system(size: 13.5, weight: .medium))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(card.accent.opacity(0.22)))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(card.accent.opacity(0.5), lineWidth: 1))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(Color(red: 0.05, green: 0.08, blue: 0.15).opacity(0.82)))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
            .stroke(card.accent.opacity(0.55), lineWidth: 1.2))
        .shadow(color: card.accent.opacity(0.28), radius: 18, y: 8)
        // Thin the panel down to a lifted card: an extruded edge, a rim light, and
        // a sheen that moves with the phone. This is the surface the reader
        // actually looks at, so it is where the depth matters most.
        .physicalCard(accent: card.accent, tilt: cardTilt, cornerRadius: 24, lift: 1)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .semibold))
            .tracking(1.6)
            .foregroundColor(.white.opacity(0.62))
    }

    private func rule(_ color: Color) -> some View {
        Rectangle()
            .fill(color.opacity(0.7))
            .frame(width: 54, height: 1)
            .padding(.vertical, 2)
    }

    private func savedIcon(for card: WisdomCard) -> String {
        guard let v = card.libraryVerse else { return "bookmark" }
        return store.isSaved(v.ref) ? "bookmark.fill" : "bookmark"
    }

    // MARK: Picking action

    private func drawCard() {
        // Never accept a second tap mid-reach — one hand, one card.
        guard session.phase == .picking, !isReaching else { return }
        var generator = SystemRandomNumberGenerator()
        guard let picked = session.pick(using: &generator) else { return }

        // The card's own light escapes the jar: a burst of glowing butterflies
        // in the drawn card's colour, rising from the mouth.
        if !reduceMotion {
            burstID += 1
            burst = ButterflyBurst(id: burstID,
                                   point: CGPoint(x: 0.5, y: 0.40),
                                   tint: UIColor(picked.accent),
                                   count: 12)
        }

        rise = 0
        flip = 0
        shuffle = 0
        runPickSequence()
    }

    /// Land on a stable state: message shown when the ritual is complete,
    /// otherwise back to the jar for the next card.
    private func settle() {
        if session.phase == .revealing {
            if session.isComplete {
                withAnimation(.easeOut(duration: 0.35)) { session.revealFinished() }
            } else {
                withAnimation(.easeOut(duration: 0.3)) { session.pickAnother() }
                rise = 0
                flip = 0
                stage = .idle
            }
        } else if session.phase == .result {
            rise = 1
            flip = 1
            stage = .revealed
        }
    }

    // MARK: Bits

    private func goldButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color(red: 0.13, green: 0.10, blue: 0.05))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Capsule().fill(LinearGradient(
                    colors: [Color(red: 0.97, green: 0.84, blue: 0.56),
                             Color(red: 0.84, green: 0.62, blue: 0.28)],
                    startPoint: .top, endPoint: .bottom)))
                .shadow(color: .black.opacity(0.28), radius: 12, y: 6)
        }
        .buttonStyle(SmoothPressStyle())
    }

    /// The shared image carries the drawn card's own colour, so what the user
    /// sends looks like what they held. Only the card and its verse — nothing private.
    private func shareSheet(for card: WisdomCard) -> some View {
        ShareCardActivityView(items: [WisdomShareCard.render(WisdomShareCard(card: card, isHi: isHi))])
    }

    /// One readable line of the verse, so the card stays a card.
    static func shortEcho(_ english: String) -> String {
        let firstSentence = english.split(separator: ".").first.map(String.init) ?? english
        let trimmed = firstSentence
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\\\"'“ ”"))
        return trimmed.count > 120 ? String(trimmed.prefix(117)) + "…" : trimmed
    }
}

// MARK: - Share card (rendered image, 1080×1350 portrait)

/// The share card inherits the drawn card's colour family, so the physical card,
/// the message screen and the shared image are visibly the same object.
struct WisdomShareCard: View {
    let card: WisdomCard
    let isHi: Bool

    private let gold = Color(red: 0.88, green: 0.72, blue: 0.43)
    private let paleGold = Color(red: 0.94, green: 0.88, blue: 0.74)

    var body: some View {
        ZStack {
            LinearGradient(colors: [card.accent.opacity(0.95),
                                    Color(red: 0.04, green: 0.06, blue: 0.12)],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [card.accent.opacity(0.5), .clear],
                           center: UnitPoint(x: 0.5, y: 0.2), startRadius: 10, endRadius: 430)

            VStack(spacing: 0) {
                Spacer(minLength: 50)
                Text(isHi ? "कृष्ण पथ डेली" : "KRISHNA PATH DAILY")
                    .font(.system(size: 20, weight: .semibold))
                    .tracking(6)
                    .foregroundColor(paleGold)
                Rectangle()
                    .fill(gold.opacity(0.75))
                    .frame(width: 90, height: 1.2)
                    .padding(.top, 14)

                Spacer(minLength: 32)

                Text(card.title(isHi))
                    .font(.custom("Georgia", size: 40).bold())
                    .foregroundColor(.white)

                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 32, height: 32)
                    .foregroundColor(gold)
                    .padding(.vertical, 22)

                Text("“\(card.message(isHi))”")
                    .font(.custom("Georgia", size: 25))
                    .lineSpacing(10)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.94))
                    .padding(.horizontal, 46)

                if let v = card.libraryVerse {
                    Text(v.english)
                        .font(.system(size: 19))
                        .lineSpacing(7)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.72))
                        .padding(.horizontal, 48)
                        .padding(.top, 22)
                    Text("— \(card.ref) —")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(paleGold)
                        .padding(.top, 14)
                }

                Spacer(minLength: 40)
                Text(isHi ? "एक श्लोक, रोज़।" : "One verse, every day.")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.55))
                Spacer(minLength: 38)
            }
        }
        .frame(width: 540, height: 675) // rendered @2x -> 1080x1350
        .clipped()
    }

    @MainActor
    static func render(_ card: WisdomShareCard) -> UIImage {
        let renderer = ImageRenderer(content: card)
        renderer.scale = 2
        return renderer.uiImage ?? UIImage()
    }
}
