//
//  DockerEnvironment+Requests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation

extension DockerEnvironment {
    func containersRequest() throws -> URLRequest {
        let url = url.appending(path: "containers/json")
            .appending(queryItems: [URLQueryItem(name: "all", value: "true")])
        
        var request = URLRequest(url: url)
        
        switch credential {
        case .bearer(let token):
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        case .basic, .clientCertificate:
            throw DockerClientError.notSupported
        }

        return request
    }
}
