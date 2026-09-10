import SwiftUI
import CoreMotion

// MARK: - Real Bhagavad Gita verses (authentic shlokas with references)
struct GitaVerse {
    let sanskrit: String
    let hindi: String
    let english: String
    let ref: String
}

let gitaVersesByMood: [String: [GitaVerse]] = [
    "Sad": [
        GitaVerse(
            sanskrit: "मात्रास्पर्शास्तु कौन्तेय शीतोष्णसुखदुःखदाः।\nआगमापायिनोऽनित्यास्तांस्तितिक्षस्व भारत॥",
            hindi: "हे कुन्तीपुत्र! शीत-गर्मी, सुख-दुख — ये सब इन्द्रियों के स्पर्श हैं। ये आते-जाते रहते हैं, स्थायी नहीं हैं। इन्हें धैर्य से सहन करो।",
            english: "Heat and cold, pleasure and pain — they come, and they go. They are not permanent. Endure them with patience.",
            ref: "Chapter 2 · Verse 14"),
        GitaVerse(
            sanskrit: "प्रसादे सर्वदुःखानां हानिरस्योपजायते।\nप्रसन्नचेतसो ह्याशु बुद्धिः पर्यवतिष्ठते॥",
            hindi: "मन की प्रसन्नता से सभी दुखों का नाश हो जाता है, और प्रसन्नचित्त मनुष्य की बुद्धि शीघ्र ही पूर्णतः स्थिर हो जाती है।",
            english: "When the mind becomes calm and clear, all sorrow comes to an end.",
            ref: "Chapter 2 · Verse 65"),
        GitaVerse(
            sanskrit: "सर्वधर्मान्परित्यज्य मामेकं शरणं व्रज।\nअहं त्वां सर्वपापेभ्यो मोक्षयिष्यामि मा शुचः॥",
            hindi: "सब कुछ छोड़कर केवल मेरी शरण में आ जा। मैं तुझे सारे बोझ से मुक्त कर दूँगा — शोक मत कर।",
            english: "Come to Me alone. I will carry your burdens — do not grieve.",
            ref: "Chapter 18 · Verse 66")
    ],
    "Angry": [
        GitaVerse(
            sanskrit: "ध्यायतो विषयान्पुंसः सङ्गस्तेषूपजायते।\nसङ्गात्सञ्जायते कामः कामात्क्रोधोऽभिजायते॥",
            hindi: "जो मनुष्य विषयों का चिंतन करता है, उनसे आसक्ति होती है। आसक्ति से कामना उत्पन्न होती है, और कामना पूरी न होने पर क्रोध उत्पन्न होता है।",
            english: "Dwelling on things breeds attachment; attachment breeds desire; and unfulfilled desire gives birth to anger.",
            ref: "Chapter 2 · Verse 62"),
        GitaVerse(
            sanskrit: "क्रोधाद्भवति सम्मोहः सम्मोहात्स्मृतिविभ्रमः।\nस्मृतिभ्रंशाद् बुद्धिनाशो बुद्धिनाशात्प्रणश्यति॥",
            hindi: "क्रोध से मोह होता है, मोह से स्मृति भ्रमित होती है। स्मृति भ्रमित होने से बुद्धि का नाश होता है, और बुद्धि नष्ट होने पर मनुष्य गिर जाता है।",
            english: "From anger comes delusion; delusion confuses memory; confusion destroys wisdom — and when wisdom is lost, one falls.",
            ref: "Chapter 2 · Verse 63"),
        GitaVerse(
            sanskrit: "दुःखेष्वनुद्विग्नमनाः सुखेषु विगतस्पृहः।\nवीतरागभयक्रोधः स्थितधीर्मुनिरुच्यते॥",
            hindi: "जिसका मन दुखों में विचलित नहीं होता, सुखों से राग नहीं होता, और जो आसक्ति, भय और क्रोध से मुक्त है — वही स्थिरबुद्धि कहलाता है।",
            english: "Undisturbed in sorrow, free from craving, beyond attachment, fear and anger — that one is truly wise.",
            ref: "Chapter 2 · Verse 56")
    ],
    "Worried": [
        GitaVerse(
            sanskrit: "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥",
            hindi: "तेरा अधिकार केवल कर्म करने में है, उसके फल में कभी नहीं। इसलिए फल की चिंता छोड़ दो, और कर्म करते रहो।",
            english: "You have the right to act, but never to the fruits of your action. Release the worry about results — and keep doing your part.",
            ref: "Chapter 2 · Verse 47"),
        GitaVerse(
            sanskrit: "अनन्याश्चिन्तयन्तो मां ये जनाः पर्युपासते।\nतेषां नित्याभियुक्तानां योगक्षेमं वहाम्यहम्॥",
            hindi: "जो लोग निष्कपट भाव से मेरा चिंतन करते हैं, उनकी जो कुछ चाहिए वह मैं देता हूँ, और जो उनके पास है वह मैं सुरक्षित रखता हूँ।",
            english: "Those who remember Me with a true heart — I carry what they lack, and protect what they have.",
            ref: "Chapter 9 · Verse 22"),
        GitaVerse(
            sanskrit: "असंशयं महाबाहो मनो दुर्निग्रहं चलम्।\nअभ्यासेन तु कौन्तेय वैराग्येण च गृह्यते॥",
            hindi: "हे महाबाहो! मन निश्चय ही चंचल और वश में करने में कठिन है। परन्तु अभ्यास और वैराग्य से इसे वश में किया जा सकता है।",
            english: "The mind is restless and hard to master — but it can be tamed, through steady practice and letting go.",
            ref: "Chapter 6 · Verse 35")
    ],
    "Tired": [
        GitaVerse(
            sanskrit: "नेहाभिक्रमनाशोऽस्ति प्रत्यवायो न विद्यते।\nस्वल्पमप्यस्य धर्मस्य त्रायते महतो भयात्॥",
            hindi: "इस मार्ग में थोड़ा किया गया प्रयास भी व्यर्थ नहीं जाता, और इसका कोई बुरा फल नहीं होता। इसका थोड़ा-सा अभ्यास भी बड़े भय से बचा लेता है।",
            english: "On this path no effort is ever wasted, and no step backfires. Even a little practice protects you from great fear.",
            ref: "Chapter 2 · Verse 40"),
        GitaVerse(
            sanskrit: "नात्यश्नतस्तु योगोऽस्ति न चैकान्तमनश्नतः।\nन चातिस्वप्नशीलस्य जाग्रतो नैव चार्जुन॥",
            hindi: "हे अर्जुन! जो बहुत अधिक खाता है या बिल्कुल नहीं खाता, जो बहुत अधिक सोता है या बिल्कुल नहीं सोता — योग उसका नहीं होता। संतुलन ही रास्ता है।",
            english: "Not for one who eats too much or too little, nor one who sleeps too much or too little. Balance restores you.",
            ref: "Chapter 6 · Verse 16"),
        GitaVerse(
            sanskrit: "सर्वारम्भा हि दोषेण धूमेनाग्निरिवावृताः॥",
            hindi: "सभी कार्य किसी न किसी दोष से घिरे होते हैं, जैसे अग्नि को धुएँ से घिरा रहता है। इससे घबराए बिना काम करते रहो।",
            english: "Every action carries some imperfection, as fire is covered by smoke. Do not let that stop you — keep going.",
            ref: "Chapter 18 · Verse 48")
    ],
    "Lost": [
        GitaVerse(
            sanskrit: "श्रेयान्स्वधर्मो विगुणः परधर्मात्स्वनुष्ठितात्।\nस्वभावनियतं कर्म कुर्वन्नाप्नोति किल्प्यति॥",
            hindi: "अपना स्वभावजन्य कर्म (चाहे उसमें कमियाँ रहें) श्रेष्ठ है — दूसरे का उत्तम रूप से किया गया कर्म नहीं। अपने रास्ते पर चलने से कोई हानि नहीं।",
            english: "Better your own path walked imperfectly than another's path walked perfectly. On your own road, you never lose.",
            ref: "Chapter 18 · Verse 47"),
        GitaVerse(
            sanskrit: "देहिनोऽस्मिन्यथा देहे कौमारं यौवनं जरा।\nतथा देहान्तरप्राप्तिर्धीरस्तत्र न मुह्यति॥",
            hindi: "जैसे शरीर में बाल्यावस्था, युवावस्था और वृद्धावस्था आती है, वैसे ही आत्मा शरीर बदलती रहती है। धीर पुरुष इससे मोहित नहीं होता।",
            english: "As the body passes through childhood, youth and old age, so the soul moves on. The wise one is not confused by change.",
            ref: "Chapter 2 · Verse 13"),
        GitaVerse(
            sanskrit: "यदा यदा हि धर्मस्य ग्लानिर्भवति भारत।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥",
            hindi: "हे भारत! जब-जब धर्म की हानि और अधर्म की वृद्धि होती है, तब-तब मैं स्वयं प्रकट होता हूँ। सही समय आता है।",
            english: "Whenever right seems to fade and darkness rises, I manifest Myself. Order always returns.",
            ref: "Chapter 4 · Verse 7")
    ],
    "Peaceful": [
        GitaVerse(
            sanskrit: "विहाय कामान्यः सर्वान्पुमांश्चरति निःस्पृहः।\nनिर्ममो निरहङ्कारः स शान्तिमधिगच्छति॥",
            hindi: "जो पुरुष सब कामनाओं को छोड़कर निःस्पृह होकर, ममता और अहंकार से रहित होकर विचरता है, वही परम शांति को प्राप्त होता है।",
            english: "One who moves through life free of craving, possessiveness and ego — that one alone attains peace.",
            ref: "Chapter 2 · Verse 71"),
        GitaVerse(
            sanskrit: "यथा दीपो निवातस्थो नेङ्गते सोपमा स्मृता।\nयोगिनो यतचित्तस्य युञ्जतो योगमात्मनः॥",
            hindi: "जैसे बिना हवा वाले स्थान में जलता दीपक नहीं हिलता, वैसे ही जिस योगी का मन वश में है, वह आत्मा में स्थिर रहता है।",
            english: "As a lamp in a windless place does not flicker — so is the one whose mind is still and resting within.",
            ref: "Chapter 6 · Verse 19"),
        GitaVerse(
            sanskrit: "यस्मान्नोद्विजते लोको लोकान्नोद्विजते च यः।\nहर्षामर्षभयोद्वेगैर्मुक्तो यः स च मे प्रियः॥",
            hindi: "जिससे कोई व्यक्ति परेशान नहीं होता, और जो किसी से परेशान नहीं होता — जो हर्ष, क्रोध, भय और बेचैनी से मुक्त है, वह मुझे प्रिय है।",
            english: "One who troubles no one and is troubled by no one — free from excitement, anger, fear and anxiety — is dear to Me.",
            ref: "Chapter 12 · Verse 15")
    ],
    "Grateful": [
        GitaVerse(
            sanskrit: "पत्रं पुष्पं फलं तोयं यो मे भक्त्या प्रयच्छति।\nतदहं भक्त्युपहृतमश्नामि प्रयतात्मनः॥",
            hindi: "जो भक्त प्रेम से मुझे एक पत्ता, फूल, फल या पानी अर्पित करता है, मैं उस प्रेम से अर्पित वस्तु को स्वीकार करता हूँ।",
            english: "If someone offers Me with love a leaf, a flower, a fruit, or water — I accept it.",
            ref: "Chapter 9 · Verse 26"),
        GitaVerse(
            sanskrit: "यत्करोषि यदश्नासि यज्जुहोषि ददासि यत्।\nयत्तपस्यसि कौन्तेय तत्कुरुष्व मदर्पणम्॥",
            hindi: "हे कुन्तीपुत्र! जो कुछ तू करता है, खाता है, अर्पित करता है, देता है या तप करता है — वह सब मुझे अर्पित करके कर। सब कुछ एक वरदान है।",
            english: "Whatever you do, whatever you eat, whatever you give — do it all as an offering. Everything is a gift.",
            ref: "Chapter 9 · Verse 27"),
        GitaVerse(
            sanskrit: "श्रद्धावाँल्लभते ज्ञानं तत्परः संयतेन्द्रियः।\nज्ञानं लब्ध्वा परां शान्तिमचिरेणाधिगच्छति॥",
            hindi: "श्रद्धावान् और इन्द्रियों को वश में करने वाला मनुष्य ज्ञान प्राप्त करता है, और ज्ञान पाकर शीघ्र ही परम शांति को प्राप्त कर लेता है।",
            english: "One with faith and a disciplined mind gains true knowledge — and quickly attains supreme peace.",
            ref: "Chapter 4 · Verse 39")
    ],
    "Focus": [
        GitaVerse(
            sanskrit: "योगस्थः कुरु कर्माणि सिद्ध्यसिद्ध्योः समो भूत्वा।\nसमत्वं योग उच्यते॥",
            hindi: "जो व्यक्ति योग में स्थिर होकर, सफलता और असफलता में समान रहकर काम करता है — समत्व को ही योग कहते हैं।",
            english: "Act with a steady mind, equal in success and failure — this evenness is itself Yoga.",
            ref: "Chapter 2 · Verse 48"),
        GitaVerse(
            sanskrit: "यतो यतो निश्चरति मनश्चञ्चलमस्थिरम्।\nततस्ततो नियम्यैतदात्मन्येव वशं नयेत्॥",
            hindi: "जहाँ-जहाँ से चंचल और अस्थिर मन भटकता है, वहाँ से इसे धीरे से रोककर वापस लाओ और आत्मा में ही स्थिर कर दो।",
            english: "Whenever the restless mind wanders away, gently bring it back — again and again — and rest it within.",
            ref: "Chapter 6 · Verse 26"),
        GitaVerse(
            sanskrit: "श्रुतिविप्रतिपन्ना ते यदा स्थास्यति निश्चला।\nसमाधावचला बुद्धिस्तदा योगमवाप्स्यसि॥",
            hindi: "जब तेरी बुद्धि, शास्त्रों के विभिन्न वचनों से भ्रमित होकर नहीं, बल्कि निश्चल और समाधि में अचल हो जाएगी — तब तू योग प्राप्त कर लेगा।",
            english: "When your mind, no longer pulled by endless opinions, stands firm and unmoving — you will reach true focus.",
            ref: "Chapter 2 · Verse 53")
    ]
]

