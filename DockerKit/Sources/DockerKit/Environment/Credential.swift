//
//  Credential.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

public enum Credential: Sendable {
    case bearer(token: String)
    case basic(username: String, password: String)
    case clientCertificate(identityName: String)
}
