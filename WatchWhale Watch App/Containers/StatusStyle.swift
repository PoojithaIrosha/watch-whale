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
    let isRoutine: Bool

    init(_ container: Container) {
        switch (container.health, container.state) {
        case (.unhealthy, _):
            self.init("Unhealthy", "exclamationmark.circle.fill", .statusProblem)
        case (_, .paused):
            self.init("Paused", "pause.circle.fill", .statusWaiting)
        case (.starting, _):
            self.init("Starting", "clock.fill", .statusWaiting)
        case (.healthy, .running):
            self.init("Healthy", "checkmark.circle.fill", .statusRunning, isRoutine: true)
        case (_, .running):
            self.init("Running", "play.circle.fill", .statusRunning, isRoutine: true)
        case (_, .restarting):
            self.init("Restarting", "arrow.clockwise.circle.fill", .statusRestarting)
        case (_, .exited) where container.needsAttention:
            let title = container.exitCode.map { "Exit code \($0)" } ?? "Stopped"
            self.init(title, "xmark.circle.fill", .statusProblem)
        case (_, .exited) where container.wasStopped:
            self.init("Stopped", "stop.circle.fill", .cardSecondary, isRoutine: true)
        case (_, .exited):
            self.init("Finished", "checkmark.circle.fill", .cardSecondary, isRoutine: true)
        case (_, .dead):
            self.init("Dead", "xmark.circle.fill", .statusProblem)
        default:
            self.init(container.state.rawValue.capitalized, "questionmark.circle.fill", .cardSecondary)
        }
    }

    private init(_ title: String, _ symbol: String, _ color: Color, isRoutine: Bool = false) {
        self.title = title
        self.symbol = symbol
        self.color = color
        self.isRoutine = isRoutine
    }
}

struct StatusBadge: View {
    let style: StatusStyle
    @ScaledMetric(relativeTo: .headline) private var size = 24.0

    var body: some View {
        Image(systemName: style.symbol)
            .resizable()
            .symbolRenderingMode(.monochrome)
            .foregroundStyle(disc)
            .frame(width: size, height: size)
            .background { Circle().fill(glyph).padding(2) }
            .accessibilityLabel(style.title)
    }

    private var isGrey: Bool { style.color == .cardSecondary }
    private var glyph: Color { isGrey ? .filterFinished : .onStatus }
    private var disc: Color { isGrey ? .badgeIdle : style.color }
}
