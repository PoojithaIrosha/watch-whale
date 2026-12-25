//
//  ContainerDetailView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-24.
//


import DockerKit
import SwiftUI

struct ContainerDetailView: View {
    let container: Container

    var body: some View {
        let style = StatusStyle(container)

        List {
            VStack(alignment: .leading, spacing: 2) {
                Label(style.title, systemImage: style.symbol)
                    .font(.headline)
                    .foregroundStyle(style.color)
                Text(container.uptimeText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .listRowBackground(Color.clear)

            detail("Image", container.image)

            if !portLines.isEmpty {
                detail("Ports", portLines.joined(separator: "\n"))
            }
            if let project = container.project {
                detail("Project", project)
            }
            detail("Created", container.created.formatted(.relative(presentation: .named)))
            detail("Full name", container.displayName)
            detail("ID", String(container.id.prefix(12)))
        }
        .navigationTitle(container.shortName)
    }

    private var portLines: [String] {
        let lines = container.ports.map { port in
            if let publicPort = port.publicPort {
                return "\(publicPort) → \(port.privatePort)/\(port.type)"
            }
            return "\(port.privatePort)/\(port.type), internal"
        }
        return Set(lines).sorted()
    }

    private func detail(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.footnote)
        }
    }
}