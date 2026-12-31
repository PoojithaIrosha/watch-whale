import DockerKit
import SwiftUI

struct EnvironmentStatus {
    enum Bar {
        case problem, running, idle, placeholder
    }

    let number: Int?
    let headline: String
    let footer: String?
    let symbol: String?
    let color: Color
    let bars: [Bar]

    var line: String {
        let text = headline.replacing("\n", with: " ")
        return number.map { "\($0) \(text)" } ?? text
    }

    init(
        _ state: ContainerListModel.LoadState,
        kind: EnvironmentKind,
        last: LastResult? = nil
    ) {
        let lastSeen = last.map {
            let status = EnvironmentStatus(
                .loaded(containers: $0.containers),
                kind: kind
            )
            return "\($0.timeText): \(status.line)"
        }
        let placeholders = Array(repeating: Bar.placeholder, count: 16)

        switch state {
        case .loading:
            number = nil
            headline = "Checking\ncontainers…"
            footer = lastSeen
                ?? (kind == .local
                    ? "Finding your Mac" : "Contacting the server")
            symbol = nil
            color = .cardSecondary
            bars = placeholders

        case .loaded(let containers) where containers.isEmpty:
            number = nil
            headline = "No\ncontainers"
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
                color = .statusProblem
            } else {
                number = running
                headline = "running,\nall good"
                color = .statusRunning
            }
            footer = counts.isEmpty ? nil : counts.joined(separator: ", ")
            symbol = nil
            bars = Array(repeating: .problem, count: problems)
                + Array(repeating: .running, count: running)
                + Array(repeating: .idle, count: finished + other)

        case .failed(_, let reason):
            number = nil
            headline = reason == .nameNotFound
                ? "Can’t find\nthis address" : "Can’t\nconnect"
            footer = switch reason {
            case .token: "Check the token on iPhone"
            case .other: "Open to see why"
            case .offline: lastSeen ?? "Open to see why"
            case .nameNotFound:
                lastSeen
                    ?? (kind == .local
                        ? "Is your Mac awake?" : "Check it on your iPhone")
            case .unreachable:
                lastSeen
                    ?? (kind == .local
                        ? "Is the gateway running?" : "Is the server online?")
            }
            symbol = "wifi.slash"
            color = .cardSecondary
            bars = placeholders
        }
    }
}

extension LastResult {
    var timeText: String {
        Calendar.current.isDateInToday(date)
            ? date.formatted(date: .omitted, time: .shortened)
            : date.formatted(.dateTime.month(.abbreviated).day())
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
