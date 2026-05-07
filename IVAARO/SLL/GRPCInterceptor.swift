//
//  GRPCInterceptor.swift
//  IVAARO
//
//  Created by Evgeniy on 24.04.2026.
//

import Foundation
import UIKit
import CommonCrypto
import TrustKit
import Security


// MARK: - gRPC Interceptor для Yandex SDK
class GRPCInterceptor {
    
    static func injectIntoYandexSDK() {
        print("🔧 Начинаем перехват gRPC вызовов Yandex SDK...")
        
        // Пытаемся найти классы YandexLoginSDK
        let possibleClasses = [
            "YandexLoginSDK.YandexLoginService",
            "YandexLoginSDK.NetworkService",
            "YandexLoginSDK.TokenService",
            "YandexLoginSDK.AuthService",
            "YMKTransport",
            "YMKNetworkManager",
            "GRPCHost",
            "GRPCChannel",
            "GRPCCall"
        ]
        
        var foundAny = false
        
        for className in possibleClasses {
            // Пробуем получить класс по имени
            guard let targetClass = NSClassFromString(className) ?? findClassByName(className) else {
                continue
            }
            
            print("🔍 Найден класс: \(targetClass)")
            
            // Пробуем разные варианты методов для swizzling
            let selectorVariants = [
                "makeRequest:completion:",
                "sendRequest:completion:",
                "performRequest:completion:",
                "callWithRequest:completion:",
                "execute:completion:",
                "startWithHost:port:",
                "connectToHost:port:",
                "createChannelWithHost:port:"
            ]
            
            for selectorString in selectorVariants {
                let selector = NSSelectorFromString(selectorString)
                let swizzledSelector = #selector(swizzled_request(host:port:completion:))
                
                if let originalMethod = class_getInstanceMethod(targetClass, selector) {
                    let swizzledMethod = class_getInstanceMethod(GRPCInterceptor.self, swizzledSelector)!
                    method_exchangeImplementations(originalMethod, swizzledMethod)
                    print("✅ Swizzled \(className).\(selectorString)")
                    foundAny = true
                    break
                }
            }
        }
        
        if !foundAny {
            print("⚠️ Не найдены классы Yandex SDK для swizzling")
            print("   Попробуем альтернативный подход - перехват через URLProtocol...")
            setupURLProtocolInterceptor()
        }
    }
    
    // Вспомогательная функция для поиска класса
    private static func findClassByName(_ name: String) -> AnyClass? {
        // Пробуем разные варианты имени класса
        let variants = [
            name,
            name.replacingOccurrences(of: "YandexLoginSDK.", with: ""),
            "_TtC15YandexLoginSDK" + name.components(separatedBy: ".").last!,
            name.components(separatedBy: ".").last!
        ]
        
        for variant in variants {
            if let found = NSClassFromString(variant) {
                return found
            }
        }
        return nil
    }
    
   
    @objc static func swizzled_request(host: String, port: Int, completion: @escaping (Any?, Error?) -> Void) {
        print("🎯 Перехвачен gRPC запрос к: \(host):\(port)")
        
        // Проверяем pinning для этого хоста
        if !verifyPinning(for: host) {
            print("❌ SSL Pinning failed для \(host) - запрос БЛОКИРУЕТСЯ")
            
            // АЛЕРТ
                if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                    appDelegate.showSSLPinningAlert(host: host)
                }
            
            
            let error = NSError(domain: "SSLPinningError",
                               code: -1200,
                               userInfo: [NSLocalizedDescriptionKey: "SSL Pinning failed for \(host)"])
            completion(nil, error)
            return
        }
        
        print("✅ SSL Pinning успешно пройден для \(host)")
        
        // ВАЖНО: Здесь нужно вызвать оригинальную реализацию
        // Для этого сохраняем оригинальный IMP при swizzling
        // Упрощённый вариант - вызываем через perform
        let selector = #selector(swizzled_request(host:port:completion:))
        
        // Находим оригинальную реализацию через метод класса
        if let originalMethod = class_getClassMethod(GRPCInterceptor.self, selector) {
            // Получаем IMP оригинального метода (до swizzling)
            // В реальности нужно сохранять оригинальный IMP при сваззлинге
            print("⚠️ Вызов оригинального метода для \(host)")
        }
    }
    
    private static func verifyPinning(for host: String) -> Bool {
        let pinnedHashes: [String: [String]] = [
            "functions.yandexcloud.net": [
                "Y5SLODfgYI/t+Z5+fDLg9hTWx4FaowrGml283DdTJGw=",
                "C5+lpZ7ncVjM8Y1E6b+dFTT2hyhCgwOxRlN96VCiJmQ="
            ],
            "storage.yandexcloud.net": [
                "CjCkCzlbdnbdcag1zssSF7pZ4FJhzyp1xWO2WOuIwZg=",
                "C5+lpZ7ncVjM8Y1E6b+dFTT2hyhCgwOxRlN96VCiJmQ="
            ]
        ]
        
        guard let expectedHashes = pinnedHashes[host] else {
            return true
        }
        
        // Синхронное получение хеша сертификата
        guard let actualHash = getCertificateHashSync(for: host) else {
            print("⚠️ Не удалось получить сертификат для \(host)")
            return false
        }
        
        let isValid = expectedHashes.contains(actualHash)
        if !isValid {
            print("❌ Хеш не совпадает для \(host)")
            print("   Ожидался: \(expectedHashes.joined(separator: " или "))")
            print("   Получен: \(actualHash)")
        }
        
        return isValid
    }

    // Синхронное получение хеша сертификата
    private static func getCertificateHashSync(for host: String) -> String? {
        let url = URL(string: "https://\(host)")!
        var resultHash: String?
        let semaphore = DispatchSemaphore(value: 0)
        
        let session = URLSession(configuration: .ephemeral)
        let task = session.dataTask(with: url) { _, response, error in
            defer { semaphore.signal() }
            
            guard error == nil else {
                print("⚠️ Ошибка соединения: \(error!.localizedDescription)")
                return
            }
            
            // Исправленный способ получения serverTrust
            guard let httpsResponse = response as? HTTPURLResponse,
                  let serverTrust = httpsResponse.value(forKey: "serverTrust") else {
                print("⚠️ Не удалось получить serverTrust для \(host)")
                return
            }
            
            // serverTrust уже имеет тип SecTrust, не нужно кастить
            resultHash = getHashFromTrust(serverTrust as! SecTrust)
        }
        
        task.resume()
        _ = semaphore.wait(timeout: .now() + 10)
        session.finishTasksAndInvalidate()
        
        return resultHash
    }
    
    private static func getActualCertificateHash(for host: String) -> String? {
        let url = URL(string: "https://\(host)")!
        
        let session = URLSession(configuration: .ephemeral)
        let semaphore = DispatchSemaphore(value: 0)
        var resultHash: String?
        
        let task = session.dataTask(with: url) { _, response, error in
            defer { semaphore.signal() }
            
            if let error = error {
                print("⚠️ Ошибка получения сертификата для \(host): \(error)")
                return
            }
            
            // Исправленный способ - без приведения к SecTrust
            guard let httpsResponse = response as? HTTPURLResponse,
                  let serverTrustValue = httpsResponse.value(forKey: "serverTrust") else {
                print("⚠️ Не удалось получить serverTrust для \(host)")
                return
            }
            
            // serverTrustValue имеет тип Any, но в реальности это SecTrust
            let serverTrust = serverTrustValue as! SecTrust
            resultHash = getHashFromTrust(serverTrust)
        }
        
        task.resume()
        _ = semaphore.wait(timeout: .now() + 5)
        session.finishTasksAndInvalidate()
        
        return resultHash
    }

    // Вспомогательный метод для получения хеша из SecTrust
    private static func getHashFromTrust(_ trust: SecTrust) -> String? {
        // Сначала оцениваем trust
        var error: CFError?
        let evaluationSucceeded = SecTrustEvaluateWithError(trust, &error)
        
        guard evaluationSucceeded else {
            print("⚠️ Trust evaluation failed: \(error?.localizedDescription ?? "unknown error")")
            return nil
        }
        
        // Получаем сертификат
        guard let certificate = SecTrustGetCertificateAtIndex(trust, 0) else {
            print("⚠️ No certificate found")
            return nil
        }
        
        // Получаем публичный ключ
        let publicKey = SecCertificateCopyKey(certificate)
        guard let publicKey = publicKey else {
            print("⚠️ No public key found")
            return nil
        }
        
        // Получаем данные публичного ключа
        var keyCopyError: Unmanaged<CFError>?
        guard let keyData = SecKeyCopyExternalRepresentation(publicKey, &keyCopyError) as Data? else {
            print("⚠️ Failed to copy public key: \(keyCopyError?.takeRetainedValue().localizedDescription ?? "unknown")")
            return nil
        }
        
        // Вычисляем SHA256
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        keyData.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(keyData.count), &hash)
        }
        
        return Data(hash).base64EncodedString()
    }
    
    // Альтернативный метод через URLProtocol
    private static func setupURLProtocolInterceptor() {
        // Регистрируем кастомный URLProtocol для перехвата
        URLProtocol.registerClass(GRPCURLProtocol.self)
        print("✅ URLProtocol зарегистрирован для перехвата")
    }
}

