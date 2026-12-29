//
//  ContainerDetails.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-29.
//

public struct ContainerDetails: Decodable, Sendable {
    public let restartCount: Int
    public let state: State

    enum CodingKeys: String, CodingKey {
        case restartCount = "RestartCount"
        case state = "State"
    }

    public struct State: Decodable, Sendable {
        public let health: Health?

        enum CodingKeys: String, CodingKey { case health = "Health" }
    }
    
    public struct Health: Decodable, Sendable {
        public let failingStreak: Int
        public let log: [Check]?
        
        enum CodingKeys: String, CodingKey {
            case failingStreak = "FailingStreak"
            case log = "Log"
        }
    }
    
    public struct Check: Decodable, Sendable {
        public let exitCode: Int
        public let output: String
        
        enum CodingKeys: String, CodingKey {
            case exitCode = "ExitCode"
            case output = "Output"
        }
    }
}
