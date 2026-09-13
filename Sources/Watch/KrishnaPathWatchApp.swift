import SwiftUI
import WatchKit

// MARK: - Krishna Path Daily for Apple Watch (standalone)
// Reuses Sources/Shared (verse data + language) — the same verse as the phone.

extension Color {
    static let adaptiveGoldW = Color(red: 197/255, green: 160/255, blue: 89/255)
    static let adaptiveCardW = Color(red: 0.10, green: 0.09, blue: 0.07)
}

@main
struct KrishnaPathWatchApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WatchHomeView()
            }
        }
    }
}

// MARK: - Root: today's glance + sections
struct WatchHomeView: View {
    @ObservedObject private var lang = LanguageManager.shared
    @State private var showingBreath = false

    private var verse: GitaVerse { verseOfTheDay() }

    var body: some View {
        let isHi = lang.current == .hindi
        ScrollView {
            VStack(spacing: 10) {
                // Today card — the same verse the phone shows
                NavigationLink {
                    WatchVerseView(verse: verse)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "rosette")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.adaptiveGoldW)
                            Text("GITA · \(shortRef(verse.ref))")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color.adaptiveGoldW)
                        }
                        Text(isHi ? verse.hindi : verse.english)
                            .font(isHi ? .system(size: 12) : .system(size: 11, design: .serif).italic())
                            .foregroundStyle(.primary)
                            .lineLimit(5)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.adaptiveCardW)
                    }
                }
                .buttonStyle(.plain)

                // Breathe — 1 minute with ring + haptics
                Button {
                    showingBreath = true
                } label: {
                    Label(isHi ? "साँस लें" : "Breathe", systemImage: "wind")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(red: 0.12, green: 0.09, blue: 0.05))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            Capsule().fill(Color.adaptiveGoldW)
                        }
                }
                .buttonStyle(.plain)
                .sheet(isPresented: $showingBreath) {
                    WatchBreathView()
                }

                HStack(spacing: 6) {
                    Image(systemName: "sunrise.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.adaptiveGoldW)
                    Text(isHi ? "आज एक छोटा कदम" : "One small step today")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle("Krishna Path")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func shortRef(_ ref: String) -> String {
        // "Chapter 2 · Verse 47" -> "2:47"
        let parts = ref.split(whereSeparator: { !$0.isNumber }).map(String.init)
        if parts.count >= 2 { return "\(parts[0]):\(parts[1])" }
        return ref.filter(\.isNumber)
    }
}

// MARK: - Full verse on the wrist
struct WatchVerseView: View {
    let verse: GitaVerse
    @ObservedObject private var lang = LanguageManager.shared

    var body: some View {
        let isHi = lang.current == .hindi
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("BHAGAVAD GITA")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.adaptiveGoldW)
                Text(verse.ref)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(isHi ? verse.hindi : verse.english)
                    .font(isHi ? .system(size: 13) : .system(size: 12, design: .serif).italic())
                    .foregroundStyle(.primary)
                Divider()
                    .overlay(Color.adaptiveGoldW.opacity(0.4))
                Text(isHi ? verse.whyHi : verse.why)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text(isHi ? "कदम: \(verse.actionHi)" : "Try: \(verse.action)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.adaptiveGoldW)
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle("Today")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 1-minute breathing: ring + phase haptics
struct WatchBreathView: View {
    private enum Phase { case idle, inhale, hold, exhale }

    @State private var running = false
    @State private var finished = false
    @State private var phase: Phase = .idle
    @State private var scale: CGFloat = 0.6
    @State private var cyclesLeft = 6            // 6 cycles × 10s = 1 minute
    @State private var breathTask: Task<Void, Never>?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.adaptiveGoldW.opacity(0.25), lineWidth: 4)
                    .frame(width: 88, height: 88)
                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(Color.adaptiveGoldW, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 88, height: 88)
                    .rotationEffect(.degrees(-90))
                Image(systemName: "rosette")
                    .font(.system(size: 30))
                    .foregroundStyle(Color.adaptiveGoldW)
                    .scaleEffect(scale)
                    .animation(running ? .easeInOut(duration: 4) : .easeOut(duration: 0.3), value: scale)
            }

            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)

            if finished {
                Text("Done 🪷")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.adaptiveGoldW)
                Button("Close") { dismiss() }
                    .buttonStyle(.bordered)
            } else {
                Button(running ? "Pause" : "Start") { toggle() }
                    .buttonStyle(.bordered)
            }
        }
        .onDisappear {
            breathTask?.cancel()
            breathTask = nil
        }
    }

    private var ringProgress: CGFloat {
        switch phase {
        case .idle, .inhale: return 0.33
        case .hold: return 0.66
        case .exhale: return 1.0
        }
    }

    private var label: String {
        switch phase {
        case .inhale: return "Breathe in"
        case .hold: return "Hold"
        case .exhale: return "Let go"
        case .idle: return finished ? "Done" : "Ready?"
        }
    }

    private func toggle() {
        if running {
            breathTask?.cancel()
            breathTask = nil
            running = false
            phase = .idle
        } else {
            running = true
            startLoop()
        }
    }

    private func startLoop() {
        breathTask?.cancel()
        breathTask = Task { @MainActor in
            // One cancellable loop — pause kills it outright (no phase stacking).
            while !Task.isCancelled && cyclesLeft > 0 {
                phase = .inhale; scale = 1.0; WKInterfaceDevice.current().play(.directionUp)
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                phase = .hold; WKInterfaceDevice.current().play(.click)
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled else { return }
                phase = .exhale; scale = 0.6; WKInterfaceDevice.current().play(.directionDown)
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                cyclesLeft -= 1
            }
            guard !Task.isCancelled else { return }
            finished = true
            running = false
            WKInterfaceDevice.current().play(.success)
        }
    }
}
