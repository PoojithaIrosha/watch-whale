//
//  SavedEnvironment.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation

public enum EnvironmentKind: Equatable, Sendable {
    case local
    case remote

    public init(url: URL) {
        if url.host()?.lowercased().hasSuffix(".local") == true {
            self = .local
        } else {
            self = .remote
        }
    }
}

public struct SavedEnvironment: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var url: URL
    public var certificate: Data?
    public internal(set) var tokenVersion: UUID?
    public var kind: EnvironmentKind {
        EnvironmentKind(url: url)
    }

    public init(id: UUID = UUID(), name: String, url: URL, certificate: Data?) {
        self.id = id
        self.name = name
        self.url = url
        self.certificate = certificate
    }
}
