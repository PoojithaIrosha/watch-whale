//
//  ContainerListView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import DockerKit
import SwiftUI

struct ContainerListView: View {
    @State private var model = ContainerListModel(makeEnvironment: DebugEnvironment.make)

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Watch-Whale")
                .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Reload", systemImage: "arrow.clockwise") {
                                Task { await model.load() }
                            }
                        }
                    }
        }
        .task { await model.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView()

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
                Button("Try again") {
                       Task { await model.load() }
                }
            }
        }
    }
    
    private func list(of containers: [Container]) -> some View {
        let problems = containers.filter(\.needsAttention)
        let others = containers.filter { !$0.needsAttention }

        return List {
            overview(problems: problems.count, summary: ContainerSummary(containers: containers))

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
    }

    private func overview(problems: Int, summary: ContainerSummary) -> some View {
        HStack {
            Image(systemName: problems == 0 ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(problems == 0 ? .green : .red)
            VStack(alignment: .leading) {
                Text(problems == 0 ? "All good" : "\(problems) need\(problems == 1 ? "s" : "") attention")
                    .font(.headline)
                Text(summary.text)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listRowBackground(Color.clear)
    }

    private func row(_ container: Container) -> some View {
        let style = StatusStyle(container)

        return NavigationLink {
            ContainerDetailView(container: container)
        } label: {
            HStack {
                Image(systemName: style.symbol)
                    .foregroundStyle(style.color)
                    .accessibilityLabel(style.title)
                VStack(alignment: .leading) {
                    Text(container.shortName)
                        .lineLimit(1)
                    Text(container.uptimeText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }
}
