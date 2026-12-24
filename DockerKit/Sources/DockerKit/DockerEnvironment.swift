//
//  DockerEnvironment.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//
import Foundation

public enum Credential: Sendable {
    case bearer(token: String)
    case basic(username: String, password: String)
    case clientCertificate(identityName: String)
}

public enum TrustPolicy: Sendable {
    case system
    case pinned(certificate: Data)
}

public enum DockerEnvironmentError: Error, Equatable {
    case insecureURL
}

public struct DockerEnvironment: Sendable {
    public let name: String
    public let url: URL
    public let credential: Credential
    public let trust: TrustPolicy
    
    public init(name: String, url: URL, credential: Credential, trust: TrustPolicy) throws {
        guard url.scheme?.lowercased() == "https" else {
            throw DockerEnvironmentError.insecureURL
        }
        self.name = name
        self.url = url
        self.credential = credential
        self.trust = trust
    }
}
