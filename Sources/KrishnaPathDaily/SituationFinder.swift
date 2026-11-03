import Foundation

// MARK: - Life situations, answered with real verses
//
// The mood picker asks "how do you feel?" and answers with one verse. This asks
// "what are you in the middle of?" — a circumstance, not a feeling — and answers
// with a short curated path through two or three verses plus one step.
//
// Nothing in here is scripture we wrote. `refs` are references into the shipped
// 701-verse library, resolved at read time, so the shloka and its translation are
// the ones already verified in the app. `note` is explicitly our own reading and
// the UI labels it as such — no sentence here is attributed to Krishna.

struct SituationVerseRef: Equatable, Hashable {
    let chapter: Int
    let verse: Int

    var ref: String { "Chapter \(chapter) · Verse \(verse)" }
}

struct Situation: Identifiable, Equatable {
    let id: String
    let titleEn: String
    let titleHi: String
    /// The sentence the reader would say out loud.
    let promptEn: String
    let promptHi: String
    let icon: String
    let refs: [SituationVerseRef]
    /// Our framing, never presented as the verse's own words.
    let noteEn: String
    let noteHi: String
    let stepEn: String
    let stepHi: String
}

enum SituationFinder {
    static let all: [Situation] = [
        Situation(
            id: "direction",
            titleEn: "I don't know which way to go",
            titleHi: "समझ नहीं आ रहा किधर जाऊँ",
            promptEn: "Everything is possible and nothing is clear.",
            promptHi: "सब कुछ संभव है, पर कुछ स्पष्ट नहीं।",
            icon: "map",
            refs: [.init(chapter: 2, verse: 7), .init(chapter: 3, verse: 35), .init(chapter: 6, verse: 5)],
            noteEn: "Arjuna's answer to confusion was not a better plan — it was to ask for teaching and then act. Clarity tends to arrive on the road, not before it.",
            noteHi: "अर्जुन ने भ्रम का उत्तर बेहतर योजना से नहीं, शिक्षा माँगकर और फिर चलकर दिया। स्पष्टता रास्ते पर मिलती है, उससे पहले नहीं।",
            stepEn: "Write down the one next action you can take without knowing the ending — then do only that.",
            stepHi: "अंत जाने बिना जो अगला एक कदम ले सकते हैं, उसे लिखिए — और बस वही कीजिए।"),
        Situation(
            id: "failure",
            titleEn: "I'm afraid of failing",
            titleHi: "असफल होने का डर है",
            promptEn: "I keep rehearsing the worst outcome.",
            promptHi: "मन बार-बार सबसे बुरे परिणाम को दोहराता है।",
            icon: "exclamationmark.triangle",
            refs: [.init(chapter: 2, verse: 47), .init(chapter: 2, verse: 48), .init(chapter: 6, verse: 5)],
            noteEn: "The Gita separates the work from its fruit — not to make you careless, but so fear of the result stops deciding the quality of the work.",
            noteHi: "गीता कर्म को फल से अलग करती है — उदासीन बनाने के लिए नहीं, बल्कि इसलिए कि परिणाम का डर काम की गुणवत्ता तय करना बंद कर दे।",
            stepEn: "Name the outcome you fear in one sentence, then name the part of the work that is actually yours today.",
            stepHi: "जिस परिणाम से डर लगता है उसे एक वाक्य में लिखिए, फिर बताइए कि आज का काम कौन-सा हिस्सा वास्तव में आपका है।"),
        Situation(
            id: "anger",
            titleEn: "Anger takes over",
            titleHi: "क्रोध पर नियंत्रण नहीं",
            promptEn: "I say things I don't mean, then live with them.",
            promptHi: "जो कहना नहीं चाहता वही कह देता हूँ, फिर उसके साथ जीता हूँ।",
            icon: "flame",
            refs: [.init(chapter: 2, verse: 62), .init(chapter: 2, verse: 63), .init(chapter: 5, verse: 23)],
            noteEn: "The chain is described precisely: dwelling, attachment, desire, anger, then a mind that cannot see. The break happens at the first link, not the last.",
            noteHi: "श्रृंखला ठीक-ठीक बताई गई है: चिंतन, आसक्ति, कामना, क्रोध, फिर विवेक खोता मन। तोड़ना पहली कड़ी पर होता है, अंतिम पर नहीं।",
            stepEn: "For one week, notice the moment you start replaying a grievance — and leave that replay before it becomes a sentence.",
            stepHi: "एक सप्ताह उस क्षण को पहचानिए जब कोई शिकायत मन में दोहरने लगती है — और वाक्य बनने से पहले वहाँ से हट जाइए।"),
        Situation(
            id: "attachment",
            titleEn: "I can't let go",
            titleHi: "छोड़ नहीं पाता",
            promptEn: "I know it's over, and I still hold on.",
            promptHi: "जानता हूँ कि बात खत्म है, फिर भी पकड़े हूँ।",
            icon: "hands.sparkles",
            refs: [.init(chapter: 2, verse: 14), .init(chapter: 3, verse: 19), .init(chapter: 12, verse: 13)],
            noteEn: "Letting go is not indifference. The Gita's version is doing the work fully and refusing to make your peace depend on how it lands.",
            noteHi: "छोड़ना उदासीनता नहीं है। गीता का अर्थ है — काम पूरा करना, पर अपनी शांति को उसके परिणाम पर निर्भर न होने देना।",
            stepEn: "Finish one thing you have been holding half-done, then decide the next step only after it is closed.",
            stepHi: "जो काम आधा पकड़कर रखा है उसे पूरा कीजिए, और अगला कदम उसे बंद करने के बाद तय कीजिए।"),
        Situation(
            id: "focus",
            titleEn: "My mind won't stay still",
            titleHi: "मन टिकता नहीं",
            promptEn: "I sit down to do one thing and my attention scatters.",
            promptHi: "एक काम करने बैठता हूँ और ध्यान बिखर जाता है।",
            icon: "target",
            refs: [.init(chapter: 6, verse: 26), .init(chapter: 6, verse: 35), .init(chapter: 2, verse: 70)],
            noteEn: "The mind is not described as broken — it is described as restless, and the practice is returning, not never wandering.",
            noteHi: "मन को टूटा नहीं कहा गया — चंचल कहा गया। अभ्यास लौटना है, कभी न भटकना नहीं।",
            stepEn: "Set a timer for ten minutes and count how many times you return. The count is the practice, not the failure.",
            stepHi: "दस मिनट का टाइमर रखिए और गिनिए कि कितनी बार लौटे। यही गिनती अभ्यास है, असफलता नहीं।"),
        Situation(
            id: "duty",
            titleEn: "My responsibilities pull against each other",
            titleHi: "ज़िम्मेदारियाँ आपस में टकराती हैं",
            promptEn: "Whatever I choose, someone I love is let down.",
            promptHi: "जो भी चुनूँ, कोई अपना टूटता है।",
            icon: "arrow.triangle.branch",
            refs: [.init(chapter: 3, verse: 8), .init(chapter: 3, verse: 21), .init(chapter: 18, verse: 46)],
            noteEn: "Arjuna's dilemma is exactly this: two duties, one body. The Gita does not dissolve the conflict — it asks you to act from the clearest duty you can actually see and carry its cost honestly.",
            noteHi: "अर्जुन की दुविधा यही है: दो कर्तव्य, एक जीवन। गीता द्वंद्व मिटाती नहीं — जो कर्तव्य सचमुच दिखता है उससे कर्म करने और उसकी कीमत ईमानदारी से उठाने को कहती है।",
            stepEn: "Write both duties in one line each. Ask which one you would still defend if no one were watching.",
            stepHi: "दोनों कर्तव्य एक-एक पंक्ति में लिखिए। पूछिए — यदि कोई देख न रहा हो, तब भी किसका पक्ष लेंगे?"),
        Situation(
            id: "grief",
            titleEn: "I've lost someone",
            titleHi: "किसी को खो दिया",
            promptEn: "The house is quieter than it has ever been.",
            promptHi: "घर पहले से ज़्यादा खाली है।",
            icon: "heart.slash",
            refs: [.init(chapter: 2, verse: 13), .init(chapter: 2, verse: 20), .init(chapter: 2, verse: 27)],
            noteEn: "These verses do not tell you not to grieve. They place the loss inside something larger, so the grief has room to be carried rather than argued away.",
            noteHi: "ये श्लोक शोक मत करने को नहीं कहते। वे हानि को किसी बड़े सत्य में रखते हैं, ताकि शोक को ढोया जा सके, मिटाया न जाए।",
            stepEn: "Light a lamp at the time you would have spoken to them, and say the one thing you never got to say.",
            stepHi: "जिस समय उनसे बात होती थी, उस समय दीया जलाइए और वह एक बात कहिए जो कभी नहीं कह सके।"),
        Situation(
            id: "comparison",
            titleEn: "I compare myself to everyone",
            titleHi: "हर किसी से तुलना करता हूँ",
            promptEn: "Someone is always further ahead.",
            promptHi: "कोई न कोई हमेशा आगे निकल जाता है।",
            icon: "person.2",
            refs: [.init(chapter: 3, verse: 35), .init(chapter: 12, verse: 15), .init(chapter: 2, verse: 71)],
            noteEn: "The Gita's measure is not rank. It is whether the work in front of you is your own and whether your peace depends on someone else's result.",
            noteHi: "गीता का माप स्थान नहीं है — यह कि सामने का काम आपका अपना है या नहीं, और आपकी शांति किसी और के परिणाम पर टिकी है या नहीं।",
            stepEn: "Close the app that shows you other people's progress for one day, and put that time into the smallest unfinished thing of your own.",
            stepHi: "एक दिन उस ऐप को बंद रखिए जो दूसरों की प्रगति दिखाता है, और वह समय अपने सबसे छोटे अधूरे काम में लगाइए।"),
        Situation(
            id: "work",
            titleEn: "Work is heavy and endless",
            titleHi: "काम भारी और अनंत है",
            promptEn: "The list never ends, so I never stop.",
            promptHi: "सूची खत्म नहीं होती, इसलिए मैं रुकता नहीं।",
            icon: "briefcase",
            refs: [.init(chapter: 2, verse: 47), .init(chapter: 3, verse: 8), .init(chapter: 3, verse: 19)],
            noteEn: "Rest is not in these verses as a reward for finishing — the work is described as something to do well and offer, not something to complete before you are allowed to live.",
            noteHi: "यहाँ विश्राम काम पूरा होने का पुरस्कार नहीं है — कर्म को अच्छी तरह करके अर्पित करने को कहा गया है, जीने की अनुमति के लिए पूरा करने को नहीं।",
            stepEn: "Choose a stopping time before you start tomorrow, and treat it as part of the work rather than a reward for it.",
            stepHi: "कल शुरू करने से पहले रुकने का समय तय कीजिए, और उसे काम का हिस्सा मानिए — पुरस्कार नहीं।"),
        Situation(
            id: "relationships",
            titleEn: "A relationship is difficult",
            titleHi: "कोई रिश्ता कठिन है",
            promptEn: "I love them and I am tired of the same argument.",
            promptHi: "प्रेम भी है और वही बहस भी थकाती है।",
            icon: "person.2.wave.2",
            refs: [.init(chapter: 12, verse: 13), .init(chapter: 12, verse: 14), .init(chapter: 12, verse: 15)],
            noteEn: "The devotee's qualities read like a description of a difficult conversation done well: no hatred, no possessiveness, steady in pain and pleasure, not disturbing others.",
            noteHi: "भक्त के गुण कठिन संवाद को अच्छी तरह करने जैसे लगते हैं: द्वेष नहीं, अधिकार-भाव नहीं, सुख-दुख में स्थिर, दूसरों को विचलित न करना।",
            stepEn: "Before the next conversation, decide the one thing you will not say — then speak the rest.",
            stepHi: "अगली बातचीत से पहले तय कीजिए वह एक बात जो आप नहीं कहेंगे — और बाकी कहिए।"),
        Situation(
            id: "discipline",
            titleEn: "I start and then stop",
            titleHi: "शुरू करके रुक जाता हूँ",
            promptEn: "Day four is always where it ends.",
            promptHi: "चौथा दिन हमेशा अंत होता है।",
            icon: "repeat",
            refs: [.init(chapter: 6, verse: 5), .init(chapter: 6, verse: 6), .init(chapter: 2, verse: 15)],
            noteEn: "The Gita treats the self as something you raise, not something you are stuck with — which also means the raising is done in small repeats, not one decision.",
            noteHi: "गीता आत्मा को उठाने योग्य मानती है, फँसा हुआ नहीं — और उठाना छोटे दोहराव से होता है, एक निर्णय से नहीं।",
            stepEn: "Cut the habit in half until it is small enough that you would not miss it, then keep that version for two weeks.",
            stepHi: "आदत को आधा कर दीजिए जब तक वह इतनी छोटी हो जाए कि छूटे ही नहीं, और दो सप्ताह उसी रूप में निभाइए।"),
        Situation(
            id: "purpose",
            titleEn: "I don't know what it's for",
            titleHi: "यह सब किसलिए है",
            promptEn: "The days are full and something is missing.",
            promptHi: "दिन भरे हैं, फिर भी कुछ कम है।",
            icon: "sunrise",
            refs: [.init(chapter: 3, verse: 19), .init(chapter: 4, verse: 34), .init(chapter: 18, verse: 46)],
            noteEn: "Purpose in the Gita is not a hidden plan you must discover; it is what your own work and learning look like when they are offered rather than accumulated.",
            noteHi: "गीता में उद्देश्य छिपी योजना नहीं जो खोजनी हो — वह आपका अपना कर्म और सीख है, जब वे जोड़े जाने के बजाय अर्पित किए जाते हैं।",
            stepEn: "Ask one person who knows you well what your work gives them. Write down the first answer without editing it.",
            stepHi: "किसी ऐसे व्यक्ति से पूछिए जो आपको जानता है कि आपका काम उन्हें क्या देता है। पहला उत्तर बिना बदले लिखिए।"),
        Situation(
            id: "change",
            titleEn: "Everything is changing at once",
            titleHi: "सब कुछ एक साथ बदल रहा है",
            promptEn: "The ground moves and I want it to stop moving.",
            promptHi: "ज़मीन हिल रही है और चाहता हूँ कि रुक जाए।",
            icon: "wind",
            refs: [.init(chapter: 2, verse: 13), .init(chapter: 2, verse: 14), .init(chapter: 2, verse: 27)],
            noteEn: "The Gita's comfort is not that things will stabilise. It is that change is what both grief and youth are made of, and that the one who sees this is not required to panic.",
            noteHi: "गीता की सांत्वना यह नहीं कि सब स्थिर हो जाएगा। वह यह है कि बदलाव ही बचपन और हानि दोनों का ताना-बाना है, और जो इसे देखता है उसे घबराने की ज़रूरत नहीं।",
            stepEn: "Name one thing that changed this year and what it taught you that stability would not have.",
            stepHi: "इस वर्ष जो एक चीज़ बदली, उसे नाम दीजिए — और बताइए वह क्या सिखा गई जो स्थिरता नहीं सिखा सकती थी।"),
    ]

