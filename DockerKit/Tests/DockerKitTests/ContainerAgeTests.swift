import Foundation
import Testing
@testable import DockerKit

private func container(_ state: String, _ status: String) throws -> Container {
    let json = """
    [{"Id":"1","Names":["/a"],"State":"\(state)","Image":"i","ImageID":"i","Command":"c",
      "Created":1,"Status":"\(status)","Ports":[]}]
    """
    return try #require(try Container.decodeList(from: Data(json.utf8)).first)
}

@Test(arguments: [
    ("Up 4 days (healthy)", "4d"),
    ("Up 2 seconds", "now"),
    ("Up Less than a second", "now"),
    ("Up About a minute", "1m"),
    ("Up 12 minutes (Paused)", "12m"),
    ("Up About an hour", "1h"),
    ("Exited (255) 3 months ago", "3mo"),
    ("Exited (143) 8 weeks ago", "8w"),
    ("Exited (0) 2 years ago", "2y"),
])
func shortensAge(status: String, expected: String) throws {
    #expect(try container("running", status).ageText == expected)
}

@Test func hasNoAgeWhenCreated() throws {
    #expect(try container("created", "Created").ageText == nil)
}

@Test func readsExitCode() throws {
    #expect(try container("exited", "Exited (255) 3 months ago").exitCode == 255)
    #expect(try container("running", "Up 4 days").exitCode == nil)
}

@Test(arguments: [
    ("Exited (0) 2 hours ago", false, false),
    ("Exited (143) 2 hours ago", false, true),
    ("Exited (1) 2 hours ago", true, false),
    ("Exited (137) 2 hours ago", true, false),
])
func tellsStoppedFromFailed(status: String, needsAttention: Bool, wasStopped: Bool) throws {
    let container = try container("exited", status)
    #expect(container.needsAttention == needsAttention)
    #expect(container.wasStopped == wasStopped)
}
