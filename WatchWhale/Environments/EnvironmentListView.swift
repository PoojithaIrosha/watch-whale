//
//  EnvironmentListView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import SwiftUI

struct EnvironmentListView: View {
    let store: EnvironmentStore
    @State private var errorMessage: String?
    @State private var isAdding = false
    @State private var editing: SavedEnvironment?
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(store.environments) { environment in
                    Button {
                        editing = environment
                    } label: {
                        EnvironmentRow(environment: environment)
                    }.foregroundStyle(Color.primary)
                    
                }.onDelete { offsets in
                    let selected = offsets.map { store.environments[$0] }
                    perform {
                        try selected.forEach { saved in
                            try store.delete(saved)
                        }
                    }
                }.onMove { source, destination in
                    perform {
                        try store.move(from: source, to: destination)
                    }
                }
            }
            .overlay {
                if store.environments.isEmpty {
                    ContentUnavailableView(
                        "No environments yet",
                        systemImage: "server.rack",
                        description: Text("Tap + to add your Mac or a remote")
                    )
                }
            }
            .navigationTitle("Environments")
            .navigationSubtitle("Manage Environments")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add", systemImage: "plus") { add() }
                }
            }
            .alert(
                "Something went wrong",
                isPresented: .constant(errorMessage != nil)
            ) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .sheet(isPresented: $isAdding) {
                EnvironmentFormView(store: store)
            }.sheet(item: $editing) { environment in
                EnvironmentFormView(store: store, existing: environment)
            }
        }
    }

    private func add() {
        isAdding = true
    }

    private func editSample() {

    }

    private func perform(_ action: () throws -> Void) {
        do {
            try action()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
