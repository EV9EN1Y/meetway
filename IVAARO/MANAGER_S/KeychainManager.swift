////
////  KeychainManager.swift
////  IVAARO
////
////  Created by Evgeniy on 19.11.2025.
////
//
//// KeychainManager.swift

import Security
import Foundation
import UIKit

class KeychainManager {
    static let service = "com.ivaaro.chats"
    static let keyAccount = "messageEncryptionKey"
  
    
    static func saveKey(_ key: String) -> Bool {
        guard let keyData = key.data(using: .utf8) else {
            print("❌ Не удалось преобразовать ключ в Data")
            return false
        }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: keyAccount,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Удаляем старый ключ
        SecItemDelete(query as CFDictionary)
        
        // Сохраняем новый
        let status = SecItemAdd(query as CFDictionary, nil)
        let success = status == errSecSuccess
        print("💾 Ключ сохранен в Keychain: \(success ? "УСПЕХ" : "ОШИБКА \(status)")")
        return success
    }
    
    static func loadKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: keyAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        
        guard status == errSecSuccess,
              let keyData = item as? Data,
              let key = String(data: keyData, encoding: .utf8) else {
            print("🔍 Ключ не найден в Keychain или ошибка: \(status)")
            return nil
        }
        
        print("📥 Ключ загружен из Keychain, длина: \(key.count) символов")
        return key
    }
    
    // Удаляем ключ (для сброса)
    static func deleteKey() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: keyAccount
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        let success = status == errSecSuccess
        print("🗑️ Ключ удален из Keychain: \(success ? "УСПЕХ" : "ОШИБКА \(status)")")
        return success
    }
    
    static func generateRandomKey() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        let keyData = Data(bytes)
        return keyData.base64EncodedString()
    }

}






class KeychainHelper {
    static let shared = KeychainHelper()
    private init() {}
    
    func save(_ data: String, for key: String) -> Bool {
        print("🔐 Keychain SAVE для ключа '\(key)', длина данных: \(data.count)")
        
        guard let data = data.data(using: .utf8) else {
            print("❌ Не удалось преобразовать строку в Data")
            return false
        }
        
        // 🔥 УДАЛЯЕМ старый ключ
        delete(for: key)
        
        // 🔥 СОЗДАЕМ новый запрос
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            
            // 🔥 ВАЖНО: Правильные права доступа
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
            // Используем AfterFirstUnlock, а не AfterFirstUnlockThisDeviceOnly
        ]
        
        // 🔥 Пробуем сохранить
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status == errSecSuccess {
            print("✅ Keychain SAVE: УСПЕХ")
            return true
        } else {
            print("❌ Keychain SAVE: ОШИБКА \(status)")
            
            // 🔥 Расшифровка ошибок
            let errorMessages = [
                errSecDuplicateItem: "Дублирующийся элемент (не удалился старый)",
                errSecItemNotFound: "Элемент не найден",
                errSecAuthFailed: "Ошибка аутентификации",
                errSecInteractionNotAllowed: "Взаимодействие не разрешено",
                errSecParam: "Неверный параметр",
                errSecAllocate: "Ошибка выделения памяти",
                errSecNotAvailable: "Keychain недоступен",
                errSecDecode: "Ошибка декодирования"
            ]
            
            if let message = errorMessages[status] {
                print("   - \(message)")
            } else {
                print("   - Неизвестная ошибка: \(status)")
            }
            
            // 🔥 ПРОБУЕМ ВТОРОЙ ВАРИАНТ: Обновление существующего
            if status == errSecDuplicateItem {
                print("🔄 Пробуем обновить существующий элемент...")
                return update(data, for: key)
            }
            
            return false
        }
    }
    
    // 🔥 ДОБАВЬТЕ ФУНКЦИЮ ОБНОВЛЕНИЯ
    private func update(_ data: Data, for key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        
        if status == errSecSuccess {
            print("✅ Keychain UPDATE: УСПЕХ")
            return true
        } else {
            print("❌ Keychain UPDATE: ОШИБКА \(status)")
            return false
        }
    }
    
    func get(for key: String) -> String? {
        print("🔐 Keychain GET для ключа '\(key)'")
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess {
            if let data = dataTypeRef as? Data,
               let value = String(data: data, encoding: .utf8) {
                print("✅ Keychain GET: УСПЕХ, длина = \(value.count)")
                return value
            }
        } else {
            print("❌ Keychain GET: ОШИБКА или не найдено, статус = \(status)")
        }
        
        return nil
    }
    
    func delete(for key: String) -> Bool {
        print("🔐 Keychain DELETE для ключа '\(key)'")
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status == errSecSuccess || status == errSecItemNotFound {
            print("✅ Keychain DELETE: УСПЕХ (или элемент не найден)")
            return true
        } else {
            print("❌ Keychain DELETE: ОШИБКА \(status)")
            return false
        }
    }
    
    func hasToken(for key: String) -> Bool {
        return get(for: key) != nil
    }
}
