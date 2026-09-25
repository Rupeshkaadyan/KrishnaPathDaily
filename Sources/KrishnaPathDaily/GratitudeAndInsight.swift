import SwiftUI

// MARK: - Gratitude Jar (evening ritual)
// One line a day. The jar fills. On hard days, open the lid and re-read.

struct GratitudeJarView: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var newLine = ""
    @FocusState private var inputFocused: Bool
    @State private var showPast = false
    /// One warm note pulled out of the jar at random — the reason the jar exists.
    @State private var revealed: GratitudeEntry?
    @State private var glowRise = false

    private var isHi: Bool { lang.current == .hindi }
    private var todaysLines: [GratitudeEntry] { store.gratitudeWrittenToday() }
    private var total: Int { store.profile.gratitudeEntries.count }

    /// Last seven days, oldest first — the week's small rhythm.
    private var lastSevenDays: [(date: Date, written: Bool)] {
        let cal = Calendar.current
        let days = Set(store.profile.gratitudeEntries.map { cal.startOfDay(for: $0.date) })
        return (0..<7).reversed().compactMap { offset in
            guard let d = cal.date(byAdding: .day, value: -offset, to: cal.startOfDay(for: Date())) else { return nil }
            return (d, days.contains(d))
        }
    }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    // The jar
                    jar
                        .frame(height: 268)
                        .padding(.top, 10)

                    Text(isHi
                         ? todaysLines.isEmpty ? "आज कोई एक छोटी चीज़ — जिसके लिए आभारी हो?" : "आज के लिए सहेज लिया 🌙"
                         : todaysLines.isEmpty ? "One small thing today — what are you grateful for?" : "Saved for today 🌙")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.adaptiveSecondary)
                        .multilineTextAlignment(.center)

                    // The week, at a glance — no score, just a small rhythm.
                    HStack(spacing: 7) {
                        ForEach(lastSevenDays, id: \.date) { day in
                            Circle()
                                .fill(day.written ? Color.adaptiveGold : Color.adaptiveHairline)
                                .frame(width: 7, height: 7)
                                .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 0.5))
                                .accessibilityHidden(true)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(isHi
                        ? "इस सप्ताह \(lastSevenDays.filter(\.written).count) दिन लिखा"
                        : "Written on \(lastSevenDays.filter(\.written).count) of the last 7 days")

                    HStack(spacing: 10) {
                        TextField(isHi ? "कृतज्ञता लिखें…" : "I'm grateful for…", text: $newLine)
                            .font(.system(size: 14))
                            .focused($inputFocused)
                            .submitLabel(.done)
                            .onSubmit {
                                store.addGratitude(newLine)
                                newLine = ""
                                inputFocused = false
                                Haptics.tap()
                            }
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.adaptiveCard))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))
                            .accessibilityLabel(isHi ? "कृतज्ञता लिखें" : "Write gratitude")
                        Button {
                            let line = newLine
                            store.addGratitude(line)
                            newLine = ""
                            inputFocused = false
                            Haptics.tap()
                            SoundEffects.journalSaved()
                            ToastCenter.shared.show(isHi ? "जार में डाल दिया 🪔" : "Added to your jar 🪔", seconds: 2)
                            _ = line
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(width: 46, height: 46)
                                .background(Circle().fill(Color.adaptiveGold))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .disabled(newLine.trimmingCharacters(in: .whitespaces).isEmpty)
                        .accessibilityLabel(isHi ? "कृतज्ञता पंक्ति जोड़ें" : "Add gratitude line")
                    }
                    .padding(.horizontal, 20)

                    // Lift one note out of the jar — at random, like reaching in
                    // with your eyes closed. This is the heart of the ritual.
                    if total >= 3 {
                        Button {
                            Haptics.medium()
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                                revealed = store.profile.gratitudeEntries.randomElement()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "hand.raised.fill")
                                Text(isHi ? "जार से एक नोट निकालो" : "Lift a note from the jar")
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.adaptiveGold)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background(Capsule().fill(Color.adaptiveGold.opacity(0.10)))
                            .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(isHi ? "जार से एक पुराना नोट निकालें" : "Lift a past note from the jar")

                        if let note = revealed {
                            VStack(spacing: 8) {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.adaptiveGold)
                                Text(note.text)
                                    .font(.custom("Georgia", size: 16))
                                    .lineSpacing(4)
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.adaptiveText)
                                Text(isHi
                                     ? "— \(note.date.formatted(date: .abbreviated, time: .omitted)) को लिखा — तुमने"
                                     : "— written \(note.date.formatted(date: .abbreviated, time: .omitted)) — by you")
                                    .font(.system(size: 11))
                                    .foregroundColor(.adaptiveSecondary)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 18).fill(Color.adaptiveGold.opacity(0.10)))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.adaptiveGold.opacity(0.28), lineWidth: 1))
                            .padding(.horizontal, 20)
                            .transition(.opacity.combined(with: .scale(scale: 0.97)))
                            .accessibilityElement(children: .combine)
                        }

                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) { showPast.toggle() }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: showPast ? "chevron.up" : "chevron.down")
                                Text(isHi ? "सभी पुराने नोट" : "All past notes")
                            }
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(showPast ? "Hide past gratitude" : "Show past gratitude entries")
                    } else if total > 0 {
                        Text(isHi
                             ? "तीन नोट हो जाएँ, फिर जार से एक निकाल सकोगे।"
                             : "Three notes in, and the jar starts giving one back.")
                            .font(.system(size: 11.5))
                            .foregroundColor(.adaptiveSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }

                    if showPast {
                        Text(isHi ? "जार में जो है" : "Everything in the jar")
                            .font(.custom("Georgia", size: 15))
                            .foregroundColor(.adaptiveSecondary)
                            .padding(.top, 4)
                            .transition(.opacity)
                        LazyVStack(spacing: 10) {
                            ForEach(store.profile.gratitudeEntries.prefix(30)) { e in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(e.text)
                                        .font(.custom("Georgia", size: 14))
                                        .foregroundColor(.adaptiveText)
                                    Text(e.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.system(size: 10))
                                        .foregroundColor(.adaptiveSecondary)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.adaptiveCard))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.adaptiveHairline, lineWidth: 1))
                            }
                        }
                        .padding(.horizontal, 20)
                        .transition(.opacity)
                    }

                    Spacer(minLength: 30)
                }
            }
        }
        .navigationTitle(isHi ? "कृतज्ञता का जार" : "Gratitude Jar")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Jar visual: a glass vessel that slowly fills with warm golden grains,
    // one per line written this month. Lid, neck, specular highlight, glow.
    private var jar: some View {
        let monthEntries = store.profile.gratitudeEntries.filter {
            Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month)
        }.count
        let fill = min(1.0, Double(monthEntries) / 30.0)
        let jarW: CGFloat = 196
        let jarH: CGFloat = 236

        return ZStack(alignment: .bottom) {
            // Warm light behind the glass — the jar glows when it has something in it
            Circle()
                .fill(RadialGradient(colors: [Color.adaptiveGold.opacity(0.10 + 0.22 * fill), .clear],
                                     center: .center, startRadius: 10, endRadius: 150))
                .frame(width: 300, height: 300)
                .offset(y: 20)

            VStack(spacing: 0) {
                // Wooden lid
                ZStack {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(LinearGradient(colors: [Color(red: 0.62, green: 0.44, blue: 0.24),
                                                      Color(red: 0.44, green: 0.30, blue: 0.16)],
                                             startPoint: .top, endPoint: .bottom))
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 0.8)
                }
                .frame(width: jarW * 0.72, height: 20)
                .shadow(color: .black.opacity(0.25), radius: 5, y: 3)

                // Neck
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color.adaptiveGold.opacity(0.22))
                    .frame(width: jarW * 0.5, height: 12)

                // Glass body
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .fill(LinearGradient(colors: [Color.adaptiveCard.opacity(0.95),
                                                      Color.adaptiveGold.opacity(0.08)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))

                    // Golden grains — deterministic jitter, so they never flicker
                    Canvas { context, size in
                        let rows = 9
                        let usable = size.height * fill
                        guard usable > 4 else { return }
                        var seed: UInt64 = 42
                        for i in 0..<(rows * 5) {
                            seed = seed &* 6364136223846793005 &+ 1442695040888963407
                            let r1 = Double((seed >> 33) % 1000) / 1000.0
                            let r2 = Double((seed >> 11) % 1000) / 1000.0
                            let x = size.width * (0.12 + 0.76 * r1)
                            let y = size.height - (6 + usable * r2)
                            let radius = 5.0 + 3.0 * Double(i % 3) / 2.0
                            let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                            context.fill(Path(ellipseIn: rect),
                                         with: .color(Color.adaptiveGold.opacity(0.42 + 0.3 * (1 - r2))))
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    .padding(3)
                    .animation(.spring(response: 0.9, dampingFraction: 0.85), value: fill)

                    // Specular highlight down the left edge — reads as glass
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LinearGradient(colors: [.white.opacity(0.30), .white.opacity(0.02)],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: 18)
                        .padding(.vertical, 26)
                        .offset(x: -jarW * 0.30)
                        .blur(radius: 3)
                        .allowsHitTesting(false)

                    // Rising sparkles for today's lines
                    if !todaysLines.isEmpty {
                        ForEach(0..<min(todaysLines.count, 4), id: \.self) { i in
                            Circle()
                                .fill(Color.adaptiveGold.opacity(0.75))
                                .frame(width: 4, height: 4)
                                .offset(x: CGFloat(i - 1) * 14, y: glowRise ? -46 : -10)
                                .opacity(glowRise ? 0 : 0.9)
                                .animation(.easeInOut(duration: 2.6).repeatForever(autoreverses: false).delay(Double(i) * 0.45),
                                           value: glowRise)
                                .allowsHitTesting(false)
                        }
                    }

                    VStack {
                        Spacer()
                        Text(isHi ? "\(monthEntries) दिन इस महीने" : "\(monthEntries) days this month")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.adaptiveText.opacity(0.8))
                            .padding(.bottom, 16)
                    }
                }
                .frame(width: jarW, height: jarH)
                .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .stroke(LinearGradient(colors: [.white.opacity(0.4), Color.adaptiveGold.opacity(0.35)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1.3))
                .shadow(color: Color.adaptiveGold.opacity(0.18), radius: 18, y: 8)
            }
        }
        .onAppear { glowRise = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isHi ? "कृतज्ञता जार" : "Gratitude jar")
        .accessibilityValue(isHi
                           ? "इस महीने \(monthEntries) दिन, कुल \(total) नोट"
                           : "\(monthEntries) days this month, \(total) notes in total")
    }
}

