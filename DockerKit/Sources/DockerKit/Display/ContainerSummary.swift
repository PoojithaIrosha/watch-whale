//
//  ContainerSummary.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

public struct ContainerSummary: Sendable {
    public let running: Int
    public let unhealthy: Int

    public init(containers: [Container]) {
        running = containers.filter { $0.state == .running }.count
        unhealthy = containers.filter { $0.health == .unhealthy }.count
    }

    public var text: String {
        if unhealthy == 0 { return "\(running) running" }
        return "\(running) running, \(unhealthy) unhealthy"
    }
}
