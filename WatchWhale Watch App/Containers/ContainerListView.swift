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
                .symbolEffect(.rotate, isActive: isReloading || model.isChecking)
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
        return containers?.contains(where: \.needsAttention) == true
            ? .attention : .running
    }

    private var containers: [Container]? {
        if case .loaded(let containers) = model.state { return containers }
        switch model.lastFailure {
        case nil, .nameNotFound, .unreachable, .offline: return model.lastResult?.containers
        case .token, .other: return nil
        }
    }

    private var isOffline: Bool { model.lastFailure != nil }

    private var oldResult: LastResult? {
        guard let last = model.lastResult else { return nil }
        let isOld = Date.now.timeIntervalSince(last.date) > 60
        return isOffline || isOld ? last : nil
    }

    private var isLoading: Bool {
        if case .loading = model.state { return true }
        return false
    }

    private var title: String {
        if containers == nil && isLoading { return "Loading" }
        return isOffline ? "Offline" : filter.title
    }

    private var tint: Color {
        if containers == nil && isLoading { return .accentColor }
        return isOffline || filter == .finished ? .gray : filter.color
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
        if let containers {
            if model.lastFailure == .nameNotFound {
                Text("Can’t find this address")
                    .font(.caption2)
                    .foregroundStyle(Color.cardSecondary)
            }
            if let oldResult { timeLine(oldResult) }
            list(of: containers)
                .saturation(isOffline ? 0.5 : 1)
                .opacity(isOffline ? 0.85 : 1)
        } else if case .failed(let message, let reason) = model.state {
            failure(message, reason)
        } else {
            placeholders
        }
    }

    private func timeLine(_ last: LastResult) -> some View {
        HStack(spacing: 4) {
            Image(systemName: isOffline ? "wifi.slash" : "clock")
                .accessibilityLabel(isOffline ? "Can’t connect" : "Checking")
            Text("Last seen \(last.timeText)")
        }
        .font(.caption2)
        .foregroundStyle(Color.cardSecondary)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .accessibilityElement(children: .combine)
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

            ForEach(shown.groupedByProject()) { group in
                ProjectHeader(group: group)

                ForEach(group.containers) { container in
                    NavigationLink {
                        ContainerDetailView(
                            container: container,
                            model: model,
                            lastSeen: oldResult
                        )
                    } label: {
                        ContainerRow(container: container)
                    }
                    .buttonStyle(CardButtonStyle())
                }
            }

            if oldResult == nil, let last = model.lastResult {
                Text("Updated \(last.timeText)")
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
        let status = EnvironmentStatus(model.state, kind: environment.kind)
        let usesFooter = reason == .unreachable || reason == .nameNotFound

        return VStack(spacing: 4) {
            Image(systemName: "wifi.slash")
                .font(.title)
                .foregroundStyle(Color.cardSecondary)
                .accessibilityHidden(true)
            Text(status.line)
                .font(.headline)
            Text(usesFooter ? status.footer ?? message : message)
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
