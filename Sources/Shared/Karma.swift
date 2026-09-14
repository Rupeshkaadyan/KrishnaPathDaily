import Foundation

// MARK: - Daily karma task (one tiny real-world action per day)
// Lives in Shared so the home-screen widget can show it too.

struct KarmaTask: Equatable {
    let text: String
    let hindi: String
}

let karmaTasks: [KarmaTask] = [
    KarmaTask(text: "Message someone you miss — two lines are enough.", hindi: "किसी उस व्यक्ति को मैसेज करो जिसकी याद आती है — दो लाइनें भी काफ़ी हैं।"),
    KarmaTask(text: "Eat one meal today without your phone.", hindi: "आज एक भोजन बिना फ़ोन के करो।"),
    KarmaTask(text: "Give someone your full attention for five minutes.", hindi: "किसी को पाँच मिनट अपना पूरा ध्यान दो।"),
    KarmaTask(text: "Do one small chore nobody asked you to do.", hindi: "एक छोटा काम करो जो किसी ने नहीं माँगा।"),
    KarmaTask(text: "Say thank you to someone who is usually invisible to you.", hindi: "किसी उस व्यक्ति को धन्यवाद कहो जो तुम्हें अक्सर दिखता नहीं।"),
    KarmaTask(text: "Water a plant, or simply sit near one for a minute.", hindi: "किसी पौधे को पानी दो, या एक मिनट उसके पास बैठो।"),
    KarmaTask(text: "Forgive one person in your head — fully, today.", hindi: "मन में किसी एक को क्षमा करो — पूरी तरह, आज।"),
    KarmaTask(text: "Speak to one elder today — even a short call.", hindi: "आज किसी बड़े से बात करो — छोटी सी कॉल भी चलेगी।"),
    KarmaTask(text: "Let one harsh comment pass without replying.", hindi: "किसी कड़ी बात को बिना जवाब दिए जाने दो।"),
    KarmaTask(text: "Give something away you no longer use.", hindi: "कोई चीज़ दान करो जो अब तुम्हारे काम नहीं आती।"),
]

/// Deterministic by calendar day — identical in app and widget.
func todaysKarmaTask(_ now: Date = Date()) -> KarmaTask {
    let day = Calendar.current.ordinality(of: .day, in: .year, for: now) ?? 0
    return karmaTasks[day % karmaTasks.count]
}
