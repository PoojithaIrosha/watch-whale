import Foundation

public struct LastResult: Codable, Sendable {
    public let date: Date
    public let url: URL
    public let containers: [Container]

    public init(date: Date, url: URL, containers: [Container]) {
        self.date = date
        self.url = url
        self.containers = containers.map(\.withoutPrivateData)
    }
}

public struct LastResultStore: Sendable {
    private let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    public func save(_ result: LastResult, for id: UUID) throws {
        try FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder().encode(result)
        try data.write(to: fileURL(for: id), options: .atomic)
    }

    public func load(for environment: SavedEnvironment) -> LastResult? {
        guard
            let data = try? Data(contentsOf: fileURL(for: environment.id)),
            let result = try? JSONDecoder().decode(LastResult.self, from: data),
            result.url == environment.url
        else { return nil }
        return result
    }

    public func removeAll(except environments: [SavedEnvironment]) {
        let kept = Set(
            environments
                .filter { load(for: $0) != nil }
                .map { fileURL(for: $0.id).lastPathComponent }
        )
        let files = try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: nil
        )
        for file in files ?? [] where !kept.contains(file.lastPathComponent) {
            try? FileManager.default.removeItem(at: file)
        }
    }

    private func fileURL(for id: UUID) -> URL {
        folder.appending(path: "\(id.uuidString).json")
    }
}

extension Container {
    // Commands and labels can hold secrets, so only the labels the app shows are kept.
    var withoutPrivateData: Container {
        let shownLabels: Set = [
            "com.docker.compose.project",
            "com.docker.compose.service",
            "com.docker.compose.container-number",
        ]
        return Container(
            id: id,
            names: names,
            state: state,
            image: image,
            imageId: "",
            command: "",
            created: created,
            status: status,
            ports: ports,
            labels: labels?.filter { shownLabels.contains($0.key) }
        )
    }
}
