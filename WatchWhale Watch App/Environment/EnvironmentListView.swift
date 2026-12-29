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
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack(path: $path) {
            List {
                if !store.environments.isEmpty {
                    Section {
                        ForEach(store.environments) { environment in
                            NavigationLink(value: environment.id) {
                                EnvironmentCard(environment: environment, store: store)
                                    .id(environment)
                            }
                        }
                    } header: {
                        Text("Environments")
                            .padding(.bottom, 8)
                    }
                }
            }
            .overlay {
                if store.environments.isEmpty {
                    ContentUnavailableView(
                        "No environments",
                        systemImage: "iphone",
                        description: Text(
                            "Add one in WatchWhale on your iPhone"
                        )
                    )
                }
            }
            .navigationTitle {
                Text("WatchWhale")
                    .foregroundStyle(Color.lightBrand)
            }
            .navigationBarTitleDisplayMode(.inline)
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
}

extension Color {
    static let lightBrand = Color(red: 0.5, green: 0.7, blue: 1)
}
