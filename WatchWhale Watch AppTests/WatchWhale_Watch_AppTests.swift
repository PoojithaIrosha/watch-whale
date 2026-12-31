//
//  WatchWhale_Watch_AppTests.swift
//  WatchWhale Watch AppTests
//
//  Created by Poojitha Irosha on 2026-12-22.
//

import DockerKit
import Foundation
import Testing
@testable import WatchWhale_Watch_App

@MainActor
struct WatchWhale_Watch_AppTests {
    @Test(arguments: [
        (URLError.Code.cannotFindHost, "Can’t find this address"),
        (.dnsLookupFailed, "Can’t find this address"),
        (.cannotConnectToHost, "Can’t connect"),
        (.timedOut, "Can’t connect"),
    ])
    func explainsFailure(code: URLError.Code, expected: String) async throws {
        let environment = SavedEnvironment(
            name: "Test",
            url: try #require(URL(string: "https://docker.example.com")),
            certificate: nil
        )
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let model = ContainerListModel(
            environment: environment,
            results: LastResultStore(folder: folder)
        ) { throw URLError(code) }

        await model.load()

        #expect(EnvironmentStatus(model.state, kind: .remote).line == expected)
    }

    @Test func showsStoppedContainerAsRoutine() throws {
        let json = """
            [{"Id":"1","Names":["/a"],"State":"exited","Image":"i","ImageID":"i",
              "Command":"c","Created":1,"Status":"Exited (143) 2 hours ago","Ports":[]}]
            """
        let container = try #require(try Container.decodeList(from: Data(json.utf8)).first)
        let style = StatusStyle(container)

        #expect(style.title == "Stopped")
        #expect(style.color == .cardSecondary)
        #expect(ContainerFilter(container) == .finished)
    }
}
