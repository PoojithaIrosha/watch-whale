//
//  LiveGatewayTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation
import Testing
@testable import DockerKit

private let variables = ProcessInfo.processInfo.environment

@Suite(.enabled(if: variables["GATEWAY_TOKEN"] != nil))
struct LiveGatewayTests {
    func makeClient(ca: String, token: String) throws -> DockerClient {
        let host = variables["GATEWAY_HOST"] ?? "localhost"
        let url = try #require(URL(string: "https://\(host):8443"))
        let caURL = try #require(Bundle.module.url(forResource: ca, withExtension: "der"))

        return DockerClient(environment: try DockerEnvironment(
            name: "Live", url: url,
            credential: .bearer(token: token),
            trust: .pinned(certificate: try Data(contentsOf: caURL))
        ))
    }

    @Test func listsContainers() async throws {
        let client = try makeClient(ca: "local-ca", token: variables["GATEWAY_TOKEN"] ?? "")
        let containers = try await client.containers()
        #expect(!containers.isEmpty)
    }

    @Test func rejectsWrongCA() async throws {
        let client = try makeClient(ca: "other-ca", token: "fake-token")
        do {
            _ = try await client.containers()
            Issue.record("Connected to a server signed by a different CA")
        } catch let error as URLError {
            #expect(error.code == .cancelled)
        }
    }
    
    @Test func rejectWrongToken() async throws {
        let client = try makeClient(ca: "local-ca", token: "fake-token")
     
        await #expect(throws: DockerClientError.unauthorized) {
                try await client.containers()
        }
    }
}
