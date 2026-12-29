//
//  ContainerListView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import DockerKit
import SwiftUI

struct ContainerListView: View {
    let environment: SavedEnvironment
    @State private var model: ContainerListModel
    @State private var isReloading = false

    init(environment: SavedEnvironment, store: EnvironmentStore) {
        self.environment = environment
        _model = State(
            initialValue: ContainerListModel {
                guard let token = try store.token(for: environment) else {
                    throw MissingToken()
                }
                return try environment.connection(token: token)
            }
        )
    }

    var body: some View {
        content
            .navigationTitle(environment.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reload", systemImage: "arrow.clockwise") {
                        reload()
                    }
                    .symbolEffect(.rotate, isActive: isReloading)
                    .disabled(isReloading)
                }
            }
            .task { await model.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView("Connecting…")

        case .loaded(let containers) where containers.isEmpty:
            ContentUnavailableView("No containers", systemImage: "shippingbox")

        case .loaded(let containers):
            list(of: containers)

        case .failed(let message):
            ContentUnavailableView {
                Label("Can't load", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") { reload() }
            }
        }
    }

    private func reload() {
        guard !isReloading else { return }
        isReloading = true
        Task {
            await model.load()
            isReloading = false
        }
    }

    private func list(of containers: [Container]) -> some View {
        let problems = containers.filter(\.needsAttention)
        let others = containers.filter { !$0.needsAttention }

        return List {
            overview(
                problems: problems.count,
                summary: ContainerSummary(containers: containers)
            )

            if !problems.isEmpty {
                Section("Needs attention") {
                    ForEach(problems) { row($0) }
                }
            }

            ForEach(others.groupedByProject()) { group in
                Section(group.name) {
                    ForEach(group.containers) { row($0) }
                }
            }
        }
        .containerBackground(
            (problems.isEmpty ? Color.green : .red).gradient.opacity(0.4),
            for: .navigation
        )
    }

    private func overview(problems: Int, summary: ContainerSummary) -> some View {
        StatusHeader(
            title: problems == 0
                ? "All good"
                : "\(problems) need\(problems == 1 ? "s" : "") attention",
            subtitle: summary.text,
            symbol: problems == 0
                ? "checkmark.seal.fill" : "exclamationmark.triangle.fill",
            color: problems == 0 ? .green : .red
        )
    }

    private func row(_ container: Container) -> some View {
        let style = StatusStyle(container)

        return NavigationLink {
            ContainerDetailView(container: container)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: style.symbol)
                    .font(.title3)
                    .foregroundStyle(style.color)
                    .frame(width: 24)
                    .accessibilityLabel(style.title)
                VStack(alignment: .leading, spacing: 2) {
                    Text(container.shortName)
                    Text(container.uptimeText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .lineLimit(2)
            }
        }
    }
}

nonisolated struct MissingToken: LocalizedError {
    var errorDescription: String? { "Open WatchWhale on your iPhone to send the token." }
}
