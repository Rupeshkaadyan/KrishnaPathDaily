import SwiftUI

// Light placeholder background used only if needed elsewhere.
struct DailyBackground: View {
    var body: some View {
        Color.warmCream
    }
}

#Preview {
    DailyBackground()
        .preferredColorScheme(.light)
}
