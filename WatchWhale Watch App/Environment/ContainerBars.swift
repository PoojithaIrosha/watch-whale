import SwiftUI

struct ContainerBars: View {
    let bars: [EnvironmentStatus.Bar]
    let height: CGFloat
    var fadesAtEdges = false

    var body: some View {
        HStack(alignment: .bottom, spacing: min(3, 52 / CGFloat(max(bars.count, 1)))) {
            ForEach(bars.indices, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(color(of: bars[index]))
                    .opacity(opacity(at: index))
                    .frame(maxWidth: .infinity)
                    .frame(height: bars[index] == .idle ? height * 0.45 : height)
            }
        }
        .frame(height: height, alignment: .bottom)
        .accessibilityHidden(true)
    }

    private func color(of bar: EnvironmentStatus.Bar) -> Color {
        switch bar {
        case .problem: .statusProblem
        case .running: .statusRunning
        case .idle: .statusIdle
        case .placeholder: .statusPlaceholder
        }
    }

    private func opacity(at index: Int) -> Double {
        guard fadesAtEdges, bars.count > 1 else { return 1 }
        let position = Double(index) / Double(bars.count - 1)
        return 0.45 + 0.55 * sin(position * .pi)
    }
}
