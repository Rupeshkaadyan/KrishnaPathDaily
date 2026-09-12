import Foundation
import SwiftUI

struct Mood: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let subtitle: String
    let tint: Color
    let sfSymbol: String
    let iconLetter: String
}

struct Verse: Identifiable, Hashable {
    let id = UUID()
    let hindi: String
    let english: String
    let reference: String
}

struct Palette {
    static let backgroundWarmCream = Color(red: 0.969, green: 0.957, blue: 0.933)
    static let primaryText = Color(red: 0.173, green: 0.157, blue: 0.145)
    static let secondaryText = Color(red: 0.549, green: 0.510, blue: 0.478)
    static let accentGold = Color(red: 0.773, green: 0.627, blue: 0.349)
    static let cardFill = Color.white.opacity(0.6)

    static let sad = Color(red: 0.910, green: 0.945, blue: 0.961)
    static let angry = Color(red: 0.984, green: 0.922, blue: 0.910)
    static let worried = Color(red: 0.941, green: 0.925, blue: 0.957)
    static let tired = Color(red: 0.980, green: 0.957, blue: 0.910)
    static let lost = Color(red: 0.937, green: 0.937, blue: 0.937)
    static let peaceful = Color(red: 0.918, green: 0.953, blue: 0.925)
    static let grateful = Color(red: 0.980, green: 0.953, blue: 0.882)
    static let focus = Color(red: 0.902, green: 0.949, blue: 0.941)
}

struct ContentData {
    static let moods: [Mood] = [
        Mood(name: "Sad", subtitle: "उदास", tint: Palette.sad, sfSymbol: "drop.fill", iconLetter: "💧"),
        Mood(name: "Angry", subtitle: "गुस्सा", tint: Palette.angry, sfSymbol: "flame.fill", iconLetter: "🔥"),
        Mood(name: "Worried", subtitle: "चिंतित", tint: Palette.worried, sfSymbol: "cloud.fill", iconLetter: "☁️"),
        Mood(name: "Tired", subtitle: "थका", tint: Palette.tired, sfSymbol: "moon.zzz.fill", iconLetter: "🌙"),
        Mood(name: "Lost", subtitle: "खोया", tint: Palette.lost, sfSymbol: "compass.drawing", iconLetter: "🧭"),
        Mood(name: "Peaceful", subtitle: "शांत", tint: Palette.peaceful, sfSymbol: "leaf.fill", iconLetter: "🪷"),
        Mood(name: "Grateful", subtitle: "कृतज्ञ", tint: Palette.grateful, sfSymbol: "sun.max.fill", iconLetter: "☀️"),
        Mood(name: "Focus", subtitle: "एकाग्र", tint: Palette.focus, sfSymbol: "sprout.fill", iconLetter: "🌱")
    ]

