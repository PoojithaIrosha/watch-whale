//
//  EnvironmentAddress.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation

public enum AddressError: LocalizedError, Equatable {
    case empty, invalid, notSecure, ipAddress

    public var errorDescription: String? {
        switch self {
        case .empty: "Enter an address."
        case .invalid: "Enter a full name, like my-mac.local or example.com."
        case .notSecure: "Only https:// addresses are allowed."
        case .ipAddress: "Use your Mac's .local name"
        }
    }
}

public enum EnvironmentAddress {
    public static func url(from text: String) throws -> URL {
        var address = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !address.isEmpty else {
            throw AddressError.empty
        }
        
        if !address.contains("://") {
            address = "https://" + address
        }
        
        guard var components = URLComponents(string: address, encodingInvalidCharacters: false) else {
            throw AddressError.invalid
        }
        
        guard components.scheme?.lowercased() == "https" else {
            throw AddressError.notSecure
        }
        
        guard let host = components.host?.lowercased(), !host.isEmpty else {
            throw AddressError.invalid
        }
        
        let isIPAddress = host.contains(":") || host.allSatisfy { $0.isNumber || $0 == "." }
        guard !isIPAddress else {
            throw AddressError.ipAddress
        }
        
        guard host.contains(".") else {
            throw AddressError.invalid
        }
        
        if host.hasSuffix(".local") && components.port == nil {
            components.port = 8443
        }
        
        guard let url = components.url else {
            throw AddressError.invalid
        }
        
        return url
    }
}
