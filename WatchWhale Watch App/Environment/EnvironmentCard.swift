import DockerKit
import SwiftUI

struct EnvironmentCard: View {
    let environment: SavedEnvironment
    let position: String?
    let model: ContainerListModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ViewThatFits(in: .vertical) {
            page(size: .regular)
            page(size: .medium)
            page(size: .small)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await model.keepFresh()
        }
    }

    private func page(size: StatusSummary.Size) -> some View {
        VStack(spacing: 4) {
            EnvironmentCardContent(
                name: environment.name,
                kind: environment.kind,
                state: model.state,
                last: model.lastResult,
                size: size
            )
            if let position {
                Text(position)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color.cardSecondary)
                    .accessibilityLabel("Environment \(position)")
            }
        }
    }
}