    static let verses: [Mood: [Verse]] = [
        mood(named: "Sad"): [
            Verse(hindi: "जब मन उदास हो, तो ईश्वर को याद करो। उनकी कृपा से मन फिर से प्रफुल्लित होता है।", english: "When the mind feels sad, remember God. His grace brings the heart back to life.", reference: "Daily Reflection"),
            Verse(hindi: "दुख में भी वही शक्ति देते हैं जो हमें थके हुए नहीं छोड़ते।", english: "Even in sorrow, God gives strength that does not let us stay broken.", reference: "Daily Reflection"),
            Verse(hindi: "उदासी अस्थायी है, पर ईश्वर का प्यार हमेशा के लिए रहता है।", english: "Sadness is temporary, but God’s love stays forever.", reference: "Daily Reflection")
        ],
        mood(named: "Angry"): [
            Verse(hindi: "क्रोध मन को अन्धा कर देता है। शांत होकर देखो, तब सही रास्ता दिखता है।", english: "Anger blinds the mind. Calm down, and the right path becomes clear.", reference: "Daily Reflection"),
            Verse(hindi: "क्रोध में यह सोच मत कि तुम्हें न्याय मिलना चाहिए। पहले खुद को शांत करो।", english: "In anger, do not keep thinking about what is fair. First become calm.", reference: "Daily Reflection"),
            Verse(hindi: "जो लोग मजबूत हैं, वे क्रोध को दबाते नहीं, पर उस पर काबू पाते हैं।", english: "The strong do not suppress anger carelessly, but they master it.", reference: "Daily Reflection")
        ],
        mood(named: "Worried"): [
            Verse(hindi: "चिंता भविष्य नहीं बदल सकती, पर शांत मन सही कदम बढ़ा सकता है।", english: "Worry cannot change the future, but a calm mind can take the right step.", reference: "Daily Reflection"),
            Verse(hindi: "जो तुम्हारे कर्तव्य की अवधारणा रखते हैं, उन्हें छोड़कर चिंता मत करो।", english: "Let go of worry about results; focus on what is yours to do.", reference: "Daily Reflection"),
            Verse(hindi: "ईश्वर पर भरोसा रखने से मन हल्का होता है।", english: "Trust in God lightens the mind.", reference: "Daily Reflection")
        ],
        mood(named: "Tired"): [
            Verse(hindi: "थकान सिर्फ शारीरिक नहीं होती। कभी-कभी मन भी आराम चाहता है।", english: "Tiredness is not always physical. Sometimes the mind also needs rest.", reference: "Daily Reflection"),
            Verse(hindi: "रुककर एक गहरी साँस लो। थोड़ी शांति से रास्ता फिर से स्पष्ट होता है।", english: "Pause and take one deep breath. A little peace makes the path clear again.", reference: "Daily Reflection"),
            Verse(hindi: "थके हुए मन को सबसे पहले छोटी उम्मीद चाहिए, बड़ी सलाह नहीं।", english: "A tired mind first needs a small hope, not big advice.", reference: "Daily Reflection")
        ],
        mood(named: "Lost"): [
            Verse(hindi: "रास्ता खो सकते हो, पर असली दिशा तुम्हारे अंदर होती है।", english: "You may lose the road, but the true direction is within you.", reference: "Daily Reflection"),
            Verse(hindi: "जो दिखाई नहीं दे, तब भी वह तुम्हारे साथ होता है।", english: "Even when guidance is not visible, God is still with you.", reference: "Daily Reflection"),
            Verse(hindi: "होशियारी यह नहीं कि हमेशा आगे दिखे, बल्कि यह कि अपना उद्देश्य भूल न जाएँ।", english: "Wisdom is not always seeing ahead; it is not forgetting your purpose.", reference: "Daily Reflection")
        ],
        mood(named: "Peaceful"): [
            Verse(hindi: "शांति मिलने पर उसे चुपचाप महसूस करो। शब्दों की जरूरत नहीं।", english: "When peace comes, feel it quietly. Words are not needed.", reference: "Daily Reflection"),
            Verse(hindi: "शांत मन ही सही चीज़ों को पहचानता है।", english: "Only a calm mind recognizes what is right.", reference: "Daily Reflection"),
            Verse(hindi: "शांति कोई शोर नहीं, एक गहरी शांत स्थिति है।", english: "Peace is not noise; it is a deep, quiet stillness.", reference: "Daily Reflection")
        ],
        mood(named: "Grateful"): [
            Verse(hindi: "कृतज्ञता मन को हल्का बनाती है और दिल को धन्य बनाती है।", english: "Gratitude lightens the mind and makes the heart thankful.", reference: "Daily Reflection"),
            Verse(hindi: "जो तुम्हारे पास है, उसे जीना सीखो। यही सबसे बड़ा आशीर्वाद है।", english: "Learn to live with what you have. That itself is a great blessing.", reference: "Daily Reflection"),
            Verse(hindi: "छोटी चीज़ों के लिए धन्यवाद कहना मन को मीठा बनाता है।", english: "Saying thank you for small things makes the heart sweeter.", reference: "Daily Reflection")
        ],
        mood(named: "Focus"): [
            Verse(hindi: "ध्यान वही रहता है, जिस पर हम बार-बार वापस जाते हैं।", english: "Attention stays with what we keep returning to.", reference: "Daily Reflection"),
            Verse(hindi: "एक काम, एक समय। मन को बिखरने से बचाओ।", english: "One task, one moment. Avoid scattering the mind.", reference: "Daily Reflection"),
            Verse(hindi: "शांति के साथ काम करो। जल्दबाजी से बेहतरी नहीं, स्पष्टता मिलती है।", english: "Work with calm. Speed does not bring better results; clarity does.", reference: "Daily Reflection")
        ]
    ]

    static func mood(named name: String) -> Mood {
        moods.first(where: { $0.name == name }) ?? moods[0]
    }

    static func randomVerse(for mood: Mood) -> Verse {
        guard let list = verses[mood] else {
            return Verse(hindi: "शांति तुम्हारे कदमों के साथ है।", english: "Peace walks with your steps.", reference: "Daily Reflection")
        }
        return list.randomElement() ?? list[0]
    }
}
