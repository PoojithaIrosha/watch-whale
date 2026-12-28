//
//  SavedEnvironmentTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation
import Testing
@testable import DockerKit

private func makeEnvironment(_ address: String) throws -> SavedEnvironment {
    SavedEnvironment(
        name: "Test",
        url: try #require(URL(string: address)),
        certificate: nil
    )
}

@Test func survivesSavingAndLoading() throws {
    let original = try makeEnvironment("https://my-mac.local:8443")
    let data = try JSONEncoder().encode(original)
    let loaded = try JSONDecoder().decode(SavedEnvironment.self, from: data)
    #expect(loaded == original)
}

@Test func worksOutLocalOrRemote() throws {
    #expect(try makeEnvironment("https://My-Mac.LOCAL:8443").kind == .local)
    #expect(try makeEnvironment("https://docker.example.com").kind == .remote)
    #expect(try makeEnvironment("https://my.local.example.com").kind == .remote)
}
