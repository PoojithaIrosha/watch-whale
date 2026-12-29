import SwiftUI

struct StatusHeader: View {
    let title: String
    let subtitle: String
    let symbol: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.title)
                .foregroundStyle(color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .listRowBackground(Color.clear)
    }
}

#Preview {
    List {
        StatusHeader(
            title: "2 need attention",
            subtitle: "8 running, 1 unhealthy",
            symbol: "exclamationmark.triangle.fill",
            color: .red
        )
    }
}
