//
//  Container.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

public enum ContainerState: String, Decodable, Sendable {
    case created, running, paused, restarting, removing, exited, dead, unknown
    
    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ContainerState(rawValue: raw) ?? .unknown
    }
}

public struct Container: Decodable, Identifiable, Sendable {
    public let id: String
    public let names: [String]
    public let state: ContainerState
    public let image: String
    public let imageId: String
    public let command: String
    public let created: Date
    public let status: String
    public let ports: [ContainerPort]
    
    enum CodingKeys: String, CodingKey {
        case id = "Id"
        case names = "Names"
        case state = "State"
        case image = "Image"
        case imageId = "ImageID"
        case command = "Command"
        case ports = "Ports"
        case created = "Created"
        case status = "Status"
    }
    
    public var displayName: String {
        guard let name = names.first else {
            return String(id.prefix(12))
        }
        return name.hasPrefix("/") ? String(name.dropFirst()) : name
    }
    
    public static func decodeList(from data: Data) throws -> [Container] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode([Container].self, from: data)
    }
}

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
