//
//  StatusStyle.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import DockerKit
import SwiftUI

struct StatusStyle {
    let title: String
    let symbol: String
    let color: Color

    init(_ container: Container) {
        switch (container.health, container.state) {
        case (.unhealthy, _):
            self.init("Unhealthy", "exclamationmark.triangle.fill", .red)
        case (.starting, _):
            self.init("Starting", "hourglass", .yellow)
        case (.healthy, .running):
            self.init("Healthy", "checkmark.circle.fill", .green)
        case (_, .running):
            self.init("Running", "play.circle.fill", .green)
        case (_, .paused):
            self.init("Paused", "pause.circle.fill", .yellow)
        case (_, .restarting):
            self.init("Restarting", "arrow.clockwise.circle.fill", .orange)
        case (_, .exited) where container.needsAttention:
            self.init("Stopped", "xmark.circle.fill", .red)
        case (_, .exited):
            self.init("Finished", "checkmark.circle", .gray)
        case (_, .dead):
            self.init("Dead", "xmark.octagon.fill", .red)
        default:
            self.init(container.state.rawValue.capitalized, "questionmark.circle", .gray)
        }
    }

    private init(_ title: String, _ symbol: String, _ color: Color) {
        self.title = title
        self.symbol = symbol
        self.color = color
    }
}
