import DockerKit
import SwiftUI

struct EnvironmentCardContent: View {
    let name: String
    let kind: EnvironmentKind
    let state: ContainerListModel.LoadState
    let isLarge: Bool

    @ScaledMetric(relativeTo: .headline) private var nameSize = 16.0
    @ScaledMetric(relativeTo: .body) private var lineSize = 15.0

    var body: some View {
        let status = EnvironmentStatus(state, kind: kind)

        VStack(alignment: .leading, spacing: 0) {
            title
            if isLarge {
                StatusSummary(status: status, fadesAtEdges: isLoading)
                    .padding(.top, 3)
            } else {
                compact(status)
            }
        }
        .cardStyle()
    }

    private var title: some View {
        HStack(spacing: 7) {
            Image(systemName: kind == .local ? "laptopcomputer" : "cloud")
                .font(.system(size: nameSize * 0.8, weight: .semibold))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(Color.lightBrand)
                .accessibilityLabel(kind == .local ? "Local" : "Remote")
            Text(name)
                .font(.system(size: nameSize, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    @ViewBuilder
    private func compact(_ status: EnvironmentStatus) -> some View {
        Text(status.line)
            .font(.system(size: lineSize, weight: .medium))
            .foregroundStyle(status.color)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.top, 1)

        ContainerBars(
            bars: status.bars,
            height: 12,
            fadesAtEdges: isLoading
        )
        .padding(.top, 6)
    }

    private var isLoading: Bool {
        if case .loading = state { return true }
        return false
    }
}

#Preview("Loading") {
    EnvironmentCardContent(
        name: "MacBook Pro M5 Pro",
        kind: .local,
        state: .loading,
        isLarge: true
    )
}

#Preview("Can't connect") {
    EnvironmentCardContent(
        name: "MacBook Pro M5 Pro",
        kind: .local,
        state: .failed(msg: "", reason: .unreachable),
        isLarge: true
    )
}
