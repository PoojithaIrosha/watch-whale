//
//  KeychainStore.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation
import Security

public enum KeychainError: Error, Equatable {
    case unexpectedStatus(OSStatus)
    case invalidData
}

public struct KeychainStore: Sendable {
    public let service: String
    
    public init(service: String) {
        self.service = service
    }
    
    public func save(_ token: String, for id: UUID) throws {
        let query = query(for: id)
        let attributes: [String: Any] = [
            kSecValueData as String: Data(token.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        
        var status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        
        if status == errSecItemNotFound {
            let newItem = query.merging(attributes) { _, new in new }
            status = SecItemAdd(newItem as CFDictionary, nil)
        }
        
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
    }
    
    public func token(for id: UUID) throws -> String? {
        var query = query(for: id)
        query[kSecReturnData as String] = true
        
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status  == errSecItemNotFound {
            return nil
        }
 
        guard status == errSecSuccess else {
            throw KeychainError.unexpectedStatus(status)
        }
        
        guard let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            throw KeychainError.invalidData
        }
        
        return token
    }
    
    public func deleteToken(for id: UUID) throws {
        let query = query(for: id)
        try delete(query: query)
    }
    
    public func deleteAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        try delete(query: query)
    }
    
    private func delete(query: [String: Any]) throws {
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedStatus(status)
        }
    }
    
    private func query(for id: UUID) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: id.uuidString
        ]
    }
}
