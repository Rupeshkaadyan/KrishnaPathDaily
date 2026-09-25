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
                    .frame(maxWidth: 330) // bounded: long shlokas wrap, never overflow
                    .minimumScaleFactor(0.6) // always fully visible, never clipped
                    .padding(.horizontal, 20)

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
                    .frame(maxWidth: 330)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 20)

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
        if let img = renderer.uiImage, img.size.width > 10 {
            return img
        }
        // ImageRenderer failed (can happen when offscreen image decode fails) —
        // draw a calm gradient wallpaper with UIKit text instead. Never crash,
        // never save an empty image.
        return renderFallback()
    }

    /// UIKit-drawn fallback: solid serene gradient + centered text. Cannot fail.
    @MainActor
    private static func renderFallback() -> UIImage {
        let size = CGSize(width: 1179, height: 2556)
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: fmt)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [UIColor(red: 0.16, green: 0.12, blue: 0.07, alpha: 1).cgColor,
                          UIColor(red: 0.05, green: 0.07, blue: 0.12, alpha: 1).cgColor] as CFArray
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            }
            func draw(_ text: String, font: UIFont, color: UIColor, y: CGFloat) {
                let para = NSMutableParagraphStyle()
                para.alignment = .center
                para.lineSpacing = 10
                (text as NSString).draw(
                    in: CGRect(x: 60, y: y, width: size.width - 120, height: size.height * 0.5),
                    withAttributes: [.font: font, .foregroundColor: color, .paragraphStyle: para])
            }
            draw("KRISHNA PATH DAILY", font: .systemFont(ofSize: 44, weight: .semibold),
                 color: UIColor(red: 0.86, green: 0.72, blue: 0.43, alpha: 0.9), y: size.height * 0.16)
            draw(WallpaperPayload.sanskrit, font: .systemFont(ofSize: 88, weight: .medium),
                 color: .white, y: size.height * 0.34)
            draw(WallpaperPayload.english, font: .italicSystemFont(ofSize: 56),
                 color: UIColor(white: 1, alpha: 0.88), y: size.height * 0.62)
            draw("— \(WallpaperPayload.ref) —", font: .systemFont(ofSize: 42, weight: .medium),
                 color: UIColor(red: 0.86, green: 0.72, blue: 0.43, alpha: 0.9), y: size.height * 0.82)
        }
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
    @ObservedObject private var lang = LanguageManager.shared
    @State private var state: SaveState = .preview
    @State private var authDenied = false

    private var isHi: Bool { lang.current == .hindi }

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
                    .accessibilityLabel(isHi ? "श्लोक वॉलपेपर फ़ोटो में सहेजें" : "Save verse wallpaper to Photos")

                    Spacer(minLength: 20)
                }
            }
            .navigationTitle(isHi ? "वॉलपेपर" : "Wallpaper")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.adaptiveSecondary)
                    }
                    .accessibilityLabel(loc(.close))
                }
            }
            .alert(isHi ? "फ़ोटो एक्सेस चाहिए" : "Photos access needed", isPresented: $authDenied) {
                Button(isHi ? "सेटिंग्स खोलें" : "Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
                Button(loc(.cancel), role: .cancel) {}
            } message: {
                Text(isHi ? "वॉलपेपर सहेजने के लिए फ़ोटो की अनुमति दें।" : "Allow Photos access so the wallpaper can be saved.")
            }
        }
    }

    private func saveToPhotos() {
        WallpaperPayload.sanskrit = sanskrit
        WallpaperPayload.english = english
        WallpaperPayload.ref = ref
        state = .saving
        let image = VerseWallpaperCard.render()
        Task {
            let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
            guard status == .authorized || status == .limited else {
                state = .preview
                authDenied = true
                return
            }
            // The change block MUST run nonisolated (Photos calls it on its own
            // queue — inheriting MainActor here is what tripped the runtime
            // isolation check). awaiting from MainActor afterwards is safe.
            let result = await Self.performSave(image: image)
            if result {
                state = .saved
                Haptics.success()
            } else {
                state = .preview
                ToastCenter.shared.show(
                    LanguageManager.shared.current == .hindi
                        ? "सेव नहीं हो सका — फिर कोशिश करें"
                        : "Couldn't save — please try again")
            }
        }
    }

    /// Nonisolated: runs entirely off the main actor, safe for Photos' queues.
    private nonisolated static func performSave(image: UIImage) async -> Bool {
        await withCheckedContinuation { cont in
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { ok, _ in
                cont.resume(returning: ok)
            }
        }
    }
}
