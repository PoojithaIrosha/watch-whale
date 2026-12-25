//
//  TrustDelegate.swift
//  DockerKit
//
//  Created by Poojitha Irosha on 2026-12-24.
//

import Foundation
import Security

final class TrustDelegate: NSObject, URLSessionDelegate {
    let policy: TrustPolicy
    let serverName: String?
    
    init(policy: TrustPolicy, serverName: String?) {
        self.policy = policy
        self.serverName = serverName
    }
    
    static func certificate(from data: Data) -> SecCertificate? {
        SecCertificateCreateWithData(nil, data as CFData)
    }
    
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust, let serverTrust = challenge.protectionSpace.serverTrust else {
                return (.performDefaultHandling, nil)
        }
        
        switch policy {
        case .system:
            return (.performDefaultHandling, nil)
        case .pinned(let data):
            guard let serverName,
                              let ca = Self.certificate(from: data),
                              SecTrustSetPolicies(serverTrust, SecPolicyCreateSSL(true, serverName as CFString)) == errSecSuccess,
                              SecTrustSetAnchorCertificates(serverTrust, [ca] as CFArray) == errSecSuccess,
                              SecTrustSetAnchorCertificatesOnly(serverTrust, true) == errSecSuccess,
                              SecTrustEvaluateWithError(serverTrust, nil) else {
                            return (.cancelAuthenticationChallenge, nil)
                        }
            return (.useCredential, URLCredential(trust: serverTrust))
        }
    }
    
}
