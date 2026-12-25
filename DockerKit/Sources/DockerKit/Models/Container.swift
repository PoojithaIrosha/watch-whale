//
//  Container.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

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
    public let labels: [String: String]?
    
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
        case labels = "Labels"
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
