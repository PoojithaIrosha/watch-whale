import DockerKit
import Foundation
import Observation
import WatchConnectivity

@Observable
final class MacAddressResponder: NSObject, WCSessionDelegate {
    static let shared = MacAddressResponder()

    private(set) var host = UserDefaults.standard.string(forKey: "macHost")
    private(set) var address: String?
    private(set) var isLooking = false

    private var environments: [SavedEnvironment]?

    func start() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func refresh() async {
        guard let host else { return }
        _ = await lookUp(host)
    }

    private func lookUp(_ host: String) async -> String? {
        self.host = host
        UserDefaults.standard.set(host, forKey: "macHost")
        isLooking = true
        address = await HostResolver.ipv4Address(of: host)
        isLooking = false
        return address
    }

    nonisolated func session(
        _ session: WCSession,
        didReceiveMessage message: [String: Any],
        replyHandler: @escaping ([String: Any]) -> Void
    ) {
        guard let host = message["host"] as? String else {
            return replyHandler([:])
        }
        nonisolated(unsafe) let reply = replyHandler
        Task { @MainActor in
            let address = await self.lookUp(host)
            reply(address.map { ["address": $0] } ?? [:])
        }
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith state: WCSessionActivationState,
        error: Error?
    ) {
        Task { @MainActor in self.sendLatest() }
    }
    
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    
    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { @MainActor in self.sendLatest() }
    }

    func send(_ environments: [SavedEnvironment]) {
        self.environments = environments
        sendLatest()
    }

    private func sendLatest() {
        let session = WCSession.default
        guard let environments,
            session.activationState == .activated,
            session.isWatchAppInstalled
        else { return }
        
        do {
            let data = try JSONEncoder().encode(environments)
            try session.updateApplicationContext(["environments": data])
            print("Sent \(environments.count) environments")
        } catch {
            print(error)
        }
    }
}
