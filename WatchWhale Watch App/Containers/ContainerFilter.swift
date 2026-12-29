import DockerKit
import SwiftUI

enum ContainerFilter: CaseIterable {
    case attention, running, finished

    init(_ container: Container) {
        if container.needsAttention {
            self = .attention
        } else if container.state == .running || container.state == .paused {
            self = .running
        } else {
            self = .finished
        }
    }

    var title: String {
        switch self {
        case .attention: "Attention"
        case .running: "Running"
        case .finished: "Finished"
        }
    }

    var symbol: String {
        switch self {
        case .attention: "exclamationmark.triangle"
        case .running: "play"
        case .finished: "checkmark"
        }
    }

    var color: Color {
        switch self {
        case .attention: .statusProblem
        case .running: .statusRunning
        case .finished: .filterFinished
        }
    }

    var emptyText: String {
        switch self {
        case .attention: "Nothing needs attention"
        case .running: "Nothing is running"
        case .finished: "Nothing has finished"
        }
    }
}

struct ContainerFilterBar: View {
    let counts: [ContainerFilter: Int]
    let selected: ContainerFilter
    let select: (ContainerFilter) -> Void

    @ScaledMetric(relativeTo: .headline) private var countSize = 19.0

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ContainerFilter.allCases, id: \.self) { filter in
                Button { select(filter) } label: { label(for: filter) }
                    .buttonStyle(CardButtonStyle())
                    .accessibilityLabel("\(filter.title), \(counts[filter, default: 0])")
                    .accessibilityAddTraits(filter == selected ? .isSelected : [])
            }
        }
    }

    private func label(for filter: ContainerFilter) -> some View {
        let count = counts[filter, default: 0]
        let isSelected = filter == selected
        let isDimmed = count == 0 && !isSelected

        return HStack(spacing: 5) {
            Image(systemName: filter.symbol)
                .font(.system(size: countSize * 0.63, weight: .bold))
                .foregroundStyle(
                    isSelected ? Color.onStatus : isDimmed ? .cardSecondary : filter.color
                )
            Text(count, format: .number)
                .font(.system(size: countSize, weight: .semibold, design: .rounded))
                .foregroundStyle(
                    isSelected ? Color.onStatus : isDimmed ? .cardSecondary : .white
                )
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(
            isSelected ? filter.color : .card,
            in: .rect(cornerRadius: 18, style: .continuous)
        )
        .contentShape(.rect)
    }
}
