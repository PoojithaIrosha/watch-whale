//
//  EnvironmentStoreTests.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import Foundation
import Testing

@MainActor
struct EnvironmentStoreTests {
    private let keychain = KeychainStore(service: "test-\(UUID().uuidString)")
    private let fileURL = URL.temporaryDirectory
        .appending(path: UUID().uuidString)
        .appending(path: "environments.json")

    private func makeEnvironment() throws -> SavedEnvironment {
        SavedEnvironment(
            name: "My Mac",
            url: try #require(URL(string: "https://my-mac.local:8443")),
            certificate: nil
        )
    }

    @Test func survivesRestartWithoutTokenInFile() throws {
        defer { try? keychain.deleteAll() }
        let environment = try makeEnvironment()
        let store = try EnvironmentStore(fileURL: fileURL, keychain: keychain)
        try store.save(environment, token: "secret-token")

        let reopened = try EnvironmentStore(fileURL: fileURL, keychain: keychain)
        #expect(reopened.environments == store.environments)
        #expect(reopened.environments.map(\.id) == [environment.id])
        #expect(try keychain.token(for: environment.id) == "secret-token")

        let text = try String(contentsOf: fileURL, encoding: .utf8)
        #expect(!text.contains("secret-token"))
    }

    @Test func savingAgainReplaces() throws {
        defer { try? keychain.deleteAll() }
        var environment = try makeEnvironment()
        let store = try EnvironmentStore(fileURL: fileURL, keychain: keychain)
        try store.save(environment, token: "old")
        environment.name = "Renamed"
        try store.save(environment, token: "new")

        #expect(store.environments.map(\.id) == [environment.id])
        #expect(store.environments.map(\.name) == ["Renamed"])
        #expect(try keychain.token(for: environment.id) == "new")
    }

    @Test func deletingRemovesTheToken() throws {
        defer { try? keychain.deleteAll() }
        let environment = try makeEnvironment()
        let store = try EnvironmentStore(fileURL: fileURL, keychain: keychain)
        try store.save(environment, token: "secret-token")
        try store.delete(environment)

        #expect(store.environments.isEmpty)
        #expect(try keychain.token(for: environment.id) == nil)
    }

    @Test func clearsLeftoverTokens() throws {
        defer { try? keychain.deleteAll() }
        let id = UUID()
        try keychain.save("leftover", for: id)
        _ = try EnvironmentStore(fileURL: fileURL, keychain: keychain)

        #expect(try keychain.token(for: id) == nil)
    }
    
    @Test func replacingRemovesOldTokens() throws {
        defer { try? keychain.deleteAll() }
        let environment = try makeEnvironment()
        let store = try EnvironmentStore(fileURL: fileURL, keychain: keychain)

        try store.save(environment, token: "one")
        let list = store.environments
        try store.replaceAll(with: list)
        #expect(try keychain.token(for: environment.id) == "one")

        try store.save(environment, token: "two")
        try store.replaceAll(with: list)
        #expect(try keychain.token(for: environment.id) == nil)
    }
}
