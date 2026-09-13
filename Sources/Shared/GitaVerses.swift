import Foundation

// MARK: - Shared verse model — compiled into BOTH the app and the widget
// extension so "verse of the day" always matches between them.

// MARK: - Real Bhagavad Gita verses (authentic shlokas with references)
struct GitaVerse: Equatable, Identifiable {
    var id: String { ref + sanskrit.prefix(12) }
    let sanskrit: String
    let hindi: String
    let english: String
    let ref: String
    let why: String      // "Why this matters" — real-life meaning (English)
    let whyHi: String    // Hindi meaning
    let action: String   // One practical step (English)
    let actionHi: String // Hindi practical step

    init(sanskrit: String, hindi: String, english: String, ref: String,
         why: String = "", whyHi: String = "", action: String = "", actionHi: String = "") {
        self.sanskrit = sanskrit; self.hindi = hindi; self.english = english; self.ref = ref
        self.why = why; self.whyHi = whyHi; self.action = action; self.actionHi = actionHi
    }
}

let gitaVersesByMood: [String: [GitaVerse]] = [
    "Sad": [
        GitaVerse(
            sanskrit: "मात्रास्पर्शास्तु कौन्तेय शीतोष्णसुखदुःखदाः।\nआगमापायिनोऽनित्यास्तांस्तितिक्षस्व भारत॥",
            hindi: "हे कुन्तीपुत्र! शीत-गर्मी, सुख-दुख — ये सब इन्द्रियों के स्पर्श हैं। ये आते-जाते रहते हैं, स्थायी नहीं हैं। इन्हें धैर्य से सहन करो।",
            english: "Heat and cold, pleasure and pain — they come, and they go. They are not permanent. Endure them with patience.",
            ref: "Chapter 2 · Verse 14",
            why: "Sadness feels permanent, but Krishna says feelings are like weather — they arrive, they leave. The pain is real, but it is also temporary.",
            whyHi: "उदासी स्थायी लगती है, पर कृष्ण कहते हैं — भावनाएँ मौसम जैसी हैं, आती हैं, चली जाती हैं। दुख सच्चा है, पर अनित्य भी।",
            action: "Name one feeling you had last year that seemed endless — and notice it's gone.",
            actionHi: "पिछले साल की एक ऐसी भावना याद करो जो कभी अनंत लगती थी — और देखो, वह अब नहीं है।"),
        GitaVerse(
            sanskrit: "प्रसादे सर्वदुःखानां हानिरस्योपजायते।\nप्रसन्नचेतसो ह्याशु बुद्धिः पर्यवतिष्ठते॥",
            hindi: "मन की प्रसन्नता से सभी दुखों का नाश हो जाता है, और प्रसन्नचित्त मनुष्य की बुद्धि शीघ्र ही पूर्णतः स्थिर हो जाती है।",
            english: "When the mind becomes calm and clear, all sorrow comes to an end.",
            ref: "Chapter 2 · Verse 65",
            why: "Krishna links peace to a settled mind, not to perfect circumstances. The sadness lifts when the mind finds stillness — not when the world fixes itself.",
            whyHi: "कृष्ण शांति को परिस्थितियों से नहीं, स्थिर मन से जोड़ते हैं। मन जब शांत होता है, तब दुख उतर जाता है — दुनिया के ठीक होने का इंतज़ार नहीं।",
            action: "Sit for two minutes doing nothing but slow breathing — let the mind settle before you judge the day.",
            actionHi: "दो मिनट बस धीमी साँस लेते रहो — दिन का फैसला करने से पहले मन को बैठने दो।"),
        GitaVerse(
            sanskrit: "सर्वधर्मान्परित्यज्य मामेकं शरणं व्रज।\nअहं त्वां सर्वपापेभ्यो मोक्षयिष्यामि मा शुचः॥",
            hindi: "सब कुछ छोड़कर केवल मेरी शरण में आ जा। मैं तुझे सारे बोझ से मुक्त कर दूँगा — शोक मत कर।",
            english: "Come to Me alone. I will carry your burdens — do not grieve.",
            ref: "Chapter 18 · Verse 66",
            why: "This is Krishna's final promise: you don't have to carry everything alone. Surrender is not weakness — it is putting down a weight you were never meant to lift alone.",
            whyHi: "यह कृष्ण का अंतिम वचन है — तुम्हें सब अकेले नहीं उठाना। शरण दुर्बलता नहीं, बला का भार उतारना है जो अकेले उठाने लायक कभी नहीं था।",
            action: "Write the heaviest thing on your heart on paper tonight — then decide it's not yours alone to solve.",
            actionHi: "आज रात अपने मन का सबसे भारी बोझ कागज़ पर लिखो — और तय करो कि उसे अकेले हल करना तेरा ही बोझ नहीं है।"),
        GitaVerse(
            sanskrit: "उद्धरेदात्मनात्मानं नात्मानमवसादयेत्।\nआत्मैव ह्यात्मनो बन्धुरात्मैव रिपुरात्मनः॥",
            hindi: "मनुष्य स्वयं को स्वयं उठाए, स्वयं को गिरने न दे। मन ही मनुष्य का मित्र है और मन ही उसका शत्रु।",
            english: "Lift yourself by yourself. Do not let yourself fall. The self is your own friend — and your own enemy.",
            ref: "Chapter 6 · Verse 5",
            why: "Nobody else can walk you out of this. Krishna's compassion comes with a truth: your own mind is the first hand that pulls you up.",
            whyHi: "कोई और तुम्हें बाहर नहीं निकाल सकता। कृष्ण की करुणा एक सच के साथ आती है — तुम्हें उठाने वाला पहला हाथ तुम्हारा अपना मन ही है।",
            action: "Do one small kind thing for your future self today — a walk, water, early sleep.",
            actionHi: "आज अपने आने वाले कल के लिए एक छोटा उपकार करो — सैर, पानी, या जल्दी नींद।"),
        GitaVerse(
            sanskrit: "अशोच्यानन्वशोचस्त्वं प्रज्ञावादांश्च भाषसे।\nगतासूनगतासूंश्च नानुशोचन्ति पण्डिताः॥",
            hindi: "जिनका शोक नहीं करना चाहिए, उनका शोक तुम कर रहे हो, और प्रज्ञावानों जैसी बातें भी करते हो। जिनका गया है और जो अभी हैं — पण्डित उनका शोक नहीं करते।",
            english: "You grieve for those beyond grief, yet speak words of wisdom. The wise grieve neither for the gone nor for the staying.",
            ref: "Chapter 2 · Verse 11",
            why: "This is where the whole Gita begins — Krishna gently telling a broken Arjuna: your sorrow, however human, is not the whole truth. What you love was never only this moment.",
            whyHi: "गीता यहीं से शुरू होती है — कृष्ण टूटे अर्जुन से कोमलता से कहते हैं: तेरा शोक मानवीय है, पर पूरा सत्य नहीं। जिससे तुम प्रेम करते हो, वह केवल इस क्षण का नहीं है।",
            action: "Hold a photo or memory dear to you — thank it instead of mourning it today.",
            actionHi: "कोई तस्वीर या याद पकड़ो जो दिल के पास है — आज रोने की जगह धन्यवाद दो।"),
        GitaVerse(
            sanskrit: "मन्मना भव मद्भक्तो मद्याजी मां नमस्कुरु।\nमामेवैष्यसि युक्त्वैवमात्मानं मत्परायणः॥",
            hindi: "मुझको ही ध्यान में रखो, मेरा भक्त बनो, मुझे अर्पित करो, मुझे प्रणाम करो। ऐसा करने से तुम मुझे ही प्राप्त होते हो।",
            english: "Keep Me in your mind, be My devotee, offer to Me, bow to Me — and you will come to Me.",
            ref: "Chapter 18 · Verse 65",
            why: "Loneliness dissolves when you realize connection doesn't require another person's presence. Krishna offers a bond that is always available.",
            whyHi: "अकेलापन तब घुलता है जब समझो — जुड़ाव के लिए किसी के साथ बैठना ज़रूरी नहीं। कृष्ण एक ऐसा रिश्ता देते हैं जो हर क्षण उपलब्ध है।",
            action: "Say thank you to Krishna once — out loud, even in a whisper — for one specific thing today.",
            actionHi: "आज एक ठोस चीज़ के लिए कृष्ण को एक बार धन्यवाद कहो — ऊँचे स्वर में भी नहीं, फुसफुसाहट में भी चलेगा।"),
        GitaVerse(
            sanskrit: "अभयं सत्त्वसंशुद्धिर्ज्ञानयोगव्यवस्थितिः।\nदानं दमश्च यज्ञश्च स्वाध्यायस्तप आर्जवम्॥",
            hindi: "निर्भयता, अंतरंग शुद्धि, ज्ञान-योग में स्थिरता, दान, इन्द्रिय-संयम, यज्ञ, स्वाध्याय, तप — ये सब दैवी संपदा है।",
            english: "Fearlessness, purity of heart, steadiness in knowledge, charity, self-restraint — these belong to the divine nature.",
            ref: "Chapter 16 · Verse 1",
            why: "Krishna's list of divine qualities begins with fearlessness — not strength, not success. You already carry the first quality, even on the darkest day.",
            whyHi: "कृष्ण की दैवी गुण-सूची का पहला नाम है निर्भयता — बल नहीं, सफलता नहीं। सबसे अँधेरे दिन में भी यह पहला गुण तुम्हारे भीतर है।",
            action: "Do the small thing you've been avoiding — fearlessness grows by one rep.",
            actionHi: "वह छोटा काम करो जिससे टाल रहे थे — निर्भयता एक-एक प्रयत्न से बढ़ती है।"),
        GitaVerse(
            sanskrit: "भक्त्या त्वनन्यया शक्य अहमेवंविधोऽर्जुन।\nज्ञातुं द्रष्टुं च तत्त्वेन प्रवेष्टुं च परन्तप॥",
            hindi: "हे अर्जुन! केवल अनन्य भक्ति से ही मैं ऐसे जाना, देखा और भीतर प्रवेश करने योग्य हूँ।",
            english: "By single-hearted love alone can I be known, seen, and entered into.",
            ref: "Chapter 11 · Verse 54",
            why: "When the heart is heavy, Krishna doesn't ask for perfect practice — only honest love. Devotion counts even when it's just a tear and a whisper.",
            whyHi: "जब मन भारी हो, कृष्ण पूर्ण साधना नहीं माँगते — केवल सच्चा प्रेम माँगते हैं। एक आँसू और एक फुसफुसाहट भी भक्ति है।",
            action: "Light a diya or candle tonight for someone you miss.",
            actionHi: "आज रात किसी अपने के लिए एक दीया या मोमबत्ती जलाओ जिसकी याद सता रही हो।"),
    ],
    "Angry": [
        GitaVerse(
            sanskrit: "ध्यायतो विषयान्पुंसः सङ्गस्तेषूपजायते।\nसङ्गात्सञ्जायते कामः कामात्क्रोधोऽभिजायते॥",
            hindi: "जो मनुष्य विषयों का चिंतन करता है, उनसे आसक्ति होती है। आसक्ति से कामना उत्पन्न होती है, और कामना पूरी न होने पर क्रोध उत्पन्न होता है।",
            english: "Dwelling on things breeds attachment; attachment breeds desire; and unfulfilled desire gives birth to anger.",
            ref: "Chapter 2 · Verse 62",
            why: "Anger is the third link in a chain that started earlier — an expectation you kept replaying. Catch the replaying, and the fire loses its fuel.",
            whyHi: "क्रोध एक श्रृंखला की तीसरी कड़ी है — किसी अपेक्षा की, जिसे तुम बार-बार चलाते रहे। उसी बार-बार चलाने को पकड़ो, तो आग का ईंधन खत्म हो जाता है।",
            action: "Before reacting, ask: what expectation of mine just broke?",
            actionHi: "प्रतिक्रिया से पहले पूछो — मेरी कौन-सी अपेक्षा अभी टूटी?"),
        GitaVerse(
            sanskrit: "क्रोधाद्भवति सम्मोहः सम्मोहात्स्मृतिविभ्रमः।\nस्मृतिभ्रंशाद् बुद्धिनाशो बुद्धिनाशात्प्रणश्यति॥",
            hindi: "क्रोध से मोह होता है, मोह से स्मृति भ्रमित होती है। स्मृति भ्रमित होने से बुद्धि का नाश होता है, और बुद्धि नष्ट होने पर मनुष्य गिर जाता है।",
            english: "From anger comes delusion; delusion confuses memory; confusion destroys wisdom — and when wisdom is lost, one falls.",
            ref: "Chapter 2 · Verse 63",
            why: "Krishna shows the exact cost of one angry moment: it erases what you know is right. The words spoken in anger never come from your wisdom.",
            whyHi: "कृष्ण एक क्रोध-क्षण की कीमत बताते हैं: वह तुम्हारी समझ मिटा देता है। क्रोध में बोले गए शब्द तुम्हारी बुद्धि से आए ही नहीं होते।",
            action: "Wait one full minute before replying to whatever triggered you.",
            actionHi: "जिस बात ने भड़काया, उसके जवाब से पहले पूरा एक मिनट रुको।"),
        GitaVerse(
            sanskrit: "दुःखेष्वनुद्विग्नमनाः सुखेषु विगतस्पृहः।\nवीतरागभयक्रोधः स्थितधीर्मुनिरुच्यते॥",
            hindi: "जिसका मन दुखों में विचलित नहीं होता, सुखों से राग नहीं होता, और जो आसक्ति, भय और क्रोध से मुक्त है — वही स्थिरबुद्धि कहलाता है।",
            english: "Undisturbed in sorrow, free from craving, beyond attachment, fear and anger — that one is truly wise.",
            ref: "Chapter 2 · Verse 56",
            why: "Calm is not suppression — it's a trained distance between the trigger and the reaction. That distance is buildable, like a muscle.",
            whyHi: "शांति दबाव नहीं है — यह उद्दीपक और प्रतिक्रिया के बीच बनी दूरी है। वह दूरी मांसपेशी की तरह बनाई जा सकती है।",
            action: "Name your anger out loud once ('I am angry because…') — naming shrinks it.",
            actionHi: "अपना गुस्सा एक बार ऊँचे स्वर में नाम दो ('मैं गुस्सा हूँ क्योंकि…') — नाम देने से वह छोटा होता है।"),
        GitaVerse(
            sanskrit: "त्रिविधं नरकस्येदं द्वारं नाशनमात्मनः।\nकामः क्रोधस्तथा लोभस्तस्मादेतत्त्रयं त्यजेत्॥",
            hindi: "आत्मघाती नरक के तीन द्वार हैं — काम, क्रोध और लोभ। इसलिए इन तीनों को त्यज देना चाहिए।",
            english: "Three gates of self-destruction: desire, anger, and greed. Therefore, release these three.",
            ref: "Chapter 16 · Verse 21",
            why: "Krishna calls anger self-destructive — it burns the vessel that holds it. Holding onto it punishes you first, not them.",
            whyHi: "कृष्ण क्रोध को आत्मघाती कहते हैं — वह उसी भगले को जलाता है जिसमें वह था। उसे पकड़े रखने की सज़ा पहले तुम्हें मिलती है, उन्हें नहीं।",
            action: "Decide tonight: what will you stop demanding from that person?",
            actionHi: "आज रात तय करो — उस इंसान से तुम क्या माँगना बंद करोगे?"),
        GitaVerse(
            sanskrit: "कामक्रोधविमुक्तानां यतीनां यतचेतसाम्।\nअभिन्तो भवन्ति निर्वाणपरमां मत्संस्थितम्॥",
            hindi: "काम और क्रोध से मुक्त हुए, संयमी और स्थिरचित्त जनों को निर्वाणरूपी परम शान्ति प्राप्त होती है।",
            english: "Those freed from desire and anger, self-controlled and steady — they attain supreme peace, resting in Me.",
            ref: "Chapter 5 · Verse 26",
            why: "Peace is promised specifically to the angry-hearted who work on it — not to those who never felt anger. Your struggle is the qualification.",
            whyHi: "शांति का वचन विशेष रूप से उन्हीं के लिए है जिनके भीतर गुस्सा है और जो उस पर काम करते हैं — उनके लिए नहीं जिन्होंने कभी गुस्सा महसूस नहीं किया। तुम्हारी लड़ाई ही तुम्हारा अधिकार है।",
            action: "Walk 10 minutes outside today without your phone.",
            actionHi: "आज बिना फोन लिए दस मिनट बाहर चलो।"),
        GitaVerse(
            sanskrit: "अक्रोधः सत्यं दमः शान्तिरुपैति मत्परायणः॥",
            hindi: "अक्रोध, सत्य, संयम, शांति — जो मुझमें स्थित है, वही इन्हें प्राप्त करता है।",
            english: "Non-anger, truth, restraint, peace — these come to the one who rests in Me.",
            ref: "Chapter 16 · Verse 3",
            why: "Absence of anger is listed as a divine quality — it's not personality, it's practice. Every calm response is one prayer closer to peace.",
            whyHi: "अक्रोध को दैवी गुण गिना गया है — यह स्वभाव नहीं, अभ्यास है। हर शांत जवाब शांति की ओर एक कदम है।",
            action: "When irritation rises today, exhale slowly twice before speaking.",
            actionHi: "आज चिढ़ उठे तो बोलने से पहले दो बार धीमी निःश्वास छोड़ो।"),
        GitaVerse(
            sanskrit: "बुद्धिर्ज्ञानमसम्मोहः क्षमा सत्यं दमः शमः।\nसुखं दुःखं भवोऽभावो भयं चाभयमेव च॥",
            hindi: "बुद्धि, ज्ञान, असम्मोह, क्षमा, सत्य, संयम, शम, सुख, दुख, भव, अभाव, भय, अभय — ये सब भाव मुझमें ही उत्पन्न होते हैं।",
            english: "Intellect, knowledge, clarity, forgiveness, truth, restraint — even joy and sorrow, fear and fearlessness arise from Me.",
            ref: "Chapter 10 · Verse 4",
            why: "Even your anger arises within the divine order — it is not a sin to feel it. The teaching is not to feel nothing, but not to be ruled.",
            whyHi: "तुम्हारा गुस्सा भी दैवी क्रम में ही उत्पन्न होता है — उसे महसूस करना पाप नहीं। शिक्षा यह है कि कुछ मत महसूस करो, पर उसके वश में मत रहो।",
            action: "Forgive one person today — not for them, for your own steadiness.",
            actionHi: "आज एक इंसान को क्षमा करो — उसके लिए नहीं, अपनी स्थिरता के लिए।"),
        GitaVerse(
            sanskrit: "द्वन्द्वैर्विमुक्ताः सुखेन ब्रह्मसंस्पर्शमसुते ध्रुवम्॥",
            hindi: "जो द्वन्द्वों से मुक्त हो जाते हैं, वे निश्चित रूप से ब्रह्म के स्पर्श का सुख अनुभव करते हैं।",
            english: "Freed from the pairs of opposites, one surely touches the joy of the Eternal.",
            ref: "Chapter 2 · Verse 64",
            why: "Most anger is the mind insisting things must be different right now. Freedom begins the moment you allow this moment to exist.",
            whyHi: "अधिकांश गुस्सा मन का यह जिद है कि सब कुछ इसी क्षण बदल जाए। मुक्ति उस क्षण शुरू होती है जब तुम इस क्षण को होने देते हो।",
            action: "Say once today: 'This is how it is right now — and I can act from here.'",
            actionHi: "आज एक बार कहो: 'अभी यही हाल है — और मैं यहीं से आगे बढ़ सकता हूँ।'"),
    ],
    "Worried": [
        GitaVerse(
            sanskrit: "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥",
            hindi: "तेरा अधिकार केवल कर्म करने में है, उसके फल में कभी नहीं। इसलिए फल की चिंता छोड़ दो, और कर्म करते रहो।",
            english: "You have the right to act, but never to the fruits of your action. Release the worry about results — and keep doing your part.",
            ref: "Chapter 2 · Verse 47",
            why: "Worry is effort spent on the one thing you were never given control of: outcomes. Your energy belongs to the action itself.",
            whyHi: "चिंता वहाँ श्रम लगाना है जहाँ नियंत्रण कभी दिया ही नहीं गया: परिणाम। तुम्हारी ऊर्जा का धर्म केवल कर्म है।",
            action: "Write your top worry, then write what part of it is actually yours to do today.",
            actionHi: "अपनी सबसे बड़ी चिंता लिखो, फिर उसका जो अंश आज सच में तुम्हारे हाथ में है, वह अलग लिखो।"),
        GitaVerse(
            sanskrit: "अनन्याश्चिन्तयन्तो मां ये जनाः पर्युपासते।\nतेषां नित्याभियुक्तानां योगक्षेमं वहाम्यहम्॥",
            hindi: "जो लोग निष्कपट भाव से मेरा चिंतन करते हैं, उनकी जो कुछ चाहिए वह मैं देता हूँ, और जो उनके पास है वह मैं सुरक्षित रखता हूँ।",
            english: "Those who remember Me with a true heart — I carry what they lack, and protect what they have.",
            ref: "Chapter 9 · Verse 22",
            why: "Krishna personally takes responsibility for those who trust Him. The load you're rehearsing at 2am was never only yours to solve.",
            whyHi: "कृष्ण जिन पर भरोसा करते हैं उनकी ज़िम्मेदारी स्वयं लेते हैं। वह बोझ जिसे तुम रात दो बजे बार-बार बेचैनी में उठाते हो, केवल तुम्हारा हल करना नहीं था।",
            action: "Before sleep, hand over tomorrow's problem in one sentence: 'Krishna, this one is Yours tonight.'",
            actionHi: "सोने से पहले कल की एक समस्या एक वाक्य में सौंप दो: 'कृष्ण, यह आज रात आपकी।'"),
        GitaVerse(
            sanskrit: "असंशयं महाबाहो मनो दुर्निग्रहं चलम्।\nअभ्यासेन तु कौन्तेय वैराग्येण च गृह्यते॥",
            hindi: "हे महाबाहो! मन निश्चय ही चंचल और वश में करने में कठिन है। परन्तु अभ्यास और वैराग्य से इसे वश में किया जा सकता है।",
            english: "The mind is restless and hard to master — but it can be tamed, through steady practice and letting go.",
            ref: "Chapter 6 · Verse 35",
            why: "Krishna doesn't shame a racing mind — He says even He finds it restless, and then gives the method. Worry shrinks under routine, not willpower.",
            whyHi: "कृष्ण दौड़ते मन को शर्मिंदा नहीं करते — कहते हैं यह मन ज़िद्दी है, और फिर उपाय बताते हैं। चिंता इच्छाशक्ति से नहीं, दिनचर्या से घटती है।",
            action: "Pick one fixed worry-time today (5 minutes). Outside it, postpone every worry to that slot.",
            actionHi: "आज चिंता के लिए एक निश्चित समय रखो (5 मिनट)। उसके बाहर हर चिंता को उसी समय के लिए टाल दो।"),
        GitaVerse(
            sanskrit: "मयि सर्वाणि कर्माणि संन्यस्याध्यात्मचेतसा।\nनिराशीर्निर्ममो भूत्वा युध्यस्व विगतज्वरः॥",
            hindi: "सब कर्म मुझमें अर्पित करके, आत्मज्ञान से युक्त होकर, आशा-आसक्ति से रहित होकर, ममता छोड़कर निर्भय होकर युद्ध करो।",
            english: "Offer every action to Me, free of craving and possessiveness — fight without fever.",
            ref: "Chapter 3 · Verse 30",
            why: "'Without fever' — Krishna names anxiety exactly. Duty done from peace feels twice as light as duty done from panic.",
            whyHi: "'विगतज्वर' — कृष्ण बेचैनी को बिल्कुल इसी नाम से पुकारते हैं। शांति से किया कर्म पैनिक से किए कर्म से दोगुना हल्का लगता है।",
            action: "Start today's hardest task with one calm line: 'This is my offering, not my exam.'",
            actionHi: "आज का सबसे कठिन काम एक शांत वाक्य से शुरू करो: 'यह मेरा अर्पण है, मेरी परीक्षा नहीं।'"),
        GitaVerse(
            sanskrit: "नास्ति बुद्धिरयुक्तस्य न चायुक्तस्य भावना।\nन चाभावयतः शान्तिरशान्तस्य कुतः सुखम्॥",
            hindi: "जिसका मन युक्त नहीं, उसकी बुद्धि नहीं; बुद्धि न होने पर भावना नहीं; भावना रहित की शांति नहीं; शांति न हो तो सुख कहाँ?",
            english: "For the unfocused there is no wisdom; without reflection no peace; without peace, where is joy?",
            ref: "Chapter 2 · Verse 66",
            why: "Worry steals twice: first the peace, then the joy. Krishna traces both losses back to one root — a scattered mind.",
            whyHi: "चिंता दो बार चुराती है: पहले शांति, फिर सुख। कृष्ण दोनों हानियों की जड़ एक ही जगह बताते हैं — बिखरा हुआ मन।",
            action: "Ten slow breaths before opening your phone tomorrow morning.",
            actionHi: "कल सुबह फोन खोलने से पहले दस धीमी साँसें।"),
        GitaVerse(
            sanskrit: "अथैतदप्यशक्तोऽसि कर्तुं मद्योगमाश्रितः।\nसर्वकर्मफलत्यागं ततः कुरु यतात्मवान्॥",
            hindi: "यह भी यदि करने में असमर्थ हो, तो मुझमें आश्रित होकर सब कर्मों के फलों का त्याग कर — फल मुझे दे दे।",
            english: "If even this you cannot do, then simply give up all fruits of action to Me.",
            ref: "Chapter 12 · Verse 11",
            why: "Krishna's ladder has a lowest rung anyone can reach: just hand the outcome over. No technique needed — only honesty.",
            whyHi: "कृष्ण की सीढ़ी की सबसे निचली सीढ़ी कोई भी पहुँच सकता है: बस परिणाम को सौंप दो। कोई तकनीक नहीं — केवल सच्चाई।",
            action: "Say it once plainly today: 'I can't control this. I'm giving the result to You.'",
            actionHi: "आज सीधा एक बार कहो: 'मैं इसे नियंत्रित नहीं कर सकता। मैं परिणाम आपको सौंप रहा हूँ।'"),
        GitaVerse(
            sanskrit: "तं विद्याद्दुःखसंयोगवियोगं योगसंज्ञितम्॥",
            hindi: "दुख के संयोग से वियोग को ही योग कहा जाता है।",
            english: "Know that Yoga is the disconnection from union with sorrow.",
            ref: "Chapter 6 · Verse 23",
            why: "Anxiety feels fused to you, but Krishna calls it a 'union' — and unions can be unmade. Practice is the slow untying.",
            whyHi: "बेचैनी तुमसे जुड़ी हुई लगती है, पर कृष्ण उसे 'संयोग' कहते हैं — और संयोग टूट सकते हैं। अभ्यास उस धीमी खोल है।",
            action: "One mindful minute today: name 3 things you can see, 2 you can hear, 1 you can feel.",
            actionHi: "आज एक सचेत मिनट: 3 चीज़ें जो दिखें, 2 जो सुनाई दें, 1 जो महसूस हो — नाम लो।"),
        GitaVerse(
            sanskrit: "चेतसा सर्वकर्माणि मयि संन्यस्य मनसा।\nमय्यर्पितमनोबुद्धिर्मामेवैष्यस्यसंशयम्॥",
            hindi: "चित्त से सब कर्म मुझमें अर्पित करके, बुद्धि और मन मुझमें लगाकर, मुझे ही आश्रय बनाकर — निःसंशय मुझे ही प्राप्त होगा।",
            english: "Offering all actions with the mind resting in Me — you will reach Me, free of doubt.",
            ref: "Chapter 18 · Verse 57",
            why: "The promise at the end of worry: steady mind, offered work, no doubt at the finish line. The path is simple even when the heart is loud.",
            whyHi: "चिंता के अंत का वचन: स्थिर मन, अर्पित कर्म, और अंत में संशय नहीं। हृदय जितना शोर करे, मार्ग उतना ही सरल है।",
            action: "Do today's work once without announcing it anywhere — pure offering, no audience.",
            actionHi: "आज का एक काम बिना किसी को बताए करो — केवल अर्पण, कोई दर्शक नहीं।"),
    ],
    "Tired": [
        GitaVerse(
            sanskrit: "नेहाभिक्रमनाशोऽस्ति प्रत्यवायो न विद्यते।\nस्वल्पमप्यस्य धर्मस्य त्रायते महतो भयात्॥",
            hindi: "इस मार्ग में थोड़ा किया गया प्रयास भी व्यर्थ नहीं जाता, और इसका कोई बुरा फल नहीं होता। इसका थोड़ा-सा अभ्यास भी बड़े भय से बचा लेता है।",
            english: "On this path no effort is ever wasted, and no step backfires. Even a little practice protects you from great fear.",
            ref: "Chapter 2 · Verse 40",
            why: "On tired days you need this math: even a little counts fully. Nothing you did today was wasted, even if it felt like almost nothing.",
            whyHi: "थके हुए दिनों में यह हिसाब याद रखो: थोड़ा भी पूरा गिना जाता है। आज जो कुछ किया, वह व्यर्थ नहीं — चाहे न के बराबर लगे।",
            action: "Do one 2-minute version of your goal today. That's the whole assignment.",
            actionHi: "आज अपने लक्ष्य का 2-मिनट वाला संस्करण करो। बस यही पूरा काम है।"),
        GitaVerse(
            sanskrit: "नात्यश्नतस्तु योगोऽस्ति न चैकान्तमनश्नतः।\nन चातिस्वप्नशीलस्य जाग्रतो नैव चार्जुन॥",
            hindi: "हे अर्जुन! जो बहुत अधिक खाता है या बिल्कुल नहीं खाता, जो बहुत अधिक सोता है या बिल्कुल नहीं सोता — योग उसका नहीं होता। संतुलन ही रास्ता है।",
            english: "Not for one who eats too much or too little, nor one who sleeps too much or too little. Balance restores you.",
            ref: "Chapter 6 · Verse 16",
            why: "Exhaustion is often a rhythm problem, not a willpower problem. Krishna prescribes balance as the actual medicine.",
            whyHi: "थकान प्रायः इच्छाशक्ति की नहीं, दिनचर्या की समस्या होती है। कृष्ण संतुलन को ही दवा बताते हैं।",
            action: "Fix one anchor tonight: same sleep time or same wake time. One, not both.",
            actionHi: "आज रात एक समय-लंगर ठीक करो: सोने का या जागने का। एक, दोनों नहीं।"),
        GitaVerse(
            sanskrit: "सर्वारम्भा हि दोषेण धूमेनाग्निरिवावृताः॥",
            hindi: "सभी कार्य किसी न किसी दोष से घिरे होते हैं, जैसे अग्नि को धुएँ से घिरा रहता है। इससे घबराए बिना काम करते रहो।",
            english: "Every action carries some imperfection, as fire is covered by smoke. Do not let that stop you — keep going.",
            ref: "Chapter 18 · Verse 48",
            why: "Tiredness often whispers 'why bother, it won't be perfect.' Krishna: fire with smoke is still fire. Imperfect effort is still real.",
            whyHi: "थकान अक्सर फुसफुसाती है 'क्या फायदा, सबसो-बस ही होगा।' कृष्ण कहते हैं: धुएँ वाली आग भी आग है। अधूरी मेहनत भी सच्ची मेहनत है।",
            action: "Finish one task at 80% today and call it complete without guilt.",
            actionHi: "आज एक काम 80% पर पूरा कहो और बिना अपराधबोध के उसे समाप्त मानो।"),
        GitaVerse(
            sanskrit: "युक्ताहारविहारस्य युक्तचेष्टस्य कर्मसु।\nयुक्तस्वप्नावबोधस्य योगो भवति दुःखहा॥",
            hindi: "खान-पान, चेष्टा, कर्म, नींद और जागरण में संतुलित मनुष्य का योग दुःखनाशक हो जाता है।",
            english: "Balanced in food, movement, work, sleep and waking — Yoga destroys sorrow for such a one.",
            ref: "Chapter 6 · Verse 17",
            why: "The Gita is brutally practical here: your sadness and tiredness are partly metabolic. Regulating the day regulates the mind.",
            whyHi: "गीता यहाँ बेहद व्यावहारिक है: तुम्हारा उदासी और थकान आंशिक रूप से शरीर की चाल है। दिन को नियमित करो, मन नियमित होगा।",
            action: "Eat one meal today sitting down, without any screen.",
            actionHi: "आज एक भोजन बैठकर, बिना किसी स्क्रीन के करो।"),
        GitaVerse(
            sanskrit: "क्षिप्रं भवति धर्मात्मा शश्वच्छान्तिं निगच्छति॥",
            hindi: "वह शीघ्र ही धर्मात्मा बनता है और शाश्वत शान्ति को प्राप्त होता है।",
            english: "He quickly becomes righteous and attains lasting peace.",
            ref: "Chapter 9 · Verse 31",
            why: "Krishna promises recovery is fast. A stumble doesn't erase you — return is quick for those who turn back.",
            whyHi: "कृष्ण वचन देते हैं — लौटना शीघ्र होता है। लड़खड़ाने से तुम मिट नहीं जाते; जो लौटते हैं, उनकी वापसी तेज़ होती है।",
            action: "Restart the habit you dropped — today, at 1% size.",
            actionHi: "जो आदत छूट गई, उसे आज 1% आकार में फिर शुरू करो।"),
        GitaVerse(
            sanskrit: "यदा संहरते चायं कूर्मोऽङ्गानीव सर्वशः।\nइन्द्रियाणीन्द्रियार्थेभ्यस्तस्य प्रज्ञा प्रतिष्ठिता॥",
            hindi: "जब यह मन सभी इन्द्रियों को कूर्म (कछुआ) की भाँति अपने अंगों को सिकोड़ने से इन्द्रियों के विषयों से खींच लेता है, तब उसकी प्रज्ञा स्थित होती है।",
            english: "When, like a tortoise drawing in its limbs, one withdraws the senses from their objects — wisdom stands firm.",
            ref: "Chapter 2 · Verse 58",
            why: "The tortoise rests by withdrawing — not by fighting. Real rest sometimes looks like disappearing from noise for a while.",
            whyHi: "कछुआ खींचकर आराम करता है — लड़कर नहीं। सच्चा विश्राम कभी-कभी शोर से थोड़े समय के गायब होने जैसा दिखता है।",
            action: "Take a deliberate 20-minute 'tortoise hour' today: no notifications, no conversations.",
            actionHi: "आज एक सचेत 20-मिनट 'कछुए का समय' लो: कोई नोटिफिकेशन नहीं, कोई बातचीत नहीं।"),
        GitaVerse(
            sanskrit: "तुल्यनिन्दास्तुतिर्मौनी सन्तुष्टो येन केनचित्।\nअनिकेतः स्थिरमतिर्भक्तिमान्मे प्रियो नरः॥",
            hindi: "निंदा और स्तुति में सम, मौन, संतुष्ट, जहाँ कुछ भी मिले उससे संतोषी, निराश्रय और स्थिरबुद्धि मनुष्य मुझे प्रिय है।",
            english: "Equal in blame and praise, silent, content with anything, unattached, steady-minded — that person is dear to Me.",
            ref: "Chapter 12 · Verse 19",
            why: "Tiredness from performing for others ends when you stop needing their verdict. Contentment with 'enough' is a superpower.",
            whyHi: "दूसरों के लिए प्रदर्शन की थकान तब खत्म होती है जब उनका फैसला ज़रूरी न रह जाए। 'इतना काफी है' वाला संतोष एक वरदान है।",
            action: "Do one thing today purely because it feels right — with zero explanation to anyone.",
            actionHi: "आज एक काम केवल इसलिए करो कि वह सही लगता है — किसी को कोई स्पष्टीकरण नहीं।"),
        GitaVerse(
            sanskrit: "शनैः शनैरुपरमेत् बुद्ध्या धृतिगृहीतया।\nअत्मसंस्थं मनः कृत्वा न किञ्चिदपि चिन्तयेत्॥",
            hindi: "धैर्य द्वारा पकड़ी हुई बुद्धि से धीरे-धीरे, धीरे-धीरे विश्राम करो; मन को आत्मा में स्थिर करके कुछ भी न चिन्तन करो।",
            english: "Slowly, slowly, with patience-held intellect, come to rest — and think of nothing at all.",
            ref: "Chapter 6 · Verse 25",
            why: "'Slowly, slowly' — the Gita's own recovery pace. Healing is not one leap; it's a staircase you're allowed to climb tired.",
            whyHi: "'धीरे-धीरे' — गीता की अपनी उबरने की गति। उपचार एक छलाँग नहीं, वह सीढ़ियाँ हैं जिन्हें थके हुए भी चढ़ने की छूट है।",
            action: "Pick the smallest possible next step. Do only that. Stop. That counts as today.",
            actionHi: "सबसे छोटा अगला कदम चुनो। केवल वह करो। रुक जाओ। आज का काम पूरा।"),
    ],
    "Lost": [
        GitaVerse(
            sanskrit: "श्रेयान्स्वधर्मो विगुणः परधर्मात्स्वनुष्ठितात्।\nस्वभावनियतं कर्म कुर्वन्नाप्नोति किल्प्यति॥",
            hindi: "अपना स्वभावजन्य कर्म (चाहे उसमें कमियाँ रहें) श्रेष्ठ है — दूसरे का उत्तम रूप से किया गया कर्म नहीं। अपने रास्ते पर चलने से कोई हानि नहीं।",
            english: "Better your own path walked imperfectly than another's path walked perfectly. On your own road, you never lose.",
            ref: "Chapter 18 · Verse 47",
            why: "Feeling lost often means you're comparing roads. Krishna: the wrong road walked as yours beats the right road walked as someone else's.",
            whyHi: "खोया हुआ महसूस होना प्रायः रास्तों की तुलना है। कृष्ण कहते हैं: अपने रास्ते पर लड़खड़ाते चलना दूसरे के रास्ते पर पूर्ण चलने से श्रेष्ठ है।",
            action: "Cancel one comparison today: unfollow, skip, or simply refuse to measure for 24 hours.",
            actionHi: "आज एक तुलना रद्द करो: अनफॉलो करो, छोड़ दो, या 24 घंटे मापने से मना कर दो।"),
        GitaVerse(
            sanskrit: "कार्पण्यदोषोपहतस्वभावः पृच्छामि त्वां धर्मसंमूढचेताः।\nयच्छ्रेयः स्यान्निश्चितं ब्रूहि तन्मे शिष्यस्तेऽहं शाधि मां त्वां प्रपन्नम्॥",
            hindi: "मेरा स्वभाव कायरता के दोष से युक्त हो गया है, मेरा मन धर्म में विभ्रमित है। मुझे बताओ क्या श्रेयकर है। मैं तुम्हारा शिष्य हूँ — मुझे शिक्षा दो।",
            english: "My nature is overcome by weakness, my mind confused about duty. Tell me what is truly good. I am Your student — teach me.",
            ref: "Chapter 2 · Verse 7",
            why: "The Gita itself starts with a lost person asking for direction. Asking for guidance is not failure — it is the doorway every seeker enters by.",
            whyHi: "गीता का आरंभ ही एक खोए हुए इंसान की दिशा-माँग से होता है। मार्गदर्शन माँगना असफलता नहीं — यही वह द्वार है जिससे हर साधक अंदर आता है।",
            action: "Ask one wise person for one specific piece of advice today — like Arjuna did.",
            actionHi: "आज किसी बुद्धिमान से एक ठोस सलाह माँगो — जैसे अर्जुन ने माँगी।"),
        GitaVerse(
            sanskrit: "निर्मानमोहा जितसङ्गदोषा अध्यात्मनित्या विनिवृत्तकामाः।\nद्वन्द्वैर्विमुक्ताः सुखदुःखसंज्ञैर्गच्छन्त्यमूढाः पदमव्ययं तत्॥",
            hindi: "जो मान-मोह से रहित, संग के दोष से विजित, आत्मविद्या में नित्य और कामनाओं से मुक्त होकर — अजर अमर पद को प्राप्त होते हैं।",
            english: "Free from pride and delusion, beyond attachment, dwelling in the Self — the undeluded reach the imperishable goal.",
            ref: "Chapter 15 · Verse 4",
            why: "Lostness is temporary when you know what cannot be lost. The goal isn't out there — it's the part of you that never changes.",
            whyHi: "खोया होना तब समाप्त होता है जब पता हो कि क्या कभी खो ही नहीं सकता। लक्ष्य बाहर नहीं — वह तुम्हारा वह भीतरी अंश है जो कभी नहीं बदलता।",
            action: "List 3 things about you that have stayed true through every change.",
            actionHi: "वे 3 बातें लिखो जो हर बदलाव में तुम्हारे भीतर सच रहीं।"),
        GitaVerse(
            sanskrit: "अपि चेदसि पापेभ्यः सर्वेभ्यः पापकृत्तमः।\nसर्वं ज्ञानप्लवेनैव वृजिनं सन्तरिष्यसि॥",
            hindi: "यदि तुम समस्त पापकर्ताओं में सबसे पापी भी हो, तो भी ज्ञानरूपी नाव से तुम पार उतर जाओगे।",
            english: "Even if you were the most sinful of all, the boat of knowledge would carry you across.",
            ref: "Chapter 4 · Verse 36",
            why: "Whatever mistakes you're counting, Krishna says the boat still floats. No past disqualifies you from direction.",
            whyHi: "जितनी गिनती भर गलतियाँ हों, कृष्ण कहते हैं — नाव चलती रहेगी। कोई अतीत तुम्हें दिशा का अधिकारी नहीं होने से रोक सकता।",
            action: "Forgive yourself for one specific mistake today — say it, then let it dock.",
            actionHi: "आज एक ठोस गलती के लिए खुद को क्षमा करो — उसे कहो, फिर उसे घाट छोड़ दो।"),
        GitaVerse(
            sanskrit: "यथैकतन्त्रमुद्यानं सर्वभूतेषु नोपपद्यते।\nतथैकतन्त्रं संकल्प्य योगमाश्रित उच्यसे॥",
            hindi: "जैसे बादल सब भूतों में नहीं समाते, वैसे ही एकाग्र करके योग में स्थित हो जाओ।",
            english: "…become single-threaded, and take refuge in Yoga.",
            ref: "Chapter 6 · Verse 20",
            why: "When everything is scattered, one thread is enough. Direction is not a map — it's the next single thing done wholeheartedly.",
            whyHi: "जब सब बिखरा हो, तो एक धागा भी पर्याप्त है। दिशा कोई नक्शा नहीं — अगला एक काम पूरे मन से कर लेना ही दिशा है।",
            action: "Choose one thread for this week. Write it where you'll see it every morning.",
            actionHi: "इस हफ्ते के लिए एक धागा चुनो। उसे वहाँ लिखो जहाँ हर सुबह दिखे।"),
        GitaVerse(
            sanskrit: "अनेकजन्मसंसिद्धस्ततो याति परां गतिम्॥",
            hindi: "अनेक जन्मों के अभ्यास से सिद्ध होकर वह परम गति को प्राप्त होता है।",
            english: "Perfected through many striving births, he reaches the supreme goal.",
            ref: "Chapter 6 · Verse 45",
            why: "You are not behind. Krishna measures journey in lifetimes — this confusing stretch is a chapter, not the ending.",
            whyHi: "तुम पीछे नहीं हो। कृष्ण यात्रा जन्मों में मापते हैं — यह उलझा हुआ दौर एक अध्याय है, अंत नहीं।",
            action: "Zoom out: write what this confusion might be teaching you that comfort never could.",
            actionHi: "ज़ूम आउट करो: लिखो कि यह उलझन क्या सिखा रही है जो आराम कभी नहीं सिखा सकता था।"),
        GitaVerse(
            sanskrit: "इति ते ज्ञानमाख्यातं गुह्याद्गुह्यतरं मया।\nविमृश्यैतदशेषेण यतेच्छसि तथा कुरु॥",
            hindi: "मैंने तुम्हें यह ज्ञान गुह्य से भी अधिक गुह्य बता दिया। इसे पूर्ण विचार करके जैसा चाहो वैसा करो।",
            english: "I have told you this knowledge, deeper than any secret. Reflect on it fully — then do as you wish.",
            ref: "Chapter 18 · Verse 63",
            why: "Krishna gives full agency: deliberate, then choose. Clarity doesn't come before deciding — it often comes after you commit.",
            whyHi: "कृष्ण पूरा अधिकार देते हैं: विचार करो, फिर चुनो। स्पष्टता निर्णय से पहले नहीं आती — प्रायः वचनबद्ध होने के बाद आती है।",
            action: "Decide the one thing you've been circling. Do it within 48 hours.",
            actionHi: "जिस निर्णय के चारों ओर घूम रहे हो, उसे लो। 48 घंटे में कर दिखाओ।"),
        GitaVerse(
            sanskrit: "यदा यदा हि धर्मस्य ग्लानिर्भवति भारत।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥",
            hindi: "हे भारत! जब-जब धर्म की हानि और अधर्म की वृद्धि होती है, तब-तब मैं स्वयं प्रकट होता हूँ। सही समय आता है।",
            english: "Whenever right seems to fade and darkness rises, I manifest Myself. Order always returns.",
            ref: "Chapter 4 · Verse 7",
            why: "The darkest moment is exactly when help arrives. Krishna's timing is not early — but it has never once been absent.",
            whyHi: "सबसे अँधेरा क्षण ही है जब सहायता पहुँचती है। कृष्ण का समय जल्दी नहीं आता — पर वह एक बार भी अनुपस्थित नहीं रहा।",
            action: "Recall one time help arrived when you'd given up. Keep that memory as evidence.",
            actionHi: "वह एक क्षण याद करो जब तुमने उम्मीद छोड़ दी थी और सहायता फिर भी पहुँची थी। उस याद को प्रमाण की तरह रखो।"),
    ],
    "Peaceful": [
        GitaVerse(
            sanskrit: "विहाय कामान्यः सर्वान्पुमांश्चरति निःस्पृहः।\nनिर्ममो निरहङ्कारः स शान्तिमधिगच्छति॥",
            hindi: "जो पुरुष सब कामनाओं को छोड़कर निःस्पृह होकर, ममता और अहंकार से रहित होकर विचरता है, वही परम शांति को प्राप्त होता है।",
            english: "One who moves through life free of craving, possessiveness and ego — that one alone attains peace.",
            ref: "Chapter 2 · Verse 71",
            why: "Peace isn't added — it's what remains when grasping stops. Today's calm is proof you've practiced this well.",
            whyHi: "शांति जोड़ी नहीं जाती — पकड़ना जब रुक जाता है, तब जो बचता है, वही शांति है। आज की शांति प्रमाण है कि तुमने यह अच्छी तरह सीखा है।",
            action: "Enjoy one thing today without capturing it — no photo, just presence.",
            actionHi: "आज एक चीज़ का आनंद बिना उसे कैद किए लो — कोई फोटो नहीं, केवल उपस्थिति।"),
        GitaVerse(
            sanskrit: "यथा दीपो निवातस्थो नेङ्गते सोपमा स्मृता।\nयोगिनो यतचित्तस्य युञ्जतो योगमात्मनः॥",
            hindi: "जैसे बिना हवा वाले स्थान में जलता दीपक नहीं हिलता, वैसे ही जिस योगी का मन वश में है, वह आत्मा में स्थिर रहता है।",
            english: "As a lamp in a windless place does not flicker — so is the one whose mind is still and resting within.",
            ref: "Chapter 6 · Verse 19",
            why: "Stillness is an achievement of environment and practice: fewer winds, steadier flame. Protect your windless places.",
            whyHi: "स्थिरता परिवेश और अभ्यास की उपलब्धि है: कम हवा, अधिक स्थिर लौ। अपनी निर्वात जगहों की रक्षा करो।",
            action: "Identify your 'wind' (the biggest daily disturbance) and reduce it by one notch today.",
            actionHi: "अपनी 'हवा' पहचानो (दिन की सबसे बड़ी बाधा) और आज उसे एक सीढ़ी कम करो।"),
        GitaVerse(
            sanskrit: "यस्मान्नोद्विजते लोको लोकान्नोद्विजते च यः।\nहर्षामर्षभयोद्वेगैर्मुक्तो यः स च मे प्रियः॥",
            hindi: "जिससे कोई व्यक्ति परेशान नहीं होता, और जो किसी से परेशान नहीं होता — जो हर्ष, क्रोध, भय और बेचैनी से मुक्त है, वह मुझे प्रिय है।",
            english: "One who troubles no one and is troubled by no one — free from excitement, anger, fear and anxiety — is dear to Me.",
            ref: "Chapter 12 · Verse 15",
            why: "Your calm is not passivity — Krishna calls it a form of love. Being untroubled and untroubling is a spiritual practice.",
            whyHi: "तुम्हारी शांति निष्क्रियता नहीं — कृष्ण उसे प्रेम का रूप कहते हैं। न स्वयं व्याकुल होना, न किसी को करना — यही साधना है।",
            action: "Bring your calm to one tense moment today instead of escaping it.",
            actionHi: "आज एक तनावग्रस्त क्षण में अपनी शांति ले जाओ — उससे भागने की बजाय।"),
        GitaVerse(
            sanskrit: "सा त्वसा परमां शान्तिं निर्वाणपरमाममृतम्॥",
            hindi: "वह शान्ति परम, निर्वाणरूप, अमृतमयी है।",
            english: "That peace is supreme — nirvana-like, immortal.",
            ref: "Chapter 2 · Verse 72",
            why: "The Gita's final word on peace: it is not a mood, it is a home you can live in permanently.",
            whyHi: "शांति पर गीता का अंतिम वचन: वह कोई क्षणिक भाव नहीं, वह एक घर है जिसमें स्थायी रूप से रहा जा सकता है।",
            action: "Note today's calmest moment in detail — you're mapping the way home.",
            actionHi: "आज के सबसे शांत क्षण को विस्तार से नोट करो — तुम घर का रास्ता माप रहे हो।"),
        GitaVerse(
            sanskrit: "भोक्तारं यज्ञतपसां सर्वलोकमहेश्वरम्।\nसुहृदं सर्वभूतानां ज्ञात्वा मां शान्तिमृच्छति॥",
            hindi: "मुझे यज्ञ-तप का भोक्ता, सर्वलोकों का महेश्वर और सब भूतों का सुहृद जानकर मनुष्य शान्ति प्राप्त करता है।",
            english: "Knowing Me as the enjoyer of all sacrifice, the Lord of all worlds, the friend of all beings — one attains peace.",
            ref: "Chapter 5 · Verse 29",
            why: "Peace arrives with three knowings: life is an offering, something greater holds it, and friendship underlies everything.",
            whyHi: "शांति तीन जानकारियों से आती है: जीवन एक अर्पण है, कुछ विशाल उसे थामे है, और हर ओर मित्रता ही नींव है।",
            action: "Treat one stranger as a friend today — a greeting, a small kindness.",
            actionHi: "आज एक अजनबी से मित्र जैसा व्यवहार करो — एक अभिवादन, एक छोटी सहानुभूति।"),
        GitaVerse(
            sanskrit: "आत्मौपम्येन सर्वत्र समं पश्यति योऽर्जुन।\nसुखं वा यदि वा दुःखं स योगी परमो मतः॥",
            hindi: "हे अर्जुन! जो आत्मा की उपमा से सर्वत्र सम देखता है — सुख में हो या दुख में — वही योगी परम माना जाता है।",
            english: "Who, by the likeness of self, sees equality everywhere — in joy or sorrow — that yogi is supreme.",
            ref: "Chapter 6 · Verse 32",
            why: "Seeing yourself in others flattens conflict before it forms. Equality of vision is peace practiced at the source.",
            whyHi: "दूसरों में खुद को देखना झगड़े को बनने से पहले समतल कर देता है। समदृष्टि शांति का स्रोत पर अभ्यास है।",
            action: "In one disagreement today, state the other side's view until they agree you got it.",
            actionHi: "आज किसी एक मतभेद में दूसरे पक्ष की बात तब तक दोहराओ जब तक वह स्वीकार न करे कि तुमने समझ लिया।"),
        GitaVerse(
            sanskrit: "अद्वेष्टा सर्वभूतानां मैत्रः करुण एव च।\nनिर्ममो निरहङ्कारः समदुःखसुखः क्षमी॥",
            hindi: "जो सब प्राणियों से द्वेष रहित, मैत्र और करुणामय है, ममता और अहंकार रहित, सुख-दुख में सम और क्षमाशील है।",
            english: "Hating none, friendly and compassionate to all, free of 'mine' and ego, equal in joy and sorrow, forgiving.",
            ref: "Chapter 12 · Verse 13",
            why: "Krishna's portrait of the ideal person starts with goodwill — peace of mind and peace with others are one practice.",
            whyHi: "कृष्ण के आदर्श मनुष्य का पहला चित्र ही सद्भाव है — मन की शांति और दूसरों के साथ शांति एक ही अभ्यास है।",
            action: "Send one unasked kind message today. No follow-up, no agenda.",
            actionHi: "आज एक अनकहा, अनचाहा कोमल संदेश भेजो। बिना प्रत्युत्तर की अपेक्षा, बिना किसी उद्देश्य।"),
        GitaVerse(
            sanskrit: "युञ्जन्नेवं सदात्मानं योगी नियतचेतसः।\nशान्तिं निर्वाणपरमां मत्संस्थामधिगच्छति॥",
            hindi: "ऐसा सदा आत्मा में स्थिर रहकर योगी नियतचित्त होकर निर्वाणरूपी परम शान्ति — जो मुझमें स्थित है — प्राप्त कर लेता है।",
            english: "Thus ever uniting the self, the disciplined yogi attains supreme peace that rests in Me.",
            ref: "Chapter 6 · Verse 28",
            why: "Peace has an address: it rests in Krishna. Returning there daily is what makes it reliable rather than lucky.",
            whyHi: "शांति का एक पता है: वह कृष्ण में स्थित है। रोज़ वहाँ लौटना ही उसे संयोग से भरोसेमंद बनाता है।",
            action: "Two minutes of stillness at the same time today — build the return route.",
            actionHi: "आज एक ही समय पर दो मिनट निश्चलता — लौटने का मार्ग बनाओ।"),
    ],
    "Grateful": [
        GitaVerse(
            sanskrit: "पत्रं पुष्पं फलं तोयं यो मे भक्त्या प्रयच्छति।\nतदहं भक्त्युपहृतमश्नामि प्रयतात्मनः॥",
            hindi: "जो भक्त प्रेम से मुझे एक पत्ता, फूल, फल या पानी अर्पित करता है, मैं उस प्रेम से अर्पित वस्तु को स्वीकार करता हूँ।",
            english: "If someone offers Me with love a leaf, a flower, a fruit, or water — I accept it.",
            ref: "Chapter 9 · Verse 26",
            why: "Krishna doesn't measure the gift — only the love in it. Your smallest thank-you today is received in full.",
            whyHi: "कृष्ण भेंट को नहीं, उसमें भरे प्रेम को मापते हैं। आज का तुम्हारा सबसे छोटा धन्यवाद पूर्णतः स्वीकार होता है।",
            action: "Offer today's first meal silently as a thank-you before eating.",
            actionHi: "आज का पहला भोजन खाने से पहले चुपचाप धन्यवाद स्वरूप अर्पित करो।"),
        GitaVerse(
            sanskrit: "यत्करोषि यदश्नासि यज्जुहोषि ददासि यत्।\nयत्तपस्यसि कौन्तेय तत्कुरुष्व मदर्पणम्॥",
            hindi: "हे कुन्तीपुत्र! जो कुछ तू करता है, खाता है, अर्पित करता है, देता है या तप करता है — वह सब मुझे अर्पित करके कर। सब कुछ एक वरदान है।",
            english: "Whatever you do, whatever you eat, whatever you give — do it all as an offering. Everything is a gift.",
            ref: "Chapter 9 · Verse 27",
            why: "Gratitude reframes ordinary days: eating, working, giving — all become sacred when seen as circles of gift and return.",
            whyHi: "कृतज्ञता साधारण दिनों को बदल देती है: खाना, काम, देना — सब उपहार और वापसी के चक्र के रूप में देखे तो सब पवित्र हो जाता है।",
            action: "Before one routine task today, say: 'This too is an offering.'",
            actionHi: "आज किसी एक रूटीन काम से पहले कहो: 'यह भी एक अर्पण है।'"),
        GitaVerse(
            sanskrit: "श्रद्धावाँल्लभते ज्ञानं तत्परः संयतेन्द्रियः।\nज्ञानं लब्ध्वा परां शान्तिमचिरेणाधिगच्छति॥",
            hindi: "श्रद्धावान् और इन्द्रियों को वश में करने वाला मनुष्य ज्ञान प्राप्त करता है, और ज्ञान पाकर शीघ्र ही परम शांति को प्राप्त कर लेता है।",
            english: "One with faith and a disciplined mind gains true knowledge — and quickly attains supreme peace.",
            ref: "Chapter 4 · Verse 39",
            why: "Faith is treated as a faculty that speeds everything. Your trust is not naive — it's efficient.",
            whyHi: "श्रद्धा को एक ऐसी शक्ति कहा गया है जो सब तेज़ कर देती है। तुम्हारा भरोसा मूर्खता नहीं — वह तेज़ है।",
            action: "Thank one person today for something they did long ago and never knew mattered.",
            actionHi: "आज किसी एक को उसके बहुत पुराने किए के लिए धन्यवाद कहो जिसे उसे पता ही नहीं कि उसका वह काम कितना मायने रखता था।"),
        GitaVerse(
            sanskrit: "आर्तो जिज्ञासुरर्थार्थी ज्ञानी च भरतर्षभ।\nचतुर्विधा भजन्ते मां जनाः सुकृतिनोऽर्जुन॥",
            hindi: "हे भरतश्रेष्ठ! चार प्रकार के सुकृति जन मुझे भजते हैं — आर्त (दुखी), जिज्ञासु, अर्थार्थी और ज्ञानी।",
            english: "Four kinds of good people worship Me: the suffering, the curious, the seeker of wealth, and the wise.",
            ref: "Chapter 7 · Verse 16",
            why: "Krishna welcomes every motivation — even gratitude mixed with need. You never have to purify your feelings before coming.",
            whyHi: "कृष्ण हर प्रेरणा का स्वागत करते हैं — ज़रूरत में मिली कृतज्ञता भी। आने से पहले अपनी भावनाओं को शुद्ध करना ज़रूरी नहीं।",
            action: "Write today's gratitude exactly as it is — even if it's messy or self-interested.",
            actionHi: "आज की कृतज्ञता जैसी है वैसी लिखो — बिगड़ी हुई हो या स्वार्थ में मिली हो।"),
        GitaVerse(
            sanskrit: "तेषां सततयुक्तानां भजतां प्रीतिपूर्वकम्।\nददामि बुद्धियोगं तं येन मामुपयान्ति ते॥",
            hindi: "जो प्रीति पूर्वक सदा मुझे भजते हैं, उन्हें मैं बुद्धियोग देता हूँ, जिससे वे मुझे प्राप्त होते हैं।",
            english: "To those who worship Me with love, constantly — I give the understanding by which they come to Me.",
            ref: "Chapter 10 · Verse 10",
            why: "Grateful hearts receive clarity as a gift. What you call 'good luck in seeing things clearly' is often love being answered.",
            whyHi: "प्रेमपूर्वक सदा भजने वालों को स्पष्टता भेंट में मिलती है। तुम्हारा 'आज दिमाग साफ़ चला' अक्सर उस प्रेम का उत्तर होता है जो तुमने पहले दिया था।",
            action: "Recall one 'lucky' clear decision — thank the love behind it.",
            actionHi: "एक 'भाग्यशाली' सही निर्णय याद करो — उसके पीछे के प्रेम को धन्यवाद दो।"),
        GitaVerse(
            sanskrit: "अनन्यचेताः सततं यो मां स्मरति नित्यशः।\nतस्याहं सुलभः पार्थ नित्ययुक्तस्य योगिनः॥",
            hindi: "हे पार्थ! जो अनन्य चित्त होकर नित्य मुझे स्मरण करता है, उस नित्य युक्त योगी के लिए मैं सुलभ हूँ।",
            english: "For one who remembers Me constantly, single-hearted — I am easily reached.",
            ref: "Chapter 8 · Verse 14",
            why: "Remembrance is the whole practice — and Krishna says it makes Him 'easily' available. Gratitude is remembrance in its sweetest form.",
            whyHi: "स्मरण ही पूरी साधना है — और कृष्ण कहते हैं कि इससे वे 'सहज' मिल जाते हैं। कृतज्ञता स्मरण का सबसे मधुर रूप है।",
            action: "Set one small trigger (door handle, kettle) to remind you: one grateful thought each time.",
            actionHi: "एक छोटा संकेत चुनो (दरवाज़े का हैंडल, केतली) — हर बार एक कृतज्ञ विचार याद दिलाने के लिए।"),
        GitaVerse(
            sanskrit: "मन्मना भव मद्भक्तो मद्याजी मां नमस्कुरु।\nमामेवैष्यसि सत्यं ते प्रतिजाने प्रियोऽसि मे॥",
            hindi: "मुझको ही ध्यान में रखो, मेरा भक्त बनो, मुझे अर्पित करो, मुझे प्रणाम करो — मुझे प्राप्त होगा ही। मैं तुझसे सत्य प्रतिज्ञा करता हूँ — तू मुझे प्रिय है।",
            english: "Keep Me in your mind, be My devotee, offer, bow — you will reach Me. I promise truly: you are dear to Me.",
            ref: "Chapter 9 · Verse 34",
            why: "The promise ends with the reason: 'you are dear to Me.' Gratitude is simply replying to a love that spoke first.",
            whyHi: "वचन का अंत कारण है: 'तू मुझे प्रिय है।' कृतज्ञता बस उस प्रेम का उत्तर है जिसने पहले बोला था।",
            action: "Answer the promise once today: 'And You are dear to me.'",
            actionHi: "आज एक बार उस वचन का उत्तर दो: 'और आप मुझे प्रिय हैं।'"),
        GitaVerse(
            sanskrit: "यज्ञदानतपःकर्म न त्याज्यं कार्यमेव तत्।\nयज्ञो दानं तपश्चैव पावनानि मनीषिणाम्॥",
            hindi: "यज्ञ, दान और तप कर्म त्याज्य नहीं हैं — वे कर्तव्य ही हैं। ये बुद्धिमानों के लिए शुद्धिकारक हैं।",
            english: "Sacrifice, giving, and austerity are not to be abandoned — they purify the wise.",
            ref: "Chapter 18 · Verse 5",
            why: "Giving is not an interruption of a good life — it is the practice that keeps the heart clean. Gratitude matures into generosity.",
            whyHi: "देना अच्छे जीवन का व्यवधान नहीं — वही वह साधना है जो हृदय को साफ़ रखती है। कृतज्ञता परिपक्व होकर उदारता बनती है।",
            action: "Give one small thing away today — money, time, or a genuine compliment.",
            actionHi: "आज एक छोटी चीज़ दे दो — पैसा, समय, या एक सच्ची प्रशंसा।"),
    ],
    "Focus": [
        GitaVerse(
            sanskrit: "योगस्थः कुरु कर्माणि सिद्ध्यसिद्ध्योः समो भूत्वा।\nसमत्वं योग उच्यते॥",
            hindi: "जो व्यक्ति योग में स्थिर होकर, सफलता और असफलता में समान रहकर काम करता है — समत्व को ही योग कहते हैं।",
            english: "Act with a steady mind, equal in success and failure — this evenness is itself Yoga.",
            ref: "Chapter 2 · Verse 48",
            why: "Distraction is often emotional: wins make us giddy, failures make us avoid. Evenness is the focus skill underneath the focus habit.",
            whyHi: "ध्यान भटकना प्रायः भावनात्मक होता है: सफलता उछाल लाती है, असफलता बचाव। समत्व ही वह कौशल है जिस पर एकाग्रता की आदत टिकी है।",
            action: "Before your next task, decide what result you can accept — then work unburdened.",
            actionHi: "अगले काम से पहले तय करो कि कौन-सा परिणाम स्वीकार्य है — फिर निर्भार होकर काम करो।"),
        GitaVerse(
            sanskrit: "यतो यतो निश्चरति मनश्चञ्चलमस्थिरम्।\nततस्ततो नियम्यैतदात्मन्येव वशं नयेत्॥",
            hindi: "जहाँ-जहाँ से चंचल और अस्थिर मन भटकता है, वहाँ से इसे धीरे से रोककर वापस लाओ और आत्मा में ही स्थिर कर दो।",
            english: "Whenever the restless mind wanders away, gently bring it back — again and again — and rest it within.",
            ref: "Chapter 6 · Verse 26",
            why: "Focus is not never-wandering; it is the gentle return. Every time you bring the mind back, the muscle grows — that rep IS the practice.",
            whyHi: "एकाग्रता कभी भटकना ही नहीं है; वह कोमल वापसी है। मन को हर बार लौटाने पर मांसपेशी बढ़ती है — वही दोहराव ही साधना है।",
            action: "When you drift today, return without self-criticism. The return is the success.",
            actionHi: "आज ध्यान भटके तो बिना आत्म-आलोचना के लौट आओ। लौट आना ही सफलता है।"),
        GitaVerse(
            sanskrit: "श्रुतिविप्रतिपन्ना ते यदा स्थास्यति निश्चला।\nसमाधावचला बुद्धिस्तदा योगमवाप्स्यसि॥",
            hindi: "जब तेरी बुद्धि, शास्त्रों के विभिन्न वचनों से भ्रमित होकर नहीं, बल्कि निश्चल और समाधि में अचल हो जाएगी — तब तू योग प्राप्त कर लेगा।",
            english: "When your mind, no longer pulled by endless opinions, stands firm and unmoving — you will reach true focus.",
            ref: "Chapter 2 · Verse 53",
            why: "Part of focus fatigue is input overload — everyone's opinion, every notification. Stillness requires closing some doors for good.",
            whyHi: "एकाग्रता की थकान का एक कारण इनपुट-विस्फोट है — हर किसी की राय, हर नोटिफिकेशन। स्थिरता के लिए कुछ दरवाज़े हमेशा के लिए बंद करने पड़ते हैं।",
            action: "Turn off one category of notifications permanently today.",
            actionHi: "आज नोटिफिकेशन की एक पूरी श्रेणी स्थायी रूप से बंद करो।"),
        GitaVerse(
            sanskrit: "असंयतात्मना योगो दुष्प्राप इति मे मतिः।\nवश्यात्मना वतश्क्तेन शक्य इत्यभिपूज्यते॥",
            hindi: "असंयत आत्मा के लिए योग दुर्लभ है, पर वश में किए आत्मा और प्रयत्नशील के लिए यह प्राप्य है — यह मेरी मति है।",
            english: "For the uncontrolled self, Yoga is hard to attain — but for the self-restrained and striving, it is achievable.",
            ref: "Chapter 6 · Verse 36",
            why: "Krishna is realistic: focus is hard for the untrained and achievable for the trained. The gap between those two is just practice days.",
            whyHi: "कृष्ण व्यावहारिक हैं: बिना अभ्यास के लिए एकाग्रता कठिन है, अभ्यासी के लिए संभव। इन दोनों के बीच का अंतर केवल अभ्यास के दिन हैं।",
            action: "Do a 10-minute single-task block today. One task, one window, no tabs.",
            actionHi: "आज 10-मिनट का एक-काम-ब्लॉक करो। एक काम, एक खिड़की, कोई दूसरा टैब नहीं।"),
        GitaVerse(
            sanskrit: "मनःप्रसादः सौम्यत्वं मौनमात्मविनिग्रहः।\nभावसंशुद्धिरित्येतत्तपो मानसमुच्यते॥",
            hindi: "मन की प्रसन्नता, सौम्यता, मौन, आत्म-संयम और भाव की शुद्धि — यह मानसिक तप कहा जाता है।",
            english: "Cheerfulness of mind, gentleness, silence, self-restraint, purity of feeling — this is the austerity of mind.",
            ref: "Chapter 17 · Verse 14",
            why: "Krishna ranks a cheerful, gentle mind as serious discipline — not a lucky mood. Guarding your inner weather is spiritual work.",
            whyHi: "कृष्ण प्रसन्न और सौम्य मन को गंभीर तप मानते हैं — कोई भाग्य से मिला मूड नहीं। अपने भीतरी मौसम की रक्षा आध्यात्मिक कार्य है।",
            action: "Choose your first input of tomorrow (what you read/hear on waking) deliberately tonight.",
            actionHi: "कल का पहला इनपुट (जागते ही क्या पढ़ोगे/सुनोगे) आज रात जानबूझकर चुनो।"),
        GitaVerse(
            sanskrit: "भोगैश्वर्यप्रसक्तानां तयापहृतचेतसाम्।\nव्यवसायात्मिका बुद्धिः समाधौ नो विधीयते॥",
            hindi: "जिनका चित्त भोग और ऐश्वर्य में खींच लिया गया है, उनकी बुद्धि समाधि में व्यवस्थित नहीं होती।",
            english: "For minds captured by pleasures and luxuries, resolute focus never forms.",
            ref: "Chapter 2 · Verse 44",
            why: "Not all distraction is weakness — some is capture. Every app competing for you has a design budget; your attention needs a defense budget.",
            whyHi: "सारा ध्यान-भटकाव कमज़ोरी नहीं — कुछ तो पकड़ है। हर ऐप के पीछे डिज़ाइन-बजट लगा है; तुम्हारे ध्यान की भी रक्षा-व्यवस्था चाहिए।",
            action: "Delete or move one attention-thief off your home screen today.",
            actionHi: "आज एक ध्यान-हरण ऐप को होम स्क्रीन से हटाओ या डिलीट करो।"),
        GitaVerse(
            sanskrit: "चञ्चलं हि मनः कृष्ण प्रमाथि बलवद्दृढम्।\nतस्याहं निग्रहं मन्ये वायोरिव सुदुष्करम्॥",
            hindi: "हे कृष्ण! मन चंचल, विक्षुब्ध, बलवान और दृढ है — मुझे लगता है इसे वश में करना वायु को वश में करने जितना कठिन है।",
            english: "This mind is restless, turbulent, strong, obstinate — I think it as hard to master as the wind.",
            ref: "Chapter 6 · Verse 34",
            why: "Even Arjuna complained about focus. Your struggle with distraction is the ancient human condition — you're in famous company.",
            whyHi: "अर्जुन ने भी एकाग्रता की शिकायत की थी। ध्यान भटकने से तुम्हारी लड़ाई प्राचीन मानवीय स्थिति है — तुम महान संगत में हो।",
            action: "Set a 25-minute timer and work with full permission to be imperfect.",
            actionHi: "25-मिनट का टाइमर लगाओ और पूरी छूट के साथ काम करो कि अधूरा हो सकता है।"),
        GitaVerse(
            sanskrit: "यतेन्द्रियमनोबुद्धिर्मुनिर्मोक्षपरायणः।\nविगतेच्छाभयक्रोधो यः सदा मुक्त एव सः॥",
            hindi: "जिसकी इन्द्रियाँ, मन और बुद्धि वश में हैं, जो मोक्षपरायण मुनि है, जो कामना, भय और क्रोध से रहित है — वह सदा मुक्त है।",
            english: "With senses, mind and intellect controlled, free from desire, fear and anger — such one is ever free.",
            ref: "Chapter 5 · Verse 28",
            why: "True focus is freedom: nothing pulling, nothing pushing. The disciplined mind doesn't concentrate harder — it wants less.",
            whyHi: "सच्ची एकाग्रता मुक्ति है: कुछ खींचता नहीं, कुछ धकेलता नहीं। संयमी मन अधिक ज़ोर लगाकर नहीं, कम चाहकर एकाग्र होता है।",
            action: "Remove one want from today (a purchase, a scroll, a comparison) and feel the space.",
            actionHi: "आज एक चाह हटाओ (एक खरीद, एक स्क्रॉल, एक तुलना) और उस खालीपन को महसूस करो।"),
    ],
    "Lonely": [
        GitaVerse(
            sanskrit: "सर्वभूतस्थमात्मानं सर्वभूतानि चात्मनि।\nईक्षते योगयुक्तात्मा सर्वत्र समदर्शनः॥",
            hindi: "योगयुक्त आत्मा सब भूतों में आत्मा को और आत्मा में सब भूतों को देखता है — सब में सम दृष्टि रखता है।",
            english: "With mind united in Yoga, one sees the Self in all beings and all beings in the Self — the same everywhere.",
            ref: "Chapter 6 · Verse 29",
            why: "Connection is a way of seeing, not a number of contacts. See deeply and company is everywhere.",
            whyHi: "संबंध देखने का तरीका है, संपर्कों की संख्या नहीं। गहराई से देखो तो संगत हर जगह है।",
            action: "Once today, look at someone and silently acknowledge: the same life lives in them.",
            actionHi: "आज एक बार किसी को देखो और मन में मानो: वही जीवन उनमें भी बसता है।"),
        GitaVerse(
            sanskrit: "समं सर्वेषु भूतेषु तिष्ठन्तं परमेश्वरम्।\nविनश्यत्स्वविनश्यन्तं यः पश्यति स पश्यति॥",
            hindi: "जो सब प्राणियों में समान रूप से स्थित परमेश्वर को, नष्ट होते हुए भी अनष्ट को देखता है — वही सचमुच देखता है।",
            english: "He who sees the supreme Lord dwelling equally in all beings, imperishable amid the perishing — he truly sees.",
            ref: "Chapter 13 · Verse 28",
            why: "Loneliness shrinks when you see the same divine spark in everyone — you were never separate, only looking away.",
            whyHi: "अकेलापन तब घटता है जब तुम सबमें एक जैसी दिव्य ज्योति देखते हो — तुम कभी अलग नहीं थे।",
            action: "On your next walk, silently wish well each person you pass — same light, same journey.",
            actionHi: "अगली सैर में गुज़रते हर व्यक्ति को चुपचाप शुभकामना दो — वही प्रकाश, वही यात्रा।"),
        GitaVerse(
            sanskrit: "अहमात्मा गुडाकेश सर्वभूताशयस्थितः।\nअहमादिश्च मध्यं च भूतानामन्त एव च॥",
            hindi: "हे गुडाकेश! मैं सब प्राणियों के हृदय में स्थित आत्मा हूं; मैं भूतों का आदि, मध्य और अंत हूं।",
            english: "I am the Self, seated in the hearts of all beings. I am the beginning, the middle, and the end of all that lives.",
            ref: "Chapter 10 · Verse 20",
            why: "Feeling unseen? The Divine sits in every heart — including yours. You share company with everyone, always.",
            whyHi: "अनदेखा महसूस हो रहा है? ईश्वर हर हृदय में विराजमान है, तुम्हारे में भी। तुम सदा सबकी संगत में हो।",
            action: "Text one person today — a single 'thought of you' message. Connection grows by one small touch.",
            actionHi: "आज किसी एक को मैसेज करो — बस 'तुम्हारी याद आई'।"),
        GitaVerse(
            sanskrit: "समोऽहं सर्वभूतेषु न मे द्वेष्योऽस्ति न प्रियः।\nये भजन्ति तु मां भक्त्या मयि ते तेषु चाप्यहम्॥",
            hindi: "मैं सभी प्राणियों में समान हूं — कोई मुझे प्रिय नहीं, कोई घृणित नहीं। परंतु भक्ति से मेरी भजना करने वाले मुझमें हैं और मैं उनमें हूं।",
            english: "I am the same to all beings; none is hateful or dear to Me. But those who worship Me with devotion are in Me, and I am in them.",
            ref: "Chapter 9 · Verse 29",
            why: "You are never outside the circle of care. Devotion — even one honest breath of it — instantly reconnects you to something vast.",
            whyHi: "तुम कभी स्नेह के घेरे से बाहर नहीं। भक्ति — चाहे एक ईमानदार श्वास ही सही — तुरंत तुम्हें विशाल से जोड़ देती है।",
            action: "Whisper one line of gratitude tonight — 'Thank you for staying with me' — and notice the warmth.",
            actionHi: "आज रात एक कृतज्ञता की पंक्ति बुदबुदाओ — 'मेरे साथ रहने के लिए धन्यवाद'।"),
    ],


    "Hopeful": [
        GitaVerse(
            sanskrit: "परित्राणाय साधूनां विनाशाय च दुष्कृताम्।\nधर्मसंस्थापनार्थाय सम्भवामि युगे युगे॥",
            hindi: "साधुओं के उद्धार के लिए, दुष्कर्मियों के विनाश के लिए, और धर्म की स्थापना के लिए मैं युग-युग में प्रकट होता हूँ।",
            english: "To protect the good, to destroy the wicked, and to establish righteousness — I appear age after age.",
            ref: "Chapter 4 · Verse 8",
            why: "Hope's anchor: restoration is not a one-time event. What bends toward goodness keeps returning, age after age.",
            whyHi: "आशा का आधार: संतुलन एक बार की घटना नहीं। जो अच्छाई की ओर झुकता है, वह युग-युग में लौटता है।",
            action: "Write down one time life 'showed up' for you late but right. Let that memory hold today's worry.",
            actionHi: "वह क्षण लिखो जब जीवन देर से आया पर सही आया। उसी स्मृति को आज की चिंता थामने दो।"),
        GitaVerse(
            sanskrit: "व्यवसायात्मिका बुद्धिरेकेह कुरुनन्दन।\nबहुशाखा ह्यनन्ताश्च बुद्धयोऽव्यवसायिनाम्॥",
            hindi: "हे कुरुनन्दन! यहाँ बुद्धि निश्चयात्मिका एक होती है, परंतु अनिश्चयियों की बुद्धियाँ अनेक शाखाओं वाली और अनंत हैं।",
            english: "Here, O Kurunandana, the resolute intellect is one — but the thoughts of the undecided branch out endlessly.",
            ref: "Chapter 2 · Verse 41",
            why: "Hope is focus. The heart that keeps one direction doesn't scatter into endless 'what ifs' — that's the whole secret.",
            whyHi: "आशा एकाग्रता है। एक दिशा वाला हृदय अनंत 'अगर-मगर' में नहीं बिखरता — यही पूरा रहस्य है।",
            action: "Choose the one next action that matters most today — and let every other 'maybe' wait until tomorrow.",
            actionHi: "आज का सबसे महत्वपूर्ण अगला कदम चुनो — बाकी सब 'शायद' कल के लिए रख दो।"),
        GitaVerse(
            sanskrit: "सर्वभूतहिते रताः।\nसिद्धिमभ्येति परां शुद्धाः",
            hindi: "सब प्राणियों के हित में रत होकर शुद्ध हृदय वाले परम सिद्धि को प्राप्त होते हैं।",
            english: "Devoted to the welfare of all beings, the pure-hearted attain the supreme goal.",
            ref: "Chapter 12 · Verse 4",
            why: "Hope grows when it points outward: caring for others lifts your own horizon higher than worry ever can.",
            whyHi: "जब आशा बाहर की ओर देखती है तब बढ़ती है: दूसरों की सेवा अपना दृष्टिकोण चिंता से ऊपर उठा देती है।",
            action: "Do one helpful act for someone who can't repay you — hope returns doubled to the giver.",
            actionHi: "किसी ऐसे के लिए मदद करो जो बदले में कुछ न दे सके — आशा देने वाले के पास दोगुनी लौटती है।"),
        GitaVerse(
            sanskrit: "बुद्धियुक्तो जहातीह उभे सुकृतदुष्कृते।\nतस्माद्योगाय युज्यस्व योगः कर्मसु कौशलम्॥",
            hindi: "बुद्धि से युक्त होकर तुम सुकर्म और दुष्कर्म दोनों से मुक्त हो जाते हो; इसलिए योग के लिए यत्न करो — कर्म में कुशलता ही योग है।",
            english: "Yoked to wisdom, one sheds both good and ill here. Strive therefore for Yoga — skill in action is Yoga.",
            ref: "Chapter 2 · Verse 50",
            why: "Hope isn't waiting for better days — it's getting quietly better at your days. Skill itself is sacred.",
            whyHi: "आशा बेहतर दिनों की राह देखना नहीं — अपने दिनों में चुपचाप बेहतर होते जाना है। कुशलता स्वयं पवित्र है।",
            action: "Pick one skill to practice 15 minutes today — small, daily, hopeful. Excellence is a series of small wins.",
            actionHi: "एक कौशल चुनो जिसे आज 15 मिनट अभ्यास करो — छोटा, नित्य, आशावादी।"),
    ],


    "Overwhelmed": [
        GitaVerse(
            sanskrit: "इन्द्रियाणां हि चरतां यन्मनोऽनुविधीयते।\nतदस्य हरति प्रज्ञां वायुर्नावमिवाम्भसि॥",
            hindi: "जिन इन्द्रियों के भीतर मन अनुसरण करता है, वे उसकी बुद्धि हर लेती हैं — जैसे तूफान में नाव को हवा बहा ले जाती है।",
            english: "The mind that follows the wandering senses carries away one's wisdom — as wind sweeps a boat off the stormy waters.",
            ref: "Chapter 2 · Verse 67",
            why: "Overwhelm feels like being blown sideways. The verse names it exactly — and implies the remedy: anchor the mind first.",
            whyHi: "अभिभूतता वैसे ही लगती है जैसे तूफान में नाव बह जाए। पहले मन को लंगर दो — बाकी बाद में।",
            action: "Before reacting to the next demand, take one full breath and ask: 'What actually matters here?'",
            actionHi: "अगली माँग से पहले एक पूरी श्वास लो और पूछो: 'यहाँ वास्तव में क्या महत्वपूर्ण है?'"),
        GitaVerse(
            sanskrit: "आपूर्यमाणमचलप्रतिष्ठं समुद्रमापः प्रविशन्ति यद्वत्।\nतद्वत्कामा यं प्रविशन्ति सर्वे स शान्तिमाप्नोति न कामकामी॥",
            hindi: "जैसे नदियाँ अटल समुद्र में मिलती रहती हैं, पर समुद्र भरता नहीं — वैसे ही जिसके पास सब इच्छाएँ आती हैं और वह स्थिर रहता है, उसे ही शांति मिलती है।",
            english: "As rivers flow into the unmoved ocean, so do all desires enter the one who holds steady — that one attains peace, not the chaser of desires.",
            ref: "Chapter 2 · Verse 70",
            why: "Overwhelm is demands pouring in like rivers. You cannot stop the rivers — but you can be the ocean: vast, steady, unmoved.",
            whyHi: "अभिभूतता नदियों जैसी बहती माँगें हैं। नदियाँ रोकी नहीं जातीं — पर तुम समुद्र बन सकते हो।",
            action: "Let today's requests settle in you like rivers in an ocean — receive, don't chase. Revisit only one.",
            actionHi: "आज की माँगें समुद्र की तरह स्वीकारो — पाओ, भागो मत। सिर्फ एक पर लौटो।"),
        GitaVerse(
            sanskrit: "समः शत्रौ च मित्रे च तथा मानापमानयोः।\nशीतोष्णसुखदुःखेषु समः सङ्गविवर्जितः॥",
            hindi: "शत्रु और मित्र में सम, मान और अपमान में सम, शीत-ऊष्ण और सुख-दुःख में सम, आसक्ति से रहित।",
            english: "Equal to friend and foe, in honor and dishonor, in cold and heat, in pleasure and pain — free from attachment.",
            ref: "Chapter 12 · Verse 18",
            why: "The Gita's exact answer to overwhelm: evenness. Not fewer tasks — a steadier base under whatever comes.",
            whyHi: "अभिभूतता का गीता-उत्तर: समत्व। काम कम नहीं — नीचे का आधार स्थिर करो।",
            action: "Write your task list, then mark each: 'must be perfect' or 'must be done.' Only one item gets 'perfect.'",
            actionHi: "कामों की सूची बनाओ और हर एक पर लिखो: 'सही होना ज़रूरी' या 'हो जाना ज़रूरी'।"),
        GitaVerse(
            sanskrit: "बन्धुरात्मात्मनस्तस्य येनात्मैवात्मना जितः।\nअनात्मनस्तु शत्रुत्वे वर्तेतात्मैव शत्रुवत्॥",
            hindi: "जिसने आत्मा को आत्मा द्वारा जीत लिया है, उसके लिए आत्मा ही मित्र है; परंतु जिसने नहीं जीता, उसके लिए आत्मा ही शत्रु जैसी है।",
            english: "For one who has conquered the self by the self, the self is a friend; but for one who has not, the self acts as an enemy.",
            ref: "Chapter 6 · Verse 6",
            why: "The self is your ally when trained, your saboteur when not. Small daily practice makes it a friend.",
            whyHi: "प्रशिक्षित मन सहयोगी है, बिना अभ्यास के शत्रु। छोटा नित्य अभ्यास उसे मित्र बनाता है।",
            action: "Pick one tiny practice (3 breaths, one page, one walk) and keep it 7 days — train the ally.",
            actionHi: "एक छोटा अभ्यास चुनो (3 श्वास, एक पन्ना, एक सैर) और 7 दिन रखो — मित्र को प्रशिक्षित करो।"),
    ],


    "Excited": [
        GitaVerse(
            sanskrit: "नियतं कुरु कर्म त्वं कर्म ज्यायो ह्यकर्मणः।\nशरीरयात्रापि च ते न प्रसिद्ध्येदकर्मणः॥",
            hindi: "तुम नियत कर्म करो, क्योंकि कर्म अकर्म से श्रेष्ठ है; बिना कर्म के तुम्हारे शरीर का निर्वाह भी नहीं हो सकता।",
            english: "Perform your appointed work — action is superior to inaction. Even the journey of your body fails without action.",
            ref: "Chapter 3 · Verse 8",
            why: "Your energy is a gift with a direction: into the work in front of you. Enthusiasm becomes excellence through doing.",
            whyHi: "तुम्हारी ऊर्जा एक दिशा वाला उपहार है: सामने के काम में। जोश कर्म से ही उत्कृष्टता बनता है।",
            action: "Pour today's excitement into one concrete start — the first page, the first call, the first kilometer.",
            actionHi: "आज का उत्साह एक ठोस शुरुआत में उड़ेलो — पहला पन्ना, पहला कॉल, पहला किलोमीटर।"),
        GitaVerse(
            sanskrit: "कर्मणैव हि संसिद्धिमास्थिता जनकादयः।\nलोकसंग्रहमेवापि संपश्यन्कर्तुमर्हसि॥",
            hindi: "कर्म द्वारा ही जनक आदि महापुरुष सिद्धि को प्राप्त हुए थे; लोक-संग्रह के विचार से भी तुम्हें कर्म करना योग्य है।",
            english: "Through action alone, Janaka and others attained perfection — act too, with an eye to the welfare of the world.",
            ref: "Chapter 3 · Verse 20",
            why: "Excitement finds meaning when it serves. Your enthusiasm can light someone else's day — enthusiasm given doubles.",
            whyHi: "कर्म से ही जनक जैसे राजर्षि सिद्ध हुए। तुम्हारा उत्साह दूसरों के दिन को रोशन कर सकता है।",
            action: "Channel your high energy toward one helpful act — teach, build, share.",
            actionHi: "अपनी ऊंची ऊर्जा किसी उपकारी काम में लगाओ — सिखाओ, बनाओ, साझा करो।"),
        GitaVerse(
            sanskrit: "यद्यदाचरति श्रेष्ठस्तत्तदेवेतरो जनः।\nस यत्प्रमाणं कुरुते लोकस्तदनुवर्तते॥",
            hindi: "जो महापुरुष आचरण करता है, वही अन्य लोग भी करते हैं; जिसे वह आधार बनाता है, संसार उसी का अनुसरण करता है।",
            english: "Whatever the best one does, that also others do. The world follows the standard they set.",
            ref: "Chapter 3 · Verse 21",
            why: "Your fired-up energy is contagious — use it. When you move boldly, you quietly give others permission to move too.",
            whyHi: "तुम्हारा उत्साह संक्रामक है — इसे काम में लगाओ। तुम बोल्ड चलो तो दूसरों को भी चलने की अनुमति मिल जाती है।",
            action: "Do the bold thing visibly today — someone watching needs to see it's possible.",
            actionHi: "आज बोल्ड काम सबके सामने करो — कोई देख रहा है जिसे यह दिखाना ज़रूरी है।"),
        GitaVerse(
            sanskrit: "नैव किञ्चित्करोमीति युक्तो मन्येत तत्त्ववित्।\nपश्यन् शृण्वन्स्पृशन् जिघ्रन्नश्नन्गच्छन्स्वपन् श्वसन्॥",
            hindi: "ज्ञानी योगी ऐसा मानता है — 'मैं कुछ भी करता नहीं हूँ'; देखते, सुनते, छूते, सूँघते, खाते, चलते, सोते, सांस लेते हुए भी।",
            english: "The knower of truth, even while seeing, hearing, touching, smelling, eating, moving, sleeping, breathing — thinks 'I do nothing at all.'",
            ref: "Chapter 5 · Verse 8",
            why: "Full effort with a light grip on credit — that's the excited heart's freedom. Give everything; hold nothing.",
            whyHi: "पूरा प्रयास, श्रेय की हल्की पकड़ — यही उत्साही हृदय की मुक्ति है। सब दो; कुछ न थामो।",
            action: "Do your best work today and tell no one. Enjoy the freedom of effort without an audience.",
            actionHi: "आज अपना सर्वश्रेष्ठ काम करो पर किसी को न बताओ।"),
    ],

]

