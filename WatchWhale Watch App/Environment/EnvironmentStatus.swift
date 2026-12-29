import DockerKit
import SwiftUI

struct EnvironmentStatus {
    enum Bar {
        case problem, running, idle, placeholder
    }

    let number: Int?
    let headline: String
    let line: String
    let footer: String?
    let symbol: String?
    let color: Color
    let bars: [Bar]

    init(_ state: ContainerListModel.LoadState, kind: EnvironmentKind) {
        let placeholders = Array(repeating: Bar.placeholder, count: 16)

        switch state {
        case .loading:
            number = nil
            headline = "Checking\ncontainers…"
            line = "Checking…"
            footer = kind == .local ? "Finding your Mac" : "Contacting the server"
            symbol = nil
            color = .cardSecondary
            bars = placeholders

        case .loaded(let containers) where containers.isEmpty:
            number = nil
            headline = "No\ncontainers"
            line = "No containers"
            footer = nil
            symbol = "shippingbox"
            color = .cardSecondary
            bars = placeholders

        case .loaded(let containers):
            let problems = containers.filter(\.needsAttention).count
            let healthy = containers.filter { !$0.needsAttention }
            let running = healthy.filter { $0.state == .running }.count
            let finished = healthy.filter { $0.state == .exited }.count
            let other = healthy.count - running - finished

            var counts: [String] = []
            if problems > 0 { counts.append("\(running) running") }
            if finished > 0 { counts.append("\(finished) finished") }
            if other > 0 { counts.append("\(other) other") }

            if problems > 0 {
                let verb = problems == 1 ? "needs" : "need"
                number = problems
                headline = "\(verb)\nattention"
                line = "\(problems) \(verb) attention"
                color = .statusProblem
            } else {
                number = running
                headline = "running,\nall good"
                line = "\(running) running"
                color = .statusRunning
            }
            footer = counts.isEmpty ? nil : counts.joined(separator: ", ")
            symbol = nil
            bars = Array(repeating: .problem, count: problems)
                + Array(repeating: .running, count: running)
                + Array(repeating: .idle, count: finished + other)

        case .failed(_, let reason):
            number = nil
            headline = "Can’t\nconnect"
            line = "Can’t connect"
            footer = switch reason {
            case .token: "Check the token on iPhone"
            case .other: "Open to see why"
            case .unreachable:
                kind == .local
                    ? "Is the gateway running?" : "Is the server online?"
            }
            symbol = "wifi.slash"
            color = .cardSecondary
            bars = placeholders
        }
    }
}

extension Color {
    static let lightBrand = Color(red: 0.541, green: 0.706, blue: 1)
    static let card = Color(red: 0.106, green: 0.118, blue: 0.153)
    static let cardSecondary = Color(red: 0.639, green: 0.663, blue: 0.722)
    static let statusProblem = Color(red: 1, green: 0.380, blue: 0.349)
    static let statusProblemText = Color(red: 1, green: 0.541, blue: 0.518)
    static let statusRunning = Color(red: 0.239, green: 0.839, blue: 0.549)
    static let statusWaiting = Color(red: 1, green: 0.788, blue: 0.302)
    static let statusRestarting = Color(red: 1, green: 0.624, blue: 0.271)
    static let onStatus = Color(red: 0.043, green: 0.051, blue: 0.071)
    static let badgeIdle = Color(red: 0.204, green: 0.220, blue: 0.275)
    static let filterFinished = Color(red: 0.788, green: 0.808, blue: 0.855)
    static let statusIdle = Color(red: 0.361, green: 0.388, blue: 0.451)
    static let statusPlaceholder = Color(red: 0.227, green: 0.247, blue: 0.302)
}
