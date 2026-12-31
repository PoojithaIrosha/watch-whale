//
//  ContainerDisplay.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

extension Container {
    public var project: String? {
        labels?["com.docker.compose.project"]
    }

    public var shortName: String {
        guard let service = labels?["com.docker.compose.service"] else { return displayName }
        let number = labels?["com.docker.compose.container-number"] ?? "1"
        return number == "1" ? service : "\(service) \(number)"
    }

    // "Up 2 hours (healthy)" becomes "Up 2 hours"
    public var uptimeText: String {
        for suffix in [" (healthy)", " (unhealthy)", " (health: starting)"] where status.hasSuffix(suffix) {
            return String(status.dropLast(suffix.count))
        }
        return status
    }

    public var needsAttention: Bool {
        if health == .unhealthy { return true }
        switch state {
        case .dead, .restarting: return true
        case .exited: return exitCode != 0 && !wasStopped
        default: return false
        }
    }

    // 143 is 128 + 15 (SIGTERM), the signal that "docker stop" sends.
    public var wasStopped: Bool { exitCode == 143 }
}
