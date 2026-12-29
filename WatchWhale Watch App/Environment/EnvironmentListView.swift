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
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.environments.isEmpty {
                    emptyView
                } else {
                    cards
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
                        Button("Reload", systemImage: "arrow.clockwise") {
                            reloads += 1
                        }
                        .symbolEffect(.rotate, value: reloads)
                    }
                }
            }
            .containerBackground(
                Color.accentColor.gradient.opacity(0.3),
                for: .navigation
            )
            .navigationDestination(for: UUID.self) { id in
                if let environment = store.environments.first(where: {
                    $0.id == id
                }) {
                    ContainerListView(environment: environment, store: store)
                }
            }
        }
        .id(stackID)
        .onChange(of: scenePhase) {
            if scenePhase == .background, !path.isEmpty {
                path = []
                stackID = UUID()
            }
        }
    }

    private var cards: some View {
        ScrollView {
            VStack(spacing: 6) {
                ForEach(store.environments) { environment in
                    NavigationLink(value: environment.id) {
                        EnvironmentCard(
                            environment: environment,
                            store: store,
                            isLarge: store.environments.count == 1,
                            reloads: reloads
                        )
                        .id(environment)
                    }
                    .buttonStyle(CardButtonStyle())
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, 4)
        }
        .scrollTargetBehavior(.viewAligned(limitBehavior: .alwaysByOne))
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
    }
}
