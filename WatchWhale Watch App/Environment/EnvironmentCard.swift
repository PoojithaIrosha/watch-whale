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
    @ScaledMetric private var iconSize = 40.0

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: iconSize, height: iconSize)
                .background(.tint.opacity(0.2), in: .circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(environment.name)
                    .font(.headline)
                    .lineLimit(2)
                Text(kindName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 10)
    }

    private var icon: String {
        switch environment.kind {
        case .local: "laptopcomputer"
        case .remote: "cloud"
        }
    }

    private var kindName: String {
        switch environment.kind {
        case .local: "Local"
        case .remote: "Remote"
        }
    }
}

#Preview {
    List {
        EnvironmentCard(
            environment: SavedEnvironment(
                name: "MacBook Pro",
                url: URL(string: "https://macbook.local:8443")!,
                certificate: nil
            )
        )
        EnvironmentCard(
            environment: SavedEnvironment(
                name: "Production",
                url: URL(string: "https://docker.example.com")!,
                certificate: nil
            )
        )
    }
}
