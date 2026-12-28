//
//  ContainerListModel.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import DockerKit
import Foundation
import Observation

@MainActor
@Observable
final class ContainerListModel {
    enum LoadState {
        case loading
        case loaded(containers: [Container])
        case failed(msg: String)
    }
    
    private(set) var state: LoadState = .loading
    
    private let makeEnvironment: @MainActor () throws -> DockerEnvironment
    private let finder = MacAddressFinder.shared
    private var clients: [String: DockerClient] = [:]
    
    init(makeEnvironment: @escaping @MainActor () throws -> DockerEnvironment) {
        self.makeEnvironment = makeEnvironment
    }
    
    func load() async {
        if case .failed = state { state = .loading }
        do {
            let containers = try await fetch()
            state = .loaded(containers: containers.problemsFirst())
        } catch {
            if Task.isCancelled { return }
            print(error)
            state = .failed(msg: message(for: error))
        }
    }
    
    private func fetch() async throws -> [Container] {
        let environment = try makeEnvironment()
        var failure = URLError(.cannotFindHost)
        for address in await finder.candidates(for: environment.serverName ?? "") {
            let client = clients[address] ?? DockerClient(environment: environment.connecting(to: address))
            clients[address] = client
            do {
                return try await client.containers()
            } catch let error as URLError where !Task.isCancelled {
                failure = error
            }
        }
        throw failure
    }

    private func message(for error: Error) -> String {
        if case DockerClientError.unauthorized = error { return "Wrong token" }
        return error.localizedDescription
    }
}
