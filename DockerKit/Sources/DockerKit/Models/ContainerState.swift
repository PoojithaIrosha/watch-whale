//
//  ContainerState.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

public enum ContainerState: String, Decodable, Sendable {
    case created, running, paused, restarting, removing, exited, dead, unknown
    
    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ContainerState(rawValue: raw) ?? .unknown
    }
}
