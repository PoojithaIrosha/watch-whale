import DockerKit
import Foundation
import WatchConnectivity

final class MacAddressFinder: NSObject, WCSessionDelegate {
    static let shared = MacAddressFinder()

    private var pending: [UUID: CheckedContinuation<String?, Never>] = [:]
    private var activation: CheckedContinuation<Void, Never>?

    private var store: EnvironmentStore?

    func start(saving store: EnvironmentStore) {
        self.store = store
        Task { await activate() }
    }

    private func receive(_ data: Data?) {
        guard let data, let store else { return }
        do {
            let list = try JSONDecoder().decode(
                [SavedEnvironment].self,
                from: data
            )
            try store.replaceAll(with: list)
            print("Received \(list.count) environments")
            Task { await fetchMissingTokens() }
        } catch {
            print(error)
        }
    }

    func candidates(for host: String) async -> [String] {
        guard host.hasSuffix(".local") else { return [host] }
        if let address = await askPhone(["host": host], for: "address") {
            return [address]
        }
        return [
            UserDefaults.standard.string(forKey: savedAddressKey(for: host)), host,
        ].compactMap { $0 }
    }

    func remember(_ address: String, for host: String) {
        guard address != host else { return }
        UserDefaults.standard.set(address, forKey: savedAddressKey(for: host))
    }

    private func savedAddressKey(for host: String) -> String {
        "macAddress.\(host)"
    }

    private func askPhone(_ message: [String: String], for key: String) async -> String? {
        await activate()
        for _ in 0..<10 where !WCSession.default.isReachable {
            try? await Task.sleep(for: .milliseconds(200))
        }
        guard WCSession.default.isReachable else { return nil }

        let id = UUID()
        return await withCheckedContinuation { continuation in
            pending[id] = continuation
            WCSession.default.sendMessage(message) { @Sendable reply in
                let answer = reply[key] as? String
                Task { @MainActor in self.finish(id, with: answer) }
            } errorHandler: { @Sendable _ in
                Task { @MainActor in self.finish(id, with: nil) }
            }
            Task {
                try? await Task.sleep(for: .seconds(8))
                finish(id, with: nil)
            }
        }
    }

    private func finish(_ id: UUID, with address: String?) {
        pending.removeValue(forKey: id)?.resume(returning: address)
    }

    private func activate() async {
        let session = WCSession.default
        guard session.activationState != .activated, activation == nil else {
            return
        }
        session.delegate = self
        await withCheckedContinuation { continuation in
            activation = continuation
            session.activate()
        }
    }
    
    private func fetchMissingTokens() async {
        guard let store else { return }
        for environment in store.withoutToken {
            guard let token = await askPhone(["tokenFor": environment.id.uuidString], for: "token") else {
                continue
            }
            
            do {
                try store.saveToken(token, for: environment.id)
                print("Saved token for \(environment.name)")
            } catch {
                print(error)
            }
        }
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith state: WCSessionActivationState,
        error: Error?
    ) {
        let data = session.receivedApplicationContext["environments"] as? Data
        Task { @MainActor in
            self.activation?.resume()
            self.activation = nil
            self.receive(data)
        }
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveApplicationContext context: [String: Any]
    ) {
        let data = context["environments"] as? Data
        Task { @MainActor in self.receive(data) }
    }
    
    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in await self.fetchMissingTokens() }
    }
}
