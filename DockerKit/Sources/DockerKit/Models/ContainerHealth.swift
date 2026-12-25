//
//  ContainerHealth.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//
import Foundation

public enum ContainerHealth: Sendable {
    case healthy, unhealthy, starting, notConfigured
    
    init(status: String) {
       if status.contains("(healthy)") {
           self = .healthy
       } else if status.contains("(unhealthy)") {
           self = .unhealthy
       } else if status.contains("(health: starting)") {
           self = .starting
       } else {
           self = .notConfigured
       }
    }
}

extension Container {
    public var health: ContainerHealth {
        ContainerHealth(status: status)
    }
}
