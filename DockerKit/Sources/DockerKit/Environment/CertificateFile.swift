//
//  CertificateFile.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-27.
//

import Foundation
import Security

public enum CertificateError: LocalizedError, Equatable {
    case invalid
    
    public var errorDescription: String? {
        "This file isn't a certificate. Choose your Mac's local-ca file"
    }
}

public enum CertificateFile {
    public static func der(from file: Data) throws -> Data {
        var der = file
        
        if let text = String(data: file, encoding: .utf8),
           let begin = text.range(of: "-----BEGIN CERTIFICATE-----"),
           let end = text.range(of: "-----END CERTIFICATE-----"),
           begin.upperBound <= end.lowerBound {
            let base64 = String(text[begin.upperBound..<end.lowerBound])
            
            guard let decoded = Data(base64Encoded: base64, options: .ignoreUnknownCharacters) else {
                throw CertificateError.invalid
            }
            
            der = decoded
        }
        
        guard SecCertificateCreateWithData(nil, der as CFData) != nil else {
            throw CertificateError.invalid
        }
        
        return der
    }
}
