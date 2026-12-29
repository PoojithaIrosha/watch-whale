import Foundation
import Testing
@testable import DockerKit

struct LastResultStoreTests {
    private let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
    private var store: LastResultStore { LastResultStore(folder: folder) }

    private func makeEnvironment() throws -> SavedEnvironment {
        SavedEnvironment(
            name: "Test",
            url: try #require(URL(string: "https://my-mac.local:8443")),
            certificate: nil
        )
    }

    private func makeResult(for environment: SavedEnvironment) throws -> LastResult {
        let json = """
            [{
                "Id": "abc", "Names": ["/shop-web-1"], "State": "exited",
                "Image": "web:1", "ImageID": "sha256:1",
                "Command": "serve --password=command-secret",
                "Created": 1700000000, "Status": "Exited (1) 2 hours ago",
                "Ports": [{"PrivatePort": 80, "PublicPort": 8080, "Type": "tcp"}],
                "Labels": {
                    "com.docker.compose.project": "shop",
                    "com.docker.compose.service": "web",
                    "api.key": "label-secret"
                }
            }]
            """
        return LastResult(
            date: Date(timeIntervalSince1970: 1_800_000_000),
            url: environment.url,
            containers: try Container.decodeList(from: Data(json.utf8))
        )
    }

    @Test func survivesRestart() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let environment = try makeEnvironment()
        try store.save(makeResult(for: environment), for: environment.id)

        let loaded = try #require(LastResultStore(folder: folder).load(for: environment))
        let container = try #require(loaded.containers.first)
        #expect(loaded.date == Date(timeIntervalSince1970: 1_800_000_000))
        #expect(container.shortName == "web")
        #expect(container.project == "shop")
        #expect(container.needsAttention)
        #expect(container.created == Date(timeIntervalSince1970: 1_700_000_000))
        #expect(container.ports.first?.publicPort == 8080)
    }

    @Test func leavesSecretsOutOfTheFile() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let environment = try makeEnvironment()
        try store.save(makeResult(for: environment), for: environment.id)

        let file = folder.appending(path: "\(environment.id.uuidString).json")
        let text = try String(contentsOf: file, encoding: .utf8)
        #expect(!text.contains("secret"))
    }

    @Test func ignoresAndRemovesResultsOfAnotherAddress() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let original = try makeEnvironment()
        try store.save(makeResult(for: original), for: original.id)
        var moved = original
        moved.url = try #require(URL(string: "https://other.example.com"))

        #expect(store.load(for: moved) == nil)
        store.removeAll(except: [moved])
        #expect(store.load(for: original) == nil)
    }

    @Test func removesOnlyDeletedEnvironments() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let kept = try makeEnvironment()
        let deleted = try makeEnvironment()
        try store.save(makeResult(for: kept), for: kept.id)
        try store.save(makeResult(for: deleted), for: deleted.id)

        store.removeAll(except: [kept])
        #expect(store.load(for: kept) != nil)
        #expect(store.load(for: deleted) == nil)
    }
}
