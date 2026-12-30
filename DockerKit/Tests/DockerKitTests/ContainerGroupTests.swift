import Foundation
import Testing
@testable import DockerKit

@Test func groupsByProjectWithOtherLast() throws {
    let projects = ["shop", nil, "Zeta", "api", "shop"]
    let items = projects.enumerated().map { index, project in
        let labels = project.map { #""com.docker.compose.project":"\#($0)""# } ?? ""
        return """
        {"Id":"\(index)","Names":["/c\(index)"],"State":"running","Image":"i","ImageID":"i",
         "Command":"c","Created":1,"Status":"Up 1 hour","Ports":[],"Labels":{\(labels)}}
        """
    }
    let containers = try Container.decodeList(from: Data("[\(items.joined(separator: ","))]".utf8))
    let groups = containers.groupedByProject()

    #expect(groups.map(\.name) == ["api", "shop", "Zeta", "Other"])
    #expect(groups.map(\.containers.count) == [1, 2, 1, 1])
}
