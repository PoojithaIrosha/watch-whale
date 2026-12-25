//
//  ContainerSorting.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//
import Foundation

extension Container {
    // Lower numbers appear higher in the list.
    var urgency: Int {
       if health == .unhealthy || state == .dead { return 1 }
       if state == .exited || state == .restarting { return 2 }
       if health == .starting { return 3 }
       return 0
   }
}

extension [Container] {
    public func problemsFirst() -> [Container] {
        sorted {
            ($0.urgency, $0.displayName) < ($1.urgency, $1.displayName)
        }
    }
}
