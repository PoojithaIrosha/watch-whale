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
    func makeClient(ca: String, token: String, host: String? = nil, address: String? = nil) throws -> DockerClient {
        let host = host ?? variables["GATEWAY_HOST"] ?? "localhost"
        let url = try #require(URL(string: "https://\(host):8443"))
        let caURL = try #require(Bundle.module.url(forResource: ca, withExtension: "der"))

        let environment = try DockerEnvironment(
            name: "Live", url: url,
            credential: .bearer(token: token),
            trust: .pinned(certificate: try Data(contentsOf: caURL))
        )
        return DockerClient(environment: address.map(environment.connecting(to:)) ?? environment)
    }

    @Test func listsContainers() async throws {
        let client = try makeClient(ca: "local-ca", token: variables["GATEWAY_TOKEN"] ?? "")
        let containers = try await client.containers()
        #expect(!containers.isEmpty)
    }

    @Test func listsContainersByAddress() async throws {
        let host = try #require(variables["GATEWAY_HOST"])
        let address = try #require(await HostResolver.ipv4Address(of: host))
        let client = try makeClient(ca: "local-ca", token: variables["GATEWAY_TOKEN"] ?? "", address: address)
        #expect(try await !client.containers().isEmpty)
    }

    @Test func rejectsWrongServerName() async throws {
        let address = try #require(await HostResolver.ipv4Address(of: variables["GATEWAY_HOST"] ?? "localhost"))
        let client = try makeClient(ca: "local-ca", token: "fake-token", host: "other-mac.local", address: address)
        do {
            _ = try await client.containers()
            Issue.record("Accepted a certificate for a different name")
        } catch let error as URLError {
            #expect(error.code == .cancelled)
        }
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
