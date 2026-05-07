//
//  GRPCURLProtocol.swift
//  IVAARO
//
//  Created by Evgeniy on 24.04.2026.
//

import Foundation
import UIKit
import CommonCrypto
import TrustKit
import Security

// MARK: - URLProtocol для перехвата gRPC
class GRPCURLProtocol: URLProtocol, URLSessionDelegate {
    
    private var dataTask: URLSessionDataTask?
    
    override class func canInit(with request: URLRequest) -> Bool {
        guard let host = request.url?.host else { return false }
        let targetHosts = ["functions.yandexcloud.net", "storage.yandexcloud.net", "api.yandex.ru"]
        return targetHosts.contains { host.hasSuffix($0) }
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override func startLoading() {
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
        dataTask = session.dataTask(with: request) { [weak self] data, response, error in
            if let error = error {
                self?.client?.urlProtocol(self!, didFailWithError: error)
            } else {
                if let response = response {
                    self?.client?.urlProtocol(self!, didReceive: response, cacheStoragePolicy: .notAllowed)
                }
                if let data = data {
                    self?.client?.urlProtocol(self!, didLoad: data)
                }
                self?.client?.urlProtocolDidFinishLoading(self!)
            }
        }
        dataTask?.resume()
    }
    
    override func stopLoading() {
        dataTask?.cancel()
    }
    
    // URLSessionDelegate для pinning
    func urlSession(_ session: URLSession,
                    didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        
        let host = challenge.protectionSpace.host
        
        // Используем TrustKit для проверки
        if TrustKit.sharedInstance().pinningValidator.handle(challenge, completionHandler: completionHandler) == true {
            return
        }
        
        // Fallback проверка
        let actualHash = getCertificateHash(from: serverTrust)
        let expectedHashes = [
            "Y5SLODfgYI/t+Z5+fDLg9hTWx4FaowrGml283DdTJGw=",
            "C5+lpZ7ncVjM8Y1E6b+dFTT2hyhCgwOxRlN96VCiJmQ="
        ]
        
        if expectedHashes.contains(actualHash) {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
        } else {
            
            //  АЛЕРТ
               if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                   appDelegate.showSSLPinningAlert(host: host)
               }
            
            print("❌ Certificate pinning failed for \(host)")
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }
    
    private func getCertificateHash(from trust: SecTrust) -> String {
        guard let certificate = SecTrustGetCertificateAtIndex(trust, 0),
              let publicKey = SecCertificateCopyKey(certificate) else {
            return ""
        }
        
        var error: Unmanaged<CFError>?
        guard let keyData = SecKeyCopyExternalRepresentation(publicKey, &error) as Data? else {
            return ""
        }
        
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        keyData.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(keyData.count), &hash)
        }
        return Data(hash).base64EncodedString()
    }
}
