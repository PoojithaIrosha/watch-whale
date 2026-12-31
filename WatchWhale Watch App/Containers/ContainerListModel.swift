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
    private(set) var lastResult: LastResult?

    enum FailureReason {
        case token, nameNotFound, unreachable, offline, other
    }

    enum LoadState {
        case loading
        case loaded(containers: [Container])
        case failed(msg: String, reason: FailureReason)
    }

    private(set) var state: LoadState = .loading
    private(set) var lastFailure: FailureReason?
    private(set) var isChecking = false

    private let environment: SavedEnvironment
    private let results: LastResultStore
    private let makeEnvironment: @MainActor () throws -> DockerEnvironment
    private let finder = MacAddressFinder.shared
    private var clients: [String: DockerClient] = [:]
    private var running: Task<Void, Never>?
    private var slowTimer: Task<Void, Error>?

    init(
        environment: SavedEnvironment,
        results: LastResultStore,
        makeEnvironment: @escaping @MainActor () throws -> DockerEnvironment
    ) {
        self.environment = environment
        self.results = results
        self.makeEnvironment = makeEnvironment
        lastResult = results.load(for: environment)
    }

    func load(clearing: Bool = false, quietly: Bool = false) async {
        if clearing { state = .loading }
        if case .failed = state, !quietly { state = .loading }
        if !quietly { isChecking = true }
        if let running { return await running.value }

        let task = Task { await check(quietly: quietly) }
        running = task
        await task.value
        if running == task {
            running = nil
            isChecking = false
        }
    }

    func cancel() {
        running?.cancel()
        running = nil
        isChecking = false
        slowTimer?.cancel()
    }

    private func check(quietly: Bool) async {
        let timer = Task {
            try await Task.sleep(for: .seconds(3))
            if !quietly { state = .loading }
        }
        slowTimer = timer
        defer { timer.cancel() }

        do {
            let containers = try await request { try await $0.containers() }
            if Task.isCancelled { return }
            let sorted = containers.problemsFirst()
            state = .loaded(containers: sorted)
            lastFailure = nil
            remember(sorted)
        } catch {
            if Task.isCancelled { return }
            print(error)
            let reason = reason(for: error)
            state = .failed(msg: message(for: error), reason: reason)
            lastFailure = reason
        }
    }

    private func remember(_ containers: [Container]) {
        let result = LastResult(
            date: .now,
            url: environment.url,
            containers: containers
        )
        lastResult = result
        do {
            try results.save(result, for: environment.id)
        } catch {
            print(error)
        }
    }

    func details(of container: Container) async throws -> ContainerDetails {
        try await request { try await $0.details(of: container.id) }
    }

    private func request<Value: Sendable>(
        _ call: (DockerClient) async throws -> Value
    ) async throws -> Value {
        let environment = try makeEnvironment()
        let host = environment.serverName ?? ""
        var failure = URLError(.cannotFindHost)
        for address in await finder.candidates(for: host) {
            let client =
                clients[address]
                ?? DockerClient(
                    environment: environment.connecting(to: address)
                )
            clients[address] = client
            do {
                let value = try await call(client)
                finder.remember(address, for: host)
                return value
            } catch let error as URLError where !Task.isCancelled {
                failure = error
            }
        }
        throw failure
    }

    private func reason(for error: Error) -> FailureReason {
        if case DockerClientError.unauthorized = error { return .token }
        if error is MissingToken { return .token }
        switch (error as? URLError)?.code {
        case .cannotFindHost, .dnsLookupFailed:
            return .nameNotFound
        case .timedOut, .cannotConnectToHost, .networkConnectionLost:
            return .unreachable
        case .notConnectedToInternet:
            return .offline
        default:
            return .other
        }
    }

    private func message(for error: Error) -> String {
        if error is MissingToken { return error.localizedDescription }
        return ConnectionMessage.text(for: error)
    }

    func keepFresh() async {
        await load()
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(30))
            if Task.isCancelled { return }
            await load(quietly: true)
        }
    }
}

// One model per environment, shared by its card and its container list,
// so both screens always show the same result.
@MainActor
final class ContainerListModels {
    private var models: [SavedEnvironment: ContainerListModel] = [:]
    private let results = LastResultStore(
        folder: .cachesDirectory.appending(path: "last-results")
    )

    func model(for environment: SavedEnvironment, store: EnvironmentStore)
        -> ContainerListModel
    {
        if let model = models[environment] { return model }
        let model = ContainerListModel(
            environment: environment,
            store: store,
            results: results
        )
        models[environment] = model
        return model
    }

    func reloadAll(_ environments: [SavedEnvironment], store: EnvironmentStore)
    {
        for environment in environments {
            let model = model(for: environment, store: store)
            Task { await model.load(clearing: true) }
        }
    }

    func removeAll(except environments: [SavedEnvironment]) {
        for (environment, model) in models
        where !environments.contains(environment) {
            model.cancel()
            models[environment] = nil
        }
        results.removeAll(except: environments)
    }

    func cancelAll() {
        models.values.forEach { $0.cancel() }
    }
}

extension ContainerListModel {
    convenience init(
        environment: SavedEnvironment,
        store: EnvironmentStore,
        results: LastResultStore
    ) {
        self.init(environment: environment, results: results) {
            guard let token = try store.token(for: environment) else {
                throw MissingToken()
            }
            return try environment.connection(token: token)
        }
    }
}