    static func situation(id: String) -> Situation? {
        all.first { $0.id == id }
    }

    /// Verses resolved from the shipped library. A reference that does not exist
    /// is dropped here rather than replaced — and a test requires that none is
    /// ever dropped, so the data cannot quietly point at a verse we do not ship.
    static func verses(for situation: Situation) -> [GitaLibraryVerse] {
        situation.refs.compactMap { GitaLibrary.verse(chapter: $0.chapter, verse: $0.verse) }
    }

    /// What a saved path becomes in the journal: the reader's own note, the step
    /// and the references — never a paraphrase of the verse dressed up as one.
    static func journalEntry(for situation: Situation, isHi: Bool, date: Date = Date()) -> JournalEntry {
        let title = isHi ? situation.titleHi : situation.titleEn
        let prompt = isHi ? situation.promptHi : situation.promptEn
        let step = isHi ? situation.stepHi : situation.stepEn
        let refs = situation.refs.map(\.ref).joined(separator: " · ")
        let body = "\(title)\n\(prompt)\n\n\(isHi ? "कदम" : "Step"): \(step)\n\(refs)"
        return JournalEntry(date: date, text: body)
    }

    /// Lightweight local matching so the list can be filtered by a word the
    /// reader types. Deliberately not fuzzy: it searches the copy we wrote.
    static func matching(_ query: String) -> [Situation] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return all }
        return all.filter { s in
            (s.titleEn + " " + s.promptEn + " " + s.noteEn).lowercased().contains(needle)
                || (s.titleHi + " " + s.promptHi).contains(needle)
        }
    }
}
