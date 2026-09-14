import SwiftUI
import Photos

// MARK: - Verse Wallpaper Maker
// Renders any verse as a full-phone wallpaper (1179x2556) and saves to Photos.

struct VerseWallpaperCard: View {
    let sanskrit: String
    let english: String
    let ref: String

    var body: some View {
        ZStack {
            Image("VerseBackground")
                .resizable()
                .scaledToFill()
                .overlay(LinearGradient(colors: [Color(red: 12/255, green: 18/255, blue: 32/255).opacity(0.30),
                                                 Color(red: 12/255, green: 18/255, blue: 32/255).opacity(0.66)],
                                        startPoint: .top, endPoint: .bottom))
            VStack(spacing: 0) {
                Spacer(minLength: 90)
                Text("KRISHNA PATH DAILY")
                    .font(.system(size: 17, weight: .semibold))
                    .tracking(5)
                    .foregroundColor(VerseShareCard.paleGold.opacity(0.85))
                Rectangle()
                    .fill(VerseShareCard.gold.opacity(0.7))
                    .frame(width: 72, height: 1)
                    .padding(.top, 12)

                Spacer()

                Text(sanskrit)
                    .font(.system(size: 34, weight: .medium))
                    .lineSpacing(12)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 36)

                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 28, height: 27)
                    .foregroundColor(VerseShareCard.gold)
                    .padding(.vertical, 22)

                Text(english)
                    .font(.custom("Georgia", size: 22).italic())
                    .lineSpacing(8)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.88))
                    .padding(.horizontal, 40)

                Spacer()

                Text("— \(ref) —")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(VerseShareCard.paleGold)
                Spacer(minLength: 130) // clears the clock area at top when set as wallpaper
            }
        }
        .frame(width: 393, height: 852) // rendered @3x -> 1179x2556
        .clipped()
    }

    @MainActor
    static func render() -> UIImage {
        let renderer = ImageRenderer(content: VerseWallpaperCard(
            sanskrit: WallpaperPayload.sanskrit,
            english: WallpaperPayload.english,
            ref: WallpaperPayload.ref))
        renderer.scale = 3
        return renderer.uiImage ?? UIImage()
    }
}

/// Static hand-off because ImageRenderer needs the content at render time.
@MainActor
enum WallpaperPayload {
    static var sanskrit = ""
    static var english = ""
    static var ref = ""
}

// MARK: - Save-to-Photos sheet

struct WallpaperMakerSheet: View {
    let sanskrit: String
    let english: String
    let ref: String

    @Environment(\.dismiss) private var dismiss
    @State private var state: SaveState = .preview
    @State private var authDenied = false

    enum SaveState { case preview, saving, saved, failed }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.adaptiveBackground.ignoresSafeArea()
                VStack(spacing: 18) {
                    // Live preview
                    VerseWallpaperCard(sanskrit: sanskrit, english: english, ref: ref)
                        .frame(width: 240, height: 520)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
                        .shadow(color: Color.adaptiveGold.opacity(0.25), radius: 18)
                        .padding(.top, 10)

                    Text(state == .saved
                         ? (LanguageManager.shared.current == .hindi ? "फ़ोटो में सेव हो गया 🪷\nसेटिंग्स → वॉलपेपर से लगाएँ" : "Saved to Photos 🪷\nSet it from Settings → Wallpaper")
                         : (LanguageManager.shared.current == .hindi ? "अपना दैनिक वॉलपेपर बनाएँ" : "Make it your daily wallpaper"))
                        .font(.system(size: 13, weight: .medium))
                        .multilineTextAlignment(.center)
                        .foregroundColor(state == .saved ? .adaptiveGold : .adaptiveSecondary)

                    Button {
                        saveToPhotos()
                    } label: {
                        HStack(spacing: 8) {
                            if state == .saving { ProgressView().tint(Color(red: 30/255, green: 24/255, blue: 14/255)) }
                            Text(state == .saved
                                 ? (LanguageManager.shared.current == .hindi ? "सेव हो गया" : "Saved")
                                 : (LanguageManager.shared.current == .hindi ? "फ़ोटो में सेव करें" : "Save to Photos"))
                                .font(.system(size: 15, weight: .semibold))
                        }
                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Capsule().fill(Color.adaptiveGold))
                        .padding(.horizontal, 28)
                    }
                    .buttonStyle(SmoothPressStyle())
                    .disabled(state == .saving || state == .saved)
                    .accessibilityLabel("Save verse wallpaper to Photos")

                    Spacer(minLength: 20)
                }
            }
            .navigationTitle("Wallpaper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.adaptiveSecondary)
                    }
                    .accessibilityLabel("Close")
                }
            }
            .alert("Photos access needed", isPresented: $authDenied) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Allow Photos access so the wallpaper can be saved.")
            }
        }
    }

    private func saveToPhotos() {
        WallpaperPayload.sanskrit = sanskrit
        WallpaperPayload.english = english
        WallpaperPayload.ref = ref
        state = .saving
        let image = VerseWallpaperCard.render()
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                guard status == .authorized || status == .limited else {
                    state = .preview
                    authDenied = true
                    return
                }
                PHPhotoLibrary.shared().performChanges {
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                } completionHandler: { ok, _ in
                    DispatchQueue.main.async {
                        state = ok ? .saved : .preview
                        if ok { UINotificationFeedbackGenerator().notificationOccurred(.success) }
                    }
                }
            }
        }
    }
}
