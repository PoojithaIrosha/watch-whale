import Foundation
import Testing
@testable import DockerKit

@Test func decodesSavedContainers() throws {
    let url = try #require(Bundle.module.url(forResource: "containers", withExtension: "json"))
    let containers = try Container.decodeList(from: Data(contentsOf: url))
    
    containers.forEach { c in
        print(c.image, c.ports)
    }
    
    #expect(!containers.isEmpty)
    #expect(containers.allSatisfy { !$0.displayName.hasPrefix("/") })
    #expect(containers.allSatisfy { !$0.image.isEmpty && !$0.status.isEmpty })
    #expect(containers.allSatisfy { $0.created.timeIntervalSince1970 > 0 })
}

@Test func unknownStateFallsBack() throws {
    let states = try JSONDecoder().decode([ContainerState].self, from: Data(#"["hibernating"]"#.utf8))
    #expect(states == [.unknown])
}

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

@Test func loadsCACertificate() throws {
    let url = try #require(Bundle.module.url(forResource: "local-ca", withExtension: "der"))
    let data = try Data(contentsOf: url)

    #expect(TrustDelegate.certificate(from: data) != nil)
}

@Test func rejectsInvalidCertificate() {
    let data = Data("not a certificate".utf8)

    #expect(TrustDelegate.certificate(from: data) == nil)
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
