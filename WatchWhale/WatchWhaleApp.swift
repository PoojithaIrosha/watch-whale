//
//  WatchWhaleApp.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import SwiftUI
import DockerKit

@main
struct WatchWhaleApp: App {
    private let responder = MacAddressResponder.shared
    private let store = Result {
        try EnvironmentStore(fileURL: .applicationSupportDirectory.appending(path: "environments.json"),
                             keychain: KeychainStore(service: "com.poojithairosha.WatchWhale.tokens"))
    }
    
    
    init() {
        responder.start()
    }

    var body: some Scene {
        WindowGroup {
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
}


