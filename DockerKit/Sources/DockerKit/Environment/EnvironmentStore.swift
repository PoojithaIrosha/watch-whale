//
//  EnvironmentStore.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
public final class EnvironmentStore {
    public private(set) var environments: [SavedEnvironment] = []
    
    private let fileURL: URL
    private let keychain: KeychainStore
    
    @ObservationIgnored
    public var onChange: (@MainActor ([SavedEnvironment]) -> Void)?
    
    public var withoutToken: [SavedEnvironment] {
        environments.filter {
            (try? token(for: $0)) == nil
        }
    }
    
    public func saveToken(_ token: String, for id: UUID) throws {
        guard environments.contains(where: { $0.id == id }) else { return }
        try keychain.save(token, for: id)
    }
    
    public init(fileURL: URL, keychain: KeychainStore) throws {
        self.fileURL = fileURL
        self.keychain = keychain
        
        guard FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) else {
            try keychain.deleteAll()
            return
        }
        
        let data = try Data(contentsOf: fileURL)
        environments = try JSONDecoder().decode([SavedEnvironment].self, from: data)
    }
    
    public func save(_ environment: SavedEnvironment, token: String) throws {
        var environment = environment
        let saved = environments.first { $0.id == environment.id }
        let oldToken = try keychain.token(for: environment.id)
        
        if oldToken == token, let version = saved?.tokenVersion {
            environment.tokenVersion = version
        } else {
            environment.tokenVersion = UUID()
        }
        
        try keychain.save(token, for: environment.id)
        var envs = environments
        if let index = envs.firstIndex(where: { $0.id == environment.id }) {
            envs[index] = environment
        } else {
            envs.append(environment)
        }
        try write(envs)
    }
    
    public func delete(_ environment: SavedEnvironment) throws {
        try keychain.deleteToken(for: environment.id)
        let remaining = environments.filter { $0.id != environment.id }
        try write(remaining)
    }
    
    public func move(from source: IndexSet, to destination: Int) throws {
        var envs = environments
        envs.move(fromOffsets: source, toOffset: destination)
        try write(envs)
    }
    
    public func token(for environment: SavedEnvironment) throws -> String? {
        try keychain.token(for: environment.id)
    }
    
    private func write(_ list: [SavedEnvironment]) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        
        let data = try JSONEncoder().encode(list)
        try data.write(to: fileURL, options: .atomic)
        
        environments = list
        onChange?(list)
    }
    
    public func replaceAll(with list: [SavedEnvironment]) throws {
        for old in environments {
            let new = list.first { $0.id == old.id }
            if new == nil || new?.tokenVersion != old.tokenVersion {
                try keychain.deleteToken(for: old.id)
            }
        }
        try write(list)
    }
}
