import SwiftUI

// MARK: - Gratitude Jar (evening ritual)
// One line a day. The jar fills. On hard days, open the lid and re-read.

struct GratitudeJarView: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var newLine = ""
    @FocusState private var inputFocused: Bool
    @State private var showPast = false

    private var isHi: Bool { lang.current == .hindi }
    private var todaysLines: [GratitudeEntry] { store.gratitudeWrittenToday() }
    private var total: Int { store.profile.gratitudeEntries.count }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    // The jar
                    jar
                        .frame(height: 190)
                        .padding(.top, 6)

                    Text(isHi
                         ? todaysLines.isEmpty ? "आज जरा सी भी… जिसके लिए आभारी हो?" : "आज की एंट्री सेव है 🌙"
                         : todaysLines.isEmpty ? "One small thing today — what are you grateful for?" : "Saved for today 🌙")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.adaptiveSecondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 10) {
                        TextField(isHi ? "कृतज्ञता लिखें…" : "I'm grateful for…", text: $newLine)
                            .font(.system(size: 14))
                            .focused($inputFocused)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.adaptiveCard))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))
                            .accessibilityLabel(isHi ? "कृतज्ञता लिखें" : "Write gratitude")
                        Button {
                            store.addGratitude(newLine)
                            newLine = ""
                            inputFocused = false
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(width: 46, height: 46)
                                .background(Circle().fill(Color.adaptiveGold))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .disabled(newLine.trimmingCharacters(in: .whitespaces).isEmpty)
                        .accessibilityLabel("Add gratitude line")
                    }
                    .padding(.horizontal, 20)

                    // The lid-lift: re-read flow
                    if total >= 3 {
                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) { showPast.toggle() }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: showPast ? "lid.open" : "lid.closed")
                                Text(isHi ? "जार खोलो — पुरानी यादें" : "Open the jar — re-read old notes")
                            }
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.adaptiveGold)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.adaptiveGold.opacity(0.10)))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(showPast ? "Hide past gratitude" : "Show past gratitude entries")
                    }

                    if showPast {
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

    // Jar visual: rounded vessel that fills with golden "grains" per entry (this month)
    private var jar: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let monthEntries = store.profile.gratitudeEntries.filter {
                Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month)
            }.count
            let fill = min(1.0, Double(monthEntries) / 30.0)
            return ZStack(alignment: .bottom) {
                // vessel
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.adaptiveCard)
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1.5))
                // fill
                GeometryReader { inner in
                    Rectangle()
                        .fill(LinearGradient(colors: [Color.adaptiveGold.opacity(0.55), Color.adaptiveGold.opacity(0.25)],
                                             startPoint: .bottom, endPoint: .top))
                        .frame(height: max(10, inner.size.height * fill))
                        .animation(.spring(response: 0.8, dampingFraction: 0.85), value: fill)
                }
                .padding(6)
                // neck
                VStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.adaptiveGold.opacity(0.25))
                        .frame(width: w * 0.42, height: 12)
                        .offset(y: -6)
                    Spacer()
                }
                // count label
                VStack {
                    Spacer()
                    Text(isHi ? "\(monthEntries) दिन इस महीने" : "\(monthEntries) days this month")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveText.opacity(0.75))
                        .padding(.bottom, 14)
                }
            }
            .frame(width: min(w * 0.55, 210), height: geo.size.height)
            .frame(maxWidth: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isHi ? "कृतज्ञता जार" : "Gratitude jar")
        .accessibilityValue("\(total) entries")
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
