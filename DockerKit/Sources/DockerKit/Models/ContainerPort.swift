//
//  ContainerPort.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

public struct ContainerPort: Decodable, Sendable {
    public let ip: String?
    public let privatePort: Int
    public let publicPort: Int?
    public let type: String
    
    enum CodingKeys: String, CodingKey {
        case ip = "IP"
        case privatePort = "PrivatePort"
        case publicPort = "PublicPort"
        case type = "Type"
    }
}
