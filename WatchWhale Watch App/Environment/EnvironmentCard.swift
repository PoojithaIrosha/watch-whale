import DockerKit
import SwiftUI

struct EnvironmentCard: View {
    struct LoadTrigger: Equatable {
        let isActive: Bool
        let reloads: Int
    }

    let environment: SavedEnvironment
    let isLarge: Bool
    let reloads: Int
    @State private var model: ContainerListModel
    @Environment(\.scenePhase) private var scenePhase

    init(
        environment: SavedEnvironment,
        store: EnvironmentStore,
        isLarge: Bool,
        reloads: Int
    ) {
        self.environment = environment
        self.isLarge = isLarge
        self.reloads = reloads
        _model = State(
            initialValue: ContainerListModel(
                environment: environment,
                store: store
            )
        )
    }

    var body: some View {
        EnvironmentCardContent(
            name: environment.name,
            kind: environment.kind,
            state: model.state,
            isLarge: isLarge
        )
        .task(id: LoadTrigger(isActive: scenePhase == .active, reloads: reloads)) {
            guard scenePhase == .active else { return }
            await model.load()
        }
    }
}
