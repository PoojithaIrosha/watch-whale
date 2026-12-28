//
//  KeychainStoreTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import Foundation
import Testing

struct KeychainStoreTests {
    private let store = KeychainStore(service: "test-\(UUID().uuidString)")

    @Test func savesReplacesAndDeletes() throws {
        defer { try? store.deleteAll() }
        let id = UUID()

        #expect(try store.token(for: id) == nil)

        try store.save("first", for: id)
        #expect(try store.token(for: id) == "first")

        try store.save("second", for: id)
        #expect(try store.token(for: id) == "second")

        try store.deleteToken(for: id)
        #expect(try store.token(for: id) == nil)
        try store.deleteToken(for: id)
    }

    @Test func keepsTokensApart() throws {
        defer { try? store.deleteAll() }
        let mac = UUID()
        let server = UUID()

        try store.save("mac-token", for: mac)
        try store.save("server-token", for: server)
        try store.deleteToken(for: mac)

        #expect(try store.token(for: mac) == nil)
        #expect(try store.token(for: server) == "server-token")
    }
}
