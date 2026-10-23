import SwiftUI

// MARK: - Lightweight toast with optional Undo
// One toast at a time, bottom-placed above the tab bar, auto-dismisses.
// Used for forgiving actions (undo delete) and quiet confirmations.

@MainActor
final class ToastCenter: ObservableObject {
    static let shared = ToastCenter()

    @Published var message: String = ""
    @Published var undoLabel: String?
    @Published var visible = false
    private var hideTask: Task<Void, Never>?
    private var undoAction: (() -> Void)?

    /// Show a toast for `seconds`. Pass `undo` to offer a 5-second undo window.
    func show(_ message: String, undo: (label: String, action: () -> Void)? = nil, seconds: Double = 5) {
        hideTask?.cancel()
        self.message = message
        self.undoLabel = undo?.label
        self.undoAction = undo?.action
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { visible = true }
        hideTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.25)) { self?.visible = false }
                self?.undoAction = nil
                self?.undoLabel = nil
            }
        }
    }

    func undoTapped() {
        undoAction?()
        hideTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) { visible = false }
        undoAction = nil
        undoLabel = nil
    }
}

struct ToastOverlay: View {
    @ObservedObject private var center = ToastCenter.shared

    /// Clearance from the bottom safe edge. 76 clears the root tab bar; surfaces
    /// without one — like the Wisdom Jar ritual — lower it so the toast stays
    /// under the action buttons it must not intercept while visible.
    var bottomPad: CGFloat = 76

    var body: some View {
        VStack {
            Spacer()
            if center.visible {
                HStack(spacing: 14) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.adaptiveGold)
                    Text(center.message)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.adaptiveText)
                        .lineLimit(2)
                    Spacer(minLength: 0)
                    if let undo = center.undoLabel {
                        Button(action: { center.undoTapped() }) {
                            Text(undo)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.adaptiveGold)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().stroke(Color.adaptiveGold, lineWidth: 1))
                        }
                        .accessibilityLabel(undo)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.adaptiveCard)
                        .shadow(color: Color.black.opacity(0.18), radius: 12, x: 0, y: 4)
                )
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))
                .padding(.horizontal, 20)
                .padding(.bottom, bottomPad) // sits above the tab bar
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .accessibilityElement(children: .combine)
            }
        }
        .allowsHitTesting(center.visible)
    }
}
