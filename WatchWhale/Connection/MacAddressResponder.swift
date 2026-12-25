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

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any],
                             replyHandler: @escaping ([String: Any]) -> Void) {
        guard let host = message["host"] as? String else { return replyHandler([:]) }
        nonisolated(unsafe) let reply = replyHandler
        Task { @MainActor in
            let address = await self.lookUp(host)
            reply(address.map { ["address": $0] } ?? [:])
        }
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState,
                             error: Error?) {}
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
