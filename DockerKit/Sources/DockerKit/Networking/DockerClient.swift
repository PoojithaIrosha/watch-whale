//
//  DockerClient.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

public struct DockerClient: Sendable {
    
    private let environment: DockerEnvironment
    private let session: URLSession
    
    public init(environment: DockerEnvironment) {
        self.environment = environment
        
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        
        self.session = URLSession(
            configuration: configuration,
            delegate: TrustDelegate(policy: environment.trust, serverName: environment.serverName),
            delegateQueue: nil
        )
    }
    
    public func containers() async throws -> [Container] {
        let request = try environment.containersRequest()
        let (data, response) = try await session.data(for: request)
        
        guard let http = response as? HTTPURLResponse else {
            throw DockerClientError.invalidResponse
        }
        
        return try Self.containers(from: data, statusCode: http.statusCode)
    }
    
    static func containers(from data: Data, statusCode: Int) throws -> [Container] {
        switch statusCode {
        case 200:
            return try Container.decodeList(from: data)
        case 401:
            throw DockerClientError.unauthorized
        default:
            throw DockerClientError.unexpectedStatus(statusCode)
        }
    }
}
