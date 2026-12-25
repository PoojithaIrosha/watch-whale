//
//  DockerEnvironment.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//
import Foundation

public enum DockerEnvironmentError: Error, Equatable {
    case insecureURL
}

public struct DockerEnvironment: Sendable {
    public let name: String
    public let url: URL
    public let credential: Credential
    public let trust: TrustPolicy
    public let serverName: String?
    
    public init(name: String, url: URL, credential: Credential, trust: TrustPolicy) throws {
        guard url.scheme?.lowercased() == "https" else {
            throw DockerEnvironmentError.insecureURL
        }
        self.name = name
        self.url = url
        self.credential = credential
        self.trust = trust
        self.serverName = url.host()
    }

    private init(_ original: DockerEnvironment, url: URL) {
        name = original.name
        self.url = url
        credential = original.credential
        trust = original.trust
        serverName = original.serverName
    }

    public func connecting(to address: String) -> DockerEnvironment {
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.host = address
        guard let url = components?.url else { return self }
        return DockerEnvironment(self, url: url)
    }
}
