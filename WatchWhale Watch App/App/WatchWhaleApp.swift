//
//  WatchWhaleApp.swift
//  WatchWhale Watch App
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import DockerKit
import SwiftUI

@main
struct WatchWhale_Watch_AppApp: App {
    private let store = Result {
        try EnvironmentStore(
            fileURL: .applicationSupportDirectory.appending(
                path: "environments.json"
            ),
            keychain: KeychainStore(
                service: "com.poojithairosha.WatchWhale.tokens"
            )
        )
    }

    init() {
        switch store {
        case .success(let store): MacAddressFinder.shared.start(saving: store)
        case .failure(let error): print(error)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
