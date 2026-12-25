//
//  TrustDelegateTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation
import Testing
@testable import DockerKit

@Test func loadsCACertificate() throws {
    let url = try #require(Bundle.module.url(forResource: "local-ca", withExtension: "der"))
    let data = try Data(contentsOf: url)

    #expect(TrustDelegate.certificate(from: data) != nil)
}

@Test func rejectsInvalidCertificate() {
    let data = Data("not a certificate".utf8)

    #expect(TrustDelegate.certificate(from: data) == nil)
}
