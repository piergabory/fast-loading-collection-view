import SwiftUI

extension View {
    public func redactablePhoto() -> some View {
        modifier(PhotoRedactionModifier())
    }
}

private struct PhotoRedactionModifier: ViewModifier {
    let blur: CGFloat = 8


    @Environment(\.redactionReasons)
    private var redactionReasons: RedactionReasons

    func body(content: Content) -> some View {
        content
            .blur(radius: redactionReasons.isEmpty ? 0 : blur)
            .padding(redactionReasons.isEmpty ? 0 : -2 * blur)
            .overlay {
                if redactionReasons.contains(.placeholder) {
                    pulsingOverlay
                }
            }
    }

    private var pulsingOverlay: some View {
        PhaseAnimator([
            .white.opacity(0.2),
            .clear
        ]) { (color: Color) in
            Rectangle().fill(color)
        } animation: { color in
            color == .clear ? .easeOut(duration: 1) : .easeIn(duration: 1)
        }
    }
}
