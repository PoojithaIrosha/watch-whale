//
//  ContainerGroup.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

public struct ContainerGroup: Identifiable, Sendable {
    public let name: String
    public let containers: [Container]
    public var id: String { name }
}

extension [Container] {
    public func groupedByProject() -> [ContainerGroup] {
        let groups = Dictionary(grouping: self, by: \.project)
        let projects = groups.keys.compactMap(\.self)
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
            .map { ContainerGroup(name: $0, containers: groups[$0, default: []].problemsFirst()) }
        guard let others = groups[nil] else { return projects }
        return projects + [ContainerGroup(name: "Other", containers: others.problemsFirst())]
    }
}
