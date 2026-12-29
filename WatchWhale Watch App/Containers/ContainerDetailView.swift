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
    let model: ContainerListModel
    var lastSeen: LastResult?

    @State private var details: ContainerDetails?
    @State private var isUnavailable = false
    
    var body: some View {
        let style = StatusStyle(container)

        List {
            StatusHeader(
                title: style.title,
                subtitle: container.uptimeText,
                symbol: style.symbol,
                color: style.color
            )
            if let lastSeen {
                detail("Last seen", lastSeen.timeText)
            }
            healthRows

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
        .task(id: lastSeen?.date) {
            guard lastSeen == nil else { return }
            do {
                details = try await model.details(of: container)
            } catch {
                if !Task.isCancelled { isUnavailable = true }
            }
        }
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
    

    private func text(for check: ContainerDetails.Check) -> String {
        if check.exitCode == 0 { return "Passed" }
        let output = check.output.trimmingCharacters(in: .whitespacesAndNewlines)
        return output.isEmpty ? "Failed" : String(output.prefix(200))
    }
    
    @ViewBuilder
    private var healthRows: some View {
        if let details {
            detail("Restarts", "\(details.restartCount)")
            if let health = details.state.health {
                if health.failingStreak > 0 {
                    detail("Failed checks in a row", "\(health.failingStreak)")
                }
                if let check = health.log?.last {
                    detail("Last check", text(for: check))
                }
            }
        } else if isUnavailable {
            detail("Health details", "Not available from this environment")
        }
    }
    
}
