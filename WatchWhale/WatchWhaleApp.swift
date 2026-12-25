//
//  WatchWhaleApp.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import SwiftUI

@main
struct WatchWhaleApp: App {
    private let responder = MacAddressResponder.shared

    init() {
        responder.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(responder: responder)
        }
    }
}