// MARK: - Device-motion parallax
// The wallpaper (and card) drift a few points in the direction the phone tilts.
@MainActor
final class ParallaxMotion: ObservableObject {
    static let shared = ParallaxMotion()
    @Published var offset: CGSize = .zero

    private let manager = CMMotionManager()
    private let maxShift: CGFloat = 7 // points — subtle, never dizzy

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            Task { @MainActor [weak self] in
                guard let self, let motion else { return }
                let roll = CGFloat(min(max(motion.attitude.roll, -0.5), 0.5))
                let pitch = CGFloat(min(max(motion.attitude.pitch, -0.5), 0.5))
                self.offset = CGSize(width: -roll / 0.5 * self.maxShift,
                                     height: pitch / 0.5 * self.maxShift)
            }
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        offset = .zero
    }
}

// MARK: - Screen 2: Verse Detail (100% of the screen — wallpaper edge-to-edge)
struct VerseView: View {
    let mood: MoodItem
    let onBack: () -> Void

    private var verses: [GitaVerse] {
        gitaVersesByMood[mood.titleEn] ?? gitaVersesByMood["Focus"]!
    }

    @State private var verseIndex = 0
    @ObservedObject private var parallax = ParallaxMotion.shared

    var body: some View {
        let verse = verses[verseIndex]

        VStack(spacing: 0) {
            // Top bar: back + mood tag (inside safe area)
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.adaptiveCard.opacity(0.7)))
                        .contentShape(Circle())
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel("Back to moods")

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(mood.titleEn)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    Text(mood.titleHi)
                        .font(.system(size: 10))
                        .foregroundColor(.adaptiveSecondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)

