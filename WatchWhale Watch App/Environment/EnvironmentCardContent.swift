import DockerKit
import SwiftUI

struct EnvironmentCardContent: View {
    let name: String
    let kind: EnvironmentKind
    let state: ContainerListModel.LoadState
    var last: LastResult?
    var size = StatusSummary.Size.regular

    @ScaledMetric(relativeTo: .headline) private var nameSize = 16.0

    var body: some View {
        let status = EnvironmentStatus(state, kind: kind, last: last)

        VStack(alignment: .leading, spacing: 0) {
            title
            StatusSummary(status: status, size: size, fadesAtEdges: isLoading)
                .padding(.top, 3)
                .loadingPulse(isLoading)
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

    private var isLoading: Bool {
        if case .loading = state { return true }
        return false
    }
}

#Preview("Loading") {
    EnvironmentCardContent(
        name: "MacBook Pro M5 Pro",
        kind: .local,
        state: .loading
    )
}

#Preview("Can't connect") {
    EnvironmentCardContent(
        name: "MacBook Pro M5 Pro",
        kind: .local,
        state: .failed(msg: "", reason: .unreachable)
    )
}

#Preview("Can't find address") {
    EnvironmentCardContent(
        name: "Production",
        kind: .remote,
        state: .failed(msg: "", reason: .nameNotFound)
    )
}
