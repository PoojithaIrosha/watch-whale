//
//  DockerClientTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation
import Testing
@testable import DockerKit

@Test func reportsUnauthorized() {
    #expect(throws: DockerClientError.unauthorized) {
        try DockerClient.containers(from: Data(), statusCode: 401)
    }
}

@Test func reportsUnexpectedStatus() {
    #expect(throws: DockerClientError.unexpectedStatus(500)) {
        try DockerClient.containers(from: Data(), statusCode: 500)
    }
}

@Test func decodesSuccessfulResponse() throws {
    let json = #"""
    [{
      "Id": "abc123", "Names": ["/web"], "State": "running",
      "Image": "nginx", "ImageID": "sha256:abc", "Command": "nginx",
      "Created": 1766500000, "Status": "Up 2 hours", "Ports": []
    }]
    """#
    let data = Data(json.utf8)
    let containers = try DockerClient.containers(from: data, statusCode: 200)
    
    #expect(containers.count == 1)
    #expect(containers.first?.displayName == "web")
}

@Test func clientRejectsUnsupportedCredential() async throws {
    let url = try #require(URL(string: "https://example.com:8443"))
    let environment = try DockerEnvironment(
        name: "Test", url: url,
        credential: .basic(username: "user", password: "fake"), trust: .system
    )
    let client = DockerClient(environment: environment)

    await #expect(throws: DockerClientError.notSupported) {
        try await client.containers()
    }
}
