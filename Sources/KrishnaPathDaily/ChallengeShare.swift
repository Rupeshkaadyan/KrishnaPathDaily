import Foundation

// MARK: - The daily challenge's share block
//
// A Wordle-style row you can paste anywhere: one square per question, green for
// right, white for wrong, the day's score, and the streak. It is a pure function
// of the day key and the score, so the same day always produces the same block —
// nothing here reads a clock, a locale or a formatter.

enum ChallengeShare {
    static let link = "krishnapath://challenge"

    static func text(dayKey: String, correct: Int, total: Int, streak: Int) -> String {
        let total = max(total, 0)
        let hits = min(max(correct, 0), total)
        let squares = String(repeating: "🟩", count: hits)
            + String(repeating: "⬜", count: total - hits)
        var lines = [
            "Bhagavad Gita · Daily Challenge · \(dayKey)",
            "\(squares) \(hits)/\(total)"
        ]
        if streak > 0 {
            lines.append("🔥 \(streak)-day streak")
        }
        lines.append(link)
        return lines.joined(separator: "\n")
    }
}