// MARK: - Monthly insight card (Profile)

struct MonthlyInsightCard: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        let r = store.monthlyReport()
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "इस महीने" : "This Month")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundColor(.adaptiveSecondary)
                Spacer()
                Text(Date.now.formatted(.dateTime.month(.wide)))
                    .font(.system(size: 10))
                    .foregroundColor(.adaptiveSecondary)
            }

            if r.moodCheckins == 0 && r.meditations == 0 && r.reflections == 0 && r.malaRounds == 0 {
                Text(isHi ? "महीने की कहानी अभी शुरू है — पहला कदम लगाओ।"
                          : "Your month's story starts here — take the first step.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    insightTile(value: "\(r.moodCheckins)", label: isHi ? "मूड चेक-इन" : "mood check-ins", icon: "heart.text.square.fill")
                    insightTile(value: "\(r.meditations)", label: isHi ? "ध्यान सत्र" : "meditations", icon: "wind")
                    insightTile(value: "\(r.malaRounds)", label: isHi ? "माला चक्कर" : "mala rounds", icon: "circle.grid.cross")
                    insightTile(value: "\(r.reflections)", label: isHi ? "जर्नल" : "journal entries", icon: "book.closed.fill")
                }
                if let top = r.topMood {
                    Text(isHi ? "सबसे ज़्यादा महसूस हुआ: \(top)" : "Most felt: \(top)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.adaptiveGold)
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func insightTile(value: String, label: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveGold)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.adaptiveGold.opacity(0.10)))
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(.system(size: 17, weight: .semibold, design: .serif)).foregroundColor(.adaptiveText)
                Text(label).font(.system(size: 10)).foregroundColor(.adaptiveSecondary)
            }
            Spacer(minLength: 0)
        }
    }
}