// MARK: - Ordered verse list (identical in app + widget)
let allGitaVerses: [GitaVerse] = gitaVersesByMood.values.flatMap { $0 }
    .sorted { a, b in
        if a.ref != b.ref { return a.ref < b.ref }
        return a.english < b.english
    }

/// Namespace for verse cycling (swipe navigation) + daily verse + search
enum GitaVerses {

    /// Cycle to a neighboring verse (swipe left = next, right = previous)
    static func verse(after v: GitaVerse, offset: Int) -> GitaVerse {
        guard !allGitaVerses.isEmpty else { return v }
        guard let i = allGitaVerses.firstIndex(where: { $0.ref == v.ref && $0.sanskrit == v.sanskrit }) else {
            return allGitaVerses[0]
        }
        let j = (i + offset + allGitaVerses.count * 2) % allGitaVerses.count
        return allGitaVerses[j]
    }

    /// Search by keyword across reference + all translations (case-insensitive)
    static func search(_ query: String) -> [GitaVerse] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        return allGitaVerses.filter { v in
            v.ref.lowercased().contains(q)
                || v.english.lowercased().contains(q)
                || v.hindi.contains(q)
                || v.sanskrit.contains(q)
        }
    }
}

// MARK: - Deterministic verse of the day (identical in app + widget)
func verseOfTheDay(_ now: Date = Date()) -> GitaVerse {
    let day = Calendar.current.ordinality(of: .day, in: .year, for: now) ?? 0
    return allGitaVerses[day % allGitaVerses.count]
}
