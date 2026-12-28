//
//  EnvironmentAddressTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import Foundation
import Testing

struct EnvironmentAddressTests {
    @Test(arguments: [
        ("my-mac.local", "https://my-mac.local:8443"),
        (" my-mac.local:9000 ", "https://my-mac.local:9000"),
        ("docker.example.com", "https://docker.example.com"),
        ("https://docker.example.com", "https://docker.example.com")
    ])
    func acceptsGoodAddresses(text: String, expected: String) throws {
        #expect(try EnvironmentAddress.url(from: text).absoluteString == expected)
    }

    @Test(arguments: [
        ("  ", AddressError.empty),
        ("my mac.local", .invalid),
        ("my-mac", .invalid),
        ("http://docker.example.com", .notSecure),
        ("192.168.1.20:8443", .ipAddress)
    ])
    func refusesBadAddresses(text: String, expected: AddressError) {
        #expect(throws: expected) { try EnvironmentAddress.url(from: text) }
    }
}
