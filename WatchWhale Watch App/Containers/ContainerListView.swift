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
    let model: ContainerListModel
    @State private var isReloading = false
    @State private var selected: ContainerFilter?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                environmentName
                content
            }
            .padding(.horizontal, 4)
        }
        .navigationTitle {
            Text(title)
                .foregroundStyle(Color.lightBrand)
        }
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
        .containerBackground(tint.gradient.opacity(0.4), for: .navigation)
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await model.keepFresh()
        }
    }

    private var filter: ContainerFilter {
        if let selected { return selected }
        guard case .loaded(let containers) = model.state else {
            return .running
        }
        return containers.contains(where: \.needsAttention)
            ? .attention : .running
    }

    private var title: String {
        switch model.state {
        case .loading: "Loading"
        case .loaded: filter.title
        case .failed: "Offline"
        }
    }

    private var tint: Color {
        switch model.state {
        case .loading: .accentColor
        case .loaded: filter == .finished ? .gray : filter.color
        case .failed: .gray
        }
    }

    private var environmentName: some View {
        HStack(spacing: 6) {
            Image(
                systemName: environment.kind == .local
                    ? "laptopcomputer" : "cloud"
            )
            .symbolRenderingMode(.monochrome)
            .foregroundStyle(Color.lightBrand)
            .accessibilityHidden(true)
            Text(environment.name)
                .foregroundStyle(Color.cardSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(.footnote.weight(.medium))
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            placeholders
        case .loaded(let containers):
            list(of: containers)
        case .failed(let message, let reason):
            failure(message, reason)
        }
    }

    private func list(of containers: [Container]) -> some View {
        let groups = Dictionary(
            grouping: containers,
            by: { ContainerFilter($0) }
        )
        let shown = groups[filter, default: []]

        return LazyVStack(spacing: 4) {
            ContainerFilterBar(
                counts: groups.mapValues(\.count),
                selected: filter,
                select: { selected = $0 }
            )
            .padding(.bottom, 2)

            if shown.isEmpty {
                Text(containers.isEmpty ? "No containers" : filter.emptyText)
                    .font(.footnote)
                    .foregroundStyle(Color.cardSecondary)
                    .padding(.top, 12)
            }

            ForEach(shown) { container in
                NavigationLink {
                    ContainerDetailView(container: container, model: model)
                } label: {
                    ContainerRow(container: container)
                }
                .buttonStyle(CardButtonStyle())
            }

            if let updated = model.lastUpdated {
                Text("Updated \(updated, format: .dateTime.hour().minute())")
                    .font(.caption2)
                    .foregroundStyle(Color.cardSecondary)
                    .padding(.top, 6)
            }
        }
    }

    private var placeholders: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { _ in placeholder(height: 44) }
            }
            .padding(.bottom, 2)
            placeholder(height: 52)
            placeholder(height: 52).opacity(0.7)
            placeholder(height: 52).opacity(0.4)
        }
        .loadingPulse(true)
        .accessibilityElement()
        .accessibilityLabel("Loading containers")
    }

    private func placeholder(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.card)
            .frame(height: height)
    }

    private func failure(
        _ message: String,
        _ reason: ContainerListModel.FailureReason
    ) -> some View {
        VStack(spacing: 4) {
            Image(systemName: "wifi.slash")
                .font(.title)
                .foregroundStyle(Color.cardSecondary)
                .accessibilityHidden(true)
            Text("Can’t connect")
                .font(.headline)
            Text(
                reason == .unreachable
                    ? EnvironmentStatus(model.state, kind: environment.kind)
                        .footer ?? message
                    : message
            )
            .font(.footnote)
            .foregroundStyle(Color.cardSecondary)
            Button {
                reload()
            } label: {
                Text("Try again")
                    .font(.headline)
                    .foregroundStyle(Color.onStatus)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.lightBrand, in: .capsule)
            }
            .buttonStyle(CardButtonStyle())
            .padding(.horizontal, 24)
            .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
    }

    private func reload() {
        guard !isReloading else { return }
        isReloading = true
        Task {
            await model.load()
            isReloading = false
        }
    }
}

nonisolated struct MissingToken: LocalizedError {
    var errorDescription: String? {
        "Open WatchWhale on your iPhone to send the token."
    }
}
