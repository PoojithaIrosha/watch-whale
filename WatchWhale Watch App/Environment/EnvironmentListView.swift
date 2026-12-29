//
//  EnvironmentListView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-29.
//

import DockerKit
import SwiftUI

struct EnvironmentListView: View {
    let store: EnvironmentStore
    @State private var path: [UUID] = []
    @State private var stackID = UUID()
    @State private var reloads = 0
    @State private var isSearching = false
    @State private var selection: UUID?
    @State private var models = ContainerListModels()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.environments.isEmpty {
                    emptyView
                } else {
                    pages
                }
            }
            .navigationTitle {
                Text("WatchWhale")
                    .foregroundStyle(Color.lightBrand)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !store.environments.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        toolbarButtons
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let environment = store.environments.first(where: {
                    $0.id == id
                }) {
                    ContainerListView(
                        environment: environment,
                        model: models.model(for: environment, store: store)
                    )
                    .id(environment)
                }
            }
        }
        .id(stackID)
        .sheet(isPresented: $isSearching) {
            EnvironmentSearchView(store: store, models: models) { id in
                selection = id
            }
        }
        .onChange(of: store.environments, initial: true) {
            models.removeAll(except: store.environments)
        }
        .onChange(of: scenePhase) {
            if scenePhase != .active { models.cancelAll() }
            if scenePhase == .background, !path.isEmpty {
                path = []
                stackID = UUID()
            }
        }
    }

    private var toolbarButtons: some View {
        HStack(spacing: 4) {
            Button {
                isSearching = true
            } label: {
                toolbarIcon("magnifyingglass")
            }
            .accessibilityLabel("Search environments")

            Button {
                reloads += 1
                models.reloadAll(store.environments, store: store)
            } label: {
                toolbarIcon("arrow.clockwise")
                    .symbolEffect(.rotate, value: reloads)
            }
            .accessibilityLabel("Reload")
        }
        .buttonStyle(CardButtonStyle())
    }

    private func toolbarIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(.white.opacity(0.15), in: .circle)
            .contentShape(.circle)
    }

    private var background: some ShapeStyle {
        Color.accentColor.gradient.opacity(0.3)
    }

    private var pages: some View {
        let environments = store.environments
        let ids = environments.map(\.id)

        return TabView(selection: $selection) {
            ForEach(environments) { environment in
                NavigationLink(value: environment.id) {
                    EnvironmentCard(
                        environment: environment,
                        position: position(of: environment.id, in: ids),
                        model: models.model(for: environment, store: store)
                    )
                    .id(environment)
                }
                .buttonStyle(CardButtonStyle())
                .padding(.horizontal, ids.count > 1 ? 8 : 4)
                .frame(maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(.container, edges: .bottom)
                .containerBackground(background, for: .tabView)
                .tag(environment.id as UUID?)
            }
        }
        .tabViewStyle(.verticalPage)
        .sensoryFeedback(trigger: selection) { old, new in
            old != nil && new != nil ? .selection : nil
        }
        .onChange(of: ids, initial: true) {
            if selection.map(ids.contains) != true { selection = ids.first }
        }
    }

    private func position(of id: UUID, in ids: [UUID]) -> String? {
        guard ids.count > 1, let index = ids.firstIndex(of: id) else {
            return nil
        }
        return "\(index + 1) of \(ids.count)"
    }

    private var emptyView: some View {
        ScrollView {
            VStack(spacing: 6) {
                Image(.whaleTail)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72)
                    .foregroundStyle(Color.lightBrand)
                    .accessibilityHidden(true)
                    .padding(.bottom, 4)
                Text("No environments")
                    .font(.headline)
                Text("Add one in WatchWhale on your iPhone")
                    .font(.footnote)
                    .foregroundStyle(Color.cardSecondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
        }
        .containerBackground(background, for: .navigation)
    }
}