            Spacer()

            // The glowing card with the real shloka
            VStack(spacing: 14) {
                Text("BHAGAVAD GITA")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.0)
                    .foregroundColor(.adaptiveGold)

                Text(verse.ref)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.adaptiveSecondary)

                Text(verse.sanskrit)
                    .font(.system(size: 17, weight: .regular))
                    .multilineTextAlignment(.center)
                    .lineSpacing(9)
                    .foregroundColor(.adaptiveText)
                    .padding(.horizontal, 2)

                Image("IconLotus")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundColor(.adaptiveGold.opacity(0.85))
                    .padding(.vertical, 2)

                Text(verse.hindi)
                    .font(.system(size: 13))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .foregroundColor(.adaptiveText.opacity(0.78))

                Text(verse.english)
                    .font(.custom("Georgia", size: 13).italic())
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .foregroundColor(.adaptiveSecondary)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 28)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.adaptiveCard.opacity(0.94))
                    .shadow(color: Color.adaptiveGold.opacity(0.20), radius: 22, x: 0, y: 10)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1)
            )
            .padding(.horizontal, 26)
            .offset(x: parallax.offset.width * 0.4, y: parallax.offset.height * 0.4)
            .id(verseIndex)
            .transition(.opacity.combined(with: .offset(y: 10)))

            Spacer()

            // Next button
            Button(action: nextVerse) {
                HStack(spacing: 8) {
                    Text("Next")
                        .font(.system(size: 15, weight: .medium))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                .frame(width: 140, height: 44)
                .background(
                    Capsule().fill(Color.adaptiveGold)
                        .shadow(color: Color.adaptiveGold.opacity(0.35), radius: 10, x: 0, y: 4)
                )
            }
            .buttonStyle(SmoothPressStyle())
            .padding(.bottom, 90)
        }
        // Wallpaper owns the FULL frame — ignoresSafeArea inside .background
        // bleeds under the status bar AND home indicator, so no cream/river
        // strip can ever peek through at any edge.
        .background(
            GeometryReader { geo in
                Image("VerseBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .offset(x: parallax.offset.width, y: parallax.offset.height)
                    .scaleEffect(1.12) // headroom so parallax never reveals edges
            }
            .ignoresSafeArea()
        )
        .onAppear { parallax.start() }
        .onDisappear { parallax.stop() }
    }

    private func nextVerse() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            verseIndex = (verseIndex + 1) % verses.count
        }
    }
}
