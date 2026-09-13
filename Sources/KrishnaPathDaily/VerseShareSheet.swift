import SwiftUI
import UIKit

// MARK: - Shareable verse card (rendered image, 1080x1350 portrait)
// Wallpaper art + gold hairlines + Sanskrit/Hindi/English + ref + app name.

struct VerseShareCard: View {
    let sanskrit: String
    let hindi: String
    let english: String
    let ref: String

    static let gold = Color(red: 0.88, green: 0.72, blue: 0.43)
    static let paleGold = Color(red: 0.94, green: 0.88, blue: 0.74)

    var body: some View {
        ZStack {
            Image("VerseBackground")
                .resizable()
                .scaledToFill()
                .overlay(
                    LinearGradient(colors: [Color(red: 12/255, green: 18/255, blue: 32/255).opacity(0.25),
                                            Color(red: 12/255, green: 18/255, blue: 32/255).opacity(0.62)],
                                   startPoint: .top, endPoint: .bottom)
                )
            VStack(spacing: 0) {
                Spacer(minLength: 60)
                Text("KRISHNA PATH DAILY")
                    .font(.system(size: 22, weight: .semibold))
                    .tracking(6)
                    .foregroundColor(Self.paleGold)
                Rectangle()
                    .fill(Self.gold.opacity(0.75))
                    .frame(width: 90, height: 1.2)
                    .padding(.top, 14)

                Spacer(minLength: 40)

                Text(sanskrit)
                    .font(.system(size: 40, weight: .medium))
                    .lineSpacing(14)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)

                Image("IconLotus")
                    .resizable().scaledToFit()
                    .frame(width: 34, height: 34)
                    .foregroundColor(Self.gold)
                    .padding(.vertical, 26)

                Text(hindi)
                    .font(.system(size: 27))
                    .lineSpacing(9)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.92))
                    .padding(.horizontal, 44)

                Text(english)
                    .font(.custom("Georgia", size: 27).italic())
                    .lineSpacing(9)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 44)
                    .padding(.top, 16)

                Spacer(minLength: 40)

                Text("— Bhagavad Gita, \(ref) —")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(Self.paleGold)
                Spacer(minLength: 56)
            }
        }
        .frame(width: 540, height: 675) // rendered @2x -> 1080x1350
        .clipped()
    }

    @MainActor
    static func render(_ card: VerseShareCard) -> UIImage {
        let renderer = ImageRenderer(content: card)
        renderer.scale = 2
        return renderer.uiImage ?? UIImage()
    }
}

// MARK: - Sheet that renders the card and presents the system share sheet
struct VerseShareSheet: View {
    let sanskrit: String
    let hindi: String
    let english: String
    let ref: String

    var body: some View {
        ShareCardActivityView(
            items: [VerseShareCard.render(VerseShareCard(sanskrit: sanskrit, hindi: hindi, english: english, ref: ref))]
        )
    }
}

// UIKit bridge for sharing the rendered image
struct ShareCardActivityView: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
