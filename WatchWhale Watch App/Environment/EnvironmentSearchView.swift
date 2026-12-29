import DockerKit
import SwiftUI

struct EnvironmentSearchView: View {
    let store: EnvironmentStore
    let models: ContainerListModels
    let select: (UUID) -> Void

    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 4) {
                    TextField("Search", text: $query)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .padding(.bottom, 2)

                    if matches.isEmpty {
                        Text("No matches")
                            .font(.footnote)
                            .foregroundStyle(Color.cardSecondary)
                            .padding(.top, 12)
                    }

                    ForEach(matches) { environment in
                        Button {
                            select(environment.id)
                            dismiss()
                        } label: {
                            EnvironmentSearchRow(
                                environment: environment,
                                model: models.model(for: environment, store: store)
                            )
                        }
                        .buttonStyle(CardButtonStyle())
                    }
                }
                .padding(.horizontal, 4)
            }
            .navigationTitle {
                Text("Search")
                    .foregroundStyle(Color.lightBrand)
            }
            .navigationBarTitleDisplayMode(.inline)
            .containerBackground(
                Color.accentColor.gradient.opacity(0.3),
                for: .navigation
            )
        }
    }

    private var matches: [SavedEnvironment] {
        let text = query.trimmingCharacters(in: .whitespaces)
        if text.isEmpty { return store.environments }
        return store.environments.filter { $0.name.localizedStandardContains(text) }
    }
}

struct EnvironmentSearchRow: View {
    let environment: SavedEnvironment
    let model: ContainerListModel

    @ScaledMetric(relativeTo: .headline) private var nameSize = 16.0
    @ScaledMetric(relativeTo: .footnote) private var detailSize = 13.0
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let status = EnvironmentStatus(model.state, kind: environment.kind)

        HStack(spacing: 9) {
            Image(systemName: environment.kind == .local ? "laptopcomputer" : "cloud")
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(Color.lightBrand)
                .frame(width: 24)
                .accessibilityLabel(environment.kind == .local ? "Local" : "Remote")
            VStack(alignment: .leading, spacing: 1) {
                Text(environment.name)
                    .font(.system(size: nameSize, weight: .semibold))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.8)
                Text(status.line)
                    .font(.system(size: detailSize))
                    .foregroundStyle(status.color)
            }
            .lineLimit(1)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .background(Color.card, in: .rect(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await model.load()
        }
    }
}
