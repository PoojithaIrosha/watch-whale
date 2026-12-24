//
//  ContentView.swift
//  WatchWhale Watch App
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import SwiftUI
import DockerKit

struct ContentView: View {
    var body: some View {
        VStack {
            HStack {
                Image(systemName: "star")
                    .imageScale(.large)
                    .foregroundStyle(.tint)
                Text("Hello, WatchWhale!")
            }
            Text((try? DebugEnvironment.make())?.name ?? "Setup failed")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
