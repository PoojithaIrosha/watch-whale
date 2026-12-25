//
//  TrustPolicy.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

public enum TrustPolicy: Sendable {
    case system
    case pinned(certificate: Data)
}
