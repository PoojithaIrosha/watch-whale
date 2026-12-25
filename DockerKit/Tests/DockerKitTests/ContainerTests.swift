//
//  ContainerTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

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
