import DockerKit
import SwiftUI

struct ProjectHeader: View {
    let group: ContainerGroup

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "square.stack.3d.up.fill")
                .font(.caption2)
                .foregroundStyle(Color.lightBrand)
                .accessibilityHidden(true)
            Text(group.name)
                .foregroundStyle(.white)
                .truncationMode(.middle)
            Spacer(minLength: 4)
            Text(group.containers.count, format: .number)
                .foregroundStyle(Color.cardSecondary)
                .layoutPriority(1)
        }
        .font(.footnote.weight(.semibold))
        .lineLimit(1)
        .padding(.horizontal, 11)
        .padding(.top, 8)
        .padding(.bottom, 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(group.name), \(group.containers.count)")
        .accessibilityAddTraits(.isHeader)
    }
}
