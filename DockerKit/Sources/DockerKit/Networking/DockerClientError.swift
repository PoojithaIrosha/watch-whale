//
//  DockerClientError.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

public enum DockerClientError: Error, Equatable {
    case notSupported
    case unauthorized
    case unexpectedStatus(Int)
    case invalidResponse
}
