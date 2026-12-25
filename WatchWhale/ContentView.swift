//
//  ContentView.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import SwiftUI

struct ContentView: View {
    let responder: MacAddressResponder
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        content
            .onChange(of: scenePhase, initial: true) {
                guard scenePhase == .active else { return }
                Task { await responder.refresh() }
            }
    }

    @ViewBuilder
    private var content: some View {
        if responder.isLooking {
            ProgressView("Looking for your Mac")
        } else if let address = responder.address {
            ContentUnavailableView("Mac found", systemImage: "checkmark.circle", description: Text(address))
        } else if let host = responder.host {
            ContentUnavailableView {
                Label("Can't find your Mac", systemImage: "wifi.exclamationmark")
            } description: {
                Text("Check that \(host) is on this Wi-Fi network and that WatchWhale has Local Network access in Settings.")
            } actions: {
                Button("Try again") {
                    Task { await responder.refresh() }
                }
            }
        } else {
            ContentUnavailableView("Open WatchWhale on your Watch", systemImage: "applewatch",
                                   description: Text("Keep this screen open while your Watch connects for the first time."))
        }
    }
}

#Preview {
    ContentView(responder: .shared)
}
