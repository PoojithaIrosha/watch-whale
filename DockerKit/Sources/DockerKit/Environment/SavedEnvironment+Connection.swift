//
//  SavedEnvironment+Connection.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

extension SavedEnvironment {
    public func connection(token: String) throws -> DockerEnvironment {

        let trust: TrustPolicy

        if let certificate {
            trust = .pinned(certificate: certificate)
        } else {
            trust = .system
        }

        return try DockerEnvironment(
            name: name,
            url: url,
            credential: .bearer(token: token),
            trust: trust
        )
    }
}
