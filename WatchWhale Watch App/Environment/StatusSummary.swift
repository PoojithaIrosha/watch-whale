import SwiftUI

struct StatusSummary: View {
    enum Size: CGFloat {
        case regular = 1, medium = 0.8, small = 0.6
    }

    let status: EnvironmentStatus
    var size = Size.regular
    var fadesAtEdges = false

    @ScaledMetric(relativeTo: .headline) private var headlineSize = 18.0
    @ScaledMetric(relativeTo: .footnote) private var footerSize = 14.0
    @ScaledMetric(relativeTo: .largeTitle) private var baseNumberSize = 58.0

    private var numberSize: CGFloat { baseNumberSize * size.rawValue }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 9) {
                if let number = status.number {
                    Text(number, format: .number)
                        .font(.system(size: numberSize, weight: .medium, design: .rounded))
                        .foregroundStyle(status.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .contentTransition(.numericText())
                        .padding(.vertical, -numberSize * 0.12)
                } else if let symbol = status.symbol {
                    Image(systemName: symbol)
                        .font(.system(size: numberSize * 0.52, weight: .medium))
                        .foregroundStyle(status.color)
                        .accessibilityHidden(true)
                }
                Text(status.headline)
                    .font(.system(size: headlineSize * (size == .small ? 0.85 : 1), weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .frame(height: numberSize * 1.05)

            ContainerBars(
                bars: status.bars,
                height: size == .regular ? 20 : 16,
                fadesAtEdges: fadesAtEdges
            )
            .padding(.top, 5)

            Text(status.footer ?? " ")
                .font(.system(size: footerSize))
                .foregroundStyle(Color.cardSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, size == .regular ? 9 : 5)
        }
    }
}

extension View {
    func cardStyle() -> some View {
        padding(.horizontal, 13)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.card, in: .rect(cornerRadius: 24, style: .continuous))
            .accessibilityElement(children: .combine)
    }
}
