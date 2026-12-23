//
//  ContentView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        HStack {
            Image(systemName: "star")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, Poojitha!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
