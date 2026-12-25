//
//  DockerEnvironmentTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation
import Testing
@testable import DockerKit

@Test func rejectsPlainHTTP() throws {
    let url = try #require(URL(string: "http://example.com:8443"))

    #expect(throws: DockerEnvironmentError.insecureURL) {
        try DockerEnvironment(
            name: "Test",
            url: url,
            credential: .bearer(token: "fake-token"),
            trust: .system
        )
    }
}

@Test func acceptsHttps() throws {
    let url = try #require(URL(string: "https://example.com:8443"))

    let environment = try DockerEnvironment(
        name: "Test",
        url: url,
        credential: .bearer(token: "fake-token"),
        trust: .system
    )
    
    #expect(environment.name == "Test")
}

@Test func buildsContainersRequest() throws {
    let url = try #require(URL(string: "https://example.com:8443"))
    let environment = try DockerEnvironment(
        name: "Test", url: url,
        credential: .bearer(token: "fake-token"), trust: .system
    )

    let request = try environment.containersRequest()

    #expect(request.url?.absoluteString == "https://example.com:8443/containers/json?all=true")
    #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer fake-token")
}

@Test func rejectsBasicForNow() throws {
    let url = try #require(URL(string: "https://example.com:8443"))
    let environment = try DockerEnvironment(name: "Test", url: url,
                                            credential: .basic(username: "Hello", password: "World"),
                                            trust: .system)

    #expect(throws: DockerClientError.notSupported) {
        try environment.containersRequest()
    }
}

@Test func connectsToAddressButKeepsServerName() throws {
    let url = try #require(URL(string: "https://my-mac.local:8443"))
    let environment = try DockerEnvironment(
        name: "Test", url: url,
        credential: .bearer(token: "fake-token"), trust: .system
    ).connecting(to: "192.168.1.20")

    #expect(environment.url.absoluteString == "https://192.168.1.20:8443")
    #expect(environment.serverName == "my-mac.local")
}
