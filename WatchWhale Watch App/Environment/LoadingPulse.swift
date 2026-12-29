import DockerKit
import SwiftUI

struct LoadingPulse: ViewModifier {
    let isLoading: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    func body(content: Content) -> some View {
        if isLoading && !reduceMotion && !isLuminanceReduced {
            content.phaseAnimator([1.0, 0.4]) { view, opacity in
                view.opacity(opacity)
            } animation: { _ in
                .easeInOut(duration: 0.8)
            }
        } else {
            content
        }
    }
}

extension View {
    func loadingPulse(_ isLoading: Bool) -> some View {
        modifier(LoadingPulse(isLoading: isLoading))
    }
}

#Preview {
    EnvironmentCardContent(
        name: "MacBook Pro M5 Pro",
        kind: .local,
        state: .loading
    )
}
