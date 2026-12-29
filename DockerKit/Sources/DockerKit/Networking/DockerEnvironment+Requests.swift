//
//  DockerEnvironment+Requests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

extension DockerEnvironment {
    func containersRequest() throws -> URLRequest {
        try request(
            url.appending(path: "containers/json")
                .appending(queryItems: [
                    URLQueryItem(name: "all", value: "true")
                ])
        )
    }
    
    func detailsRequest(id: String) throws -> URLRequest {
        try request(
            url.appending(path: "containers/\(id)/json")
        )
    }

    private func request(_ url: URL) throws -> URLRequest {
        var request = URLRequest(url: url)
        switch credential {
        case .bearer(let token):
            request.setValue(
                "Bearer \(token)",
                forHTTPHeaderField: "Authorization"
            )
        case .basic, .clientCertificate:
            throw DockerClientError.notSupported
        }
        return request
    }
}
