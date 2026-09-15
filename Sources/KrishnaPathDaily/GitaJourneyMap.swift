import SwiftUI

// MARK: - Gita Journey Map
// All 18 chapters as a winding golden path. Chapters the user has browsed
// in the library glow gold with a lotus mark; the rest wait in hairline.
struct GitaJourneyCard: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    private var visited: Set<Int> { Set(store.profile.visitedChapters) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header
            HStack(spacing: 10) {
                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "गीता यात्रा" : "GITA JOURNEY")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundColor(.adaptiveSecondary)
                Spacer()
                Text("\(visited.count) / 18")
                    .font(.system(size: 12, weight: .semibold, design: .serif))
                    .foregroundColor(.adaptiveGold)
            }

            // The winding path: row 1 = ch 1–9 (left→right), row 2 = ch 10–18 (right→left)
            VStack(spacing: 4) {
                pathRow(chapters: Array(1...9), reversed: false)
                connector(from: 9, to: 10, atRight: true)
                pathRow(chapters: Array(10...18), reversed: true)
                connector(from: 18, to: 0, atRight: false) // trail-off tail
            }

            Text(pathCaption)
                .font(.system(size: 11))
                .foregroundColor(.adaptiveSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isHi
            ? "गीता यात्रा: १८ में से \(visited.count) अध्याय देखे गए"
            : "Gita journey: \(visited.count) of 18 chapters explored")
    }

    private var pathCaption: String {
        if visited.isEmpty {
            return isHi ? "गीता लाइब्रेरी खोलें और पहला कदम रखें" : "Open the Gita Library to take your first step"
        }
        if visited.count == 18 {
            return isHi ? "पूरी गीता आपकी झलक में — अद्भुत! 🪷" : "The whole Gita in your footsteps — beautiful! 🪷"
        }
        return isHi ? "\(18 - visited.count) अध्याय अभी बाकी हैं" : "\(18 - visited.count) chapters still ahead of you"
    }

    private func pathRow(chapters: [Int], reversed: Bool) -> some View {
        HStack(spacing: 0) {
            ForEach(reversed ? chapters.reversed() : chapters, id: \.self) { ch in
                chapterNode(ch)
                if ch != (reversed ? chapters.first! : chapters.last!) {
                    leg(visited: visited.contains(ch) && visited.contains(nextNeighbor(of: ch, in: chapters, reversed: reversed)))
                }
            }
        }
    }

    private func nextNeighbor(of ch: Int, in chapters: [Int], reversed: Bool) -> Int {
        let arr = reversed ? chapters.reversed() : chapters
        if let idx = arr.firstIndex(of: ch), idx + 1 < arr.count {
            return arr[idx + 1]
        }
        return ch
    }

    /// The U-turn connector between rows.
    private func connector(from: Int, to: Int, atRight: Bool) -> some View {
        HStack(spacing: 0) {
            if atRight { Spacer() }
            let lit = visited.contains(from) && (to == 0 || visited.contains(to))
            RoundedRectangle(cornerRadius: 8)
                .trim(from: 0.5, to: 1.0)
                .stroke(lit ? Color.adaptiveGold.opacity(0.75) : Color.adaptiveHairline,
                        style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 46, height: 14)
                .offset(y: -2)
            if !atRight { Spacer() }
        }
        .frame(height: 12)
    }

    private func leg(visited both: Bool) -> some View {
        Rectangle()
            .fill(both ? Color.adaptiveGold.opacity(0.75) : Color.adaptiveHairline)
            .frame(height: 2)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 2)
    }

    private func chapterNode(_ ch: Int) -> some View {
        let seen = visited.contains(ch)
        return ZStack {
            Circle()
                .fill(seen ? Color.adaptiveGold : Color.adaptiveCard)
                .frame(width: 26, height: 26)
                .shadow(color: Color.adaptiveGold.opacity(seen ? 0.45 : 0.0), radius: seen ? 6 : 0)
            if seen {
                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 12, height: 12)
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
            } else {
                Text("\(ch)")
                    .font(.system(size: 10, weight: .semibold, design: .serif))
                    .foregroundColor(.adaptiveSecondary)
            }
        }
        .overlay(Circle().stroke(seen ? Color.adaptiveGold : Color.adaptiveHairline, lineWidth: 1))
        .accessibilityLabel(isHi ? "अध्याय \(ch)\(seen ? ", देखा गया" : "")" : "Chapter \(ch)\(seen ? ", explored" : "")")
    }
}
