//
//  ContentView.swift
//  WatchWhale Watch App
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import DockerKit
import SwiftUI

struct ContentView: View {
    let store: Result<EnvironmentStore, Error>

    var body: some View {
        switch store {
        case .success(let store):
            EnvironmentListView(store: store)
        case .failure(let error):
            ContentUnavailableView(
                "Can't open your environments",
                systemImage: "exclamationmark.triangle",
                description: Text(error.localizedDescription)
            )
        }
    }
}
