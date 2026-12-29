//
//  EnvironmentCard.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-29.
//

import DockerKit
import SwiftUI

struct EnvironmentCard: View {
    let environment: SavedEnvironment
    @State private var model: ContainerListModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric private var iconWidth = 26.0

    init(environment: SavedEnvironment, store: EnvironmentStore) {
        self.environment = environment
        _model = State(
            initialValue: ContainerListModel(
                environment: environment,
                store: store
            )
        )
    }

    var body: some View {
        let status = EnvironmentStatus(model.state)

        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.lightBrand)
                .frame(width: iconWidth)
                .accessibilityLabel(kind)

            VStack(alignment: .leading, spacing: 5) {
                Text(environment.name)
                    .font(.headline)

                HStack(spacing: 4) {
                    Image(systemName: status.symbol)
                        .foregroundStyle(status.color)
                        .accessibilityHidden(true)
                    Text(status.text)
                        .foregroundStyle(.secondary)
                }
                .font(.footnote)
            }
            .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
            .minimumScaleFactor(0.8)
        }
        .padding(.vertical, 10)
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await model.load()
        }
    }

    private var icon: String {
        switch environment.kind {
        case .local: "laptopcomputer"
        case .remote: "cloud"
        }
    }

    private var kind: String {
        switch environment.kind {
        case .local: "Local"
        case .remote: "Remote"
        }
    }
}
