//
//  CertificateFileTests.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import DockerKit
import Foundation
import Testing

struct CertificateFileTests {
    @Test func readsBothFormats() throws {
        let url = try #require(Bundle.module.url(forResource: "local-ca", withExtension: "der"))
        let der = try Data(contentsOf: url)
        let base64 = der.base64EncodedString(options: .lineLength64Characters)
        let pem = "-----BEGIN CERTIFICATE-----\n\(base64)\n-----END CERTIFICATE-----\n"

        #expect(try CertificateFile.der(from: der) == der)
        #expect(try CertificateFile.der(from: Data(pem.utf8)) == der)
    }

    @Test func refusesOtherFiles() {
        #expect(throws: CertificateError.invalid) {
            try CertificateFile.der(from: Data("hello".utf8))
        }
    }
}
