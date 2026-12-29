import DockerKit
import SwiftUI

struct ContainerRow: View {
    let container: Container

    @ScaledMetric(relativeTo: .headline) private var nameSize = 16.0
    @ScaledMetric(relativeTo: .footnote) private var detailSize = 13.0

    var body: some View {
        let style = StatusStyle(container)

        HStack(spacing: 9) {
            StatusBadge(style: style)

            VStack(alignment: .leading, spacing: 1) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(container.shortName)
                        .font(.system(size: nameSize, weight: .semibold))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    if let age = container.ageText {
                        Text(age)
                            .font(.system(size: detailSize))
                            .foregroundStyle(Color.cardSecondary)
                            .layoutPriority(1)
                    }
                }
                Text(style.isRoutine ? container.project ?? style.title : style.title)
                    .font(.system(size: detailSize))
                    .foregroundStyle(detailColor(for: style))
            }
            .lineLimit(1)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func detailColor(for style: StatusStyle) -> Color {
        if style.isRoutine { return .cardSecondary }
        return style.color == .statusProblem ? .statusProblemText : style.color
    }
}
