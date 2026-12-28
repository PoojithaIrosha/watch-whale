//
//  EnvironmentRow.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import SwiftUI

struct EnvironmentRow: View {
    let environment: SavedEnvironment

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(environment.name)
                    .font(.headline)
                Text(environment.url.host() ?? "")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var icon: String {
        switch environment.kind {
        case .local: "laptopcomputer"
        case .remote: "cloud"
        }
    }
}
