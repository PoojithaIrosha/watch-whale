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
            StatusHeader(
                title: style.title,
                subtitle: container.uptimeText,
                symbol: style.symbol,
                color: style.color
            )

            if let project = container.project {
                detail("Project", project)
            }
            detail("Image", container.image)

            if !portLines.isEmpty {
                detail("Ports", portLines.joined(separator: "\n"))
            }
            detail("Created", container.created.formatted(.relative(presentation: .named)))
            if container.displayName != container.shortName {
                detail("Full name", container.displayName)
            }
            detail("ID", String(container.id.prefix(12)))
        }
        .navigationTitle(container.shortName)
        .navigationBarTitleDisplayMode(.inline)
        .containerBackground(style.color.gradient.opacity(0.4), for: .navigation)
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
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}