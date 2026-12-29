extension Container {
    // "Up 4 days" becomes "4d", "Exited (255) 3 months ago" becomes "3mo"
    public var ageText: String? {
        if status.contains("About a minute") { return "1m" }
        if status.contains("About an hour") { return "1h" }
        if status.contains("Less than a second") { return "now" }
        guard let match = status.firstMatch(of: /(\d+) (second|minute|hour|day|week|month|year)/) else {
            return nil
        }
        let units = [
            "minute": "m", "hour": "h", "day": "d",
            "week": "w", "month": "mo", "year": "y",
        ]
        guard let unit = units[String(match.2)] else { return "now" }
        return "\(match.1)\(unit)"
    }

    public var exitCode: Int? {
        guard state == .exited, let match = status.firstMatch(of: /Exited \((\d+)\)/) else {
            return nil
        }
        return Int(match.1)
    }
}
