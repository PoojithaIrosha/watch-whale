//
//  ConnectionMessage.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation

public enum ConnectionMessage {
    public static func text(for error: Error) -> String {
        switch error {
        case DockerClientError.unauthorized:
            return "The token is wrong."
        case DockerClientError.unexpectedStatus(let code):
            return "THe server answered with error \(code)."
        case let error as URLError:
            return text(for: error.code)
        default:
            return "This doesn't look like a Docker gateway."
        }
    }

    private static func text(for code: URLError.Code) -> String {
        switch code {
        case .cancelled,
            .secureConnectionFailed,
            .serverCertificateUntrusted,
            .serverCertificateHasUnknownRoot,
            .serverCertificateHasBadDate:
            return "The certificate doesn't match this server."
        case .cannotFindHost, .dnsLookupFailed:
            return "No server found with this name."
        case .timedOut, .cannotConnectToHost, .networkConnectionLost:
            return
                "The server isn't answering. Check that it's running and on the same network."
        case .notConnectedToInternet:
            return "You're offline, or Local Network access is off in Settings."
        default:
            return "Couldn't connect. Try again."
        }
    }
}
