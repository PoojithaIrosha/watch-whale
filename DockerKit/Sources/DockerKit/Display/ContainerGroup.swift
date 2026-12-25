//
//  ContainerGroup.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

public struct ContainerGroup: Identifiable, Sendable {
    public let name: String
    public let containers: [Container]
    public var id: String { name }
}

extension [Container] {
    public func groupedByProject() -> [ContainerGroup] {
        Dictionary(grouping: self) { $0.project ?? "Other" }
            .map { ContainerGroup(name: $0.key, containers: $0.value.problemsFirst()) }
            .sorted { $0.name < $1.name }
    }
}
