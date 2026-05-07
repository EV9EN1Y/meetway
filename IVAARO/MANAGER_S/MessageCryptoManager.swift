////
////  MessageCryptoManager.swift
////  IVAARO
////
////  Created by Evgeniy on 19.11.2025.
////
//
//
import Foundation
import CryptoKit



//
//class MessageCryptoManager {
//    
//    // Улучшенная генерация ключа с солью
//  
//       private static func getChatKey(user1: String, user2: String) -> SymmetricKey {
//           let participants = [user1, user2].sorted()
//           
//          
//           
//           let t2t = jkg().uu + jkg().x
//           let chatKeyString = "\(t2t)_\(participants[0])_\(participants[1])"
//           
//           // Увеличиваем сложность
//           var keyData = Data(chatKeyString.utf8)
//           for _ in 0..<100000 { 
//               keyData = Data(SHA256.hash(data: keyData))
//           }
//           
//           return SymmetricKey(data: keyData)
//       }
//    
//    // Улучшенное шифрование с обработкой ошибок
//    static func encryptMessage(_ text: String, chatBetween user1: String, and user2: String) -> String? {
//        guard !text.isEmpty, let data = text.data(using: .utf8) else {
//            print("❌ Пустой текст или ошибка кодирования")
//            return nil
//        }
//        
//        do {
//            let key = getChatKey(user1: user1, user2: user2)
//            let sealedBox = try AES.GCM.seal(data, using: key)
//            
//            guard let combined = sealedBox.combined else {
//                print("❌ Не удалось получить combined данные")
//                return nil
//            }
//            
//            return combined.base64EncodedString()
//        } catch {
//            print("❌ Ошибка шифрования: \(error.localizedDescription)")
//            return nil
//        }
//    }
//    
//    // Улучшенное дешифрование с валидацией
//    static func decryptMessage(_ encryptedText: String, chatBetween user1: String, and user2: String ) -> String? {
//        guard !encryptedText.isEmpty else {
//            print("❌ Пустой зашифрованный текст")
//            return nil
//        }
//        
//        guard let combinedData = Data(base64Encoded: encryptedText) else {
//            print("❌ Ошибка декодирования Base64")
//            return nil
//        }
//        
//        do {
//            let key = getChatKey(user1: user1, user2: user2)
//            let sealedBox = try AES.GCM.SealedBox(combined: combinedData)
//            let decryptedData = try AES.GCM.open(sealedBox, using: key)
//            
//            guard let decryptedText = String(data: decryptedData, encoding: .utf8) else {
//                print("❌ Ошибка преобразования данных в строку")
//                return nil
//            }
//            
//            return decryptedText
//        } catch {
//            print("❌ Ошибка дешифрования: \(error.localizedDescription)")
//            return nil
//        }
//    }
//    
//    
//    
//    
//    
//
//}
//
//

class MessageCryptoManager {
    
    // Улучшенная генерация ключа с солью
    private static func getChatKey(user1: String, user2: String) -> SymmetricKey {
        let participants = [user1, user2].sorted()
        let t2t = jkg().uu + jkg().x
        let chatKeyString = "\(t2t)_\(participants[0])_\(participants[1])"
        
        var keyData = Data(chatKeyString.utf8)
        for _ in 0..<100000 {
            keyData = Data(SHA256.hash(data: keyData))
        }
        
        return SymmetricKey(data: keyData)
    }
    
    // 🔥 УЛУЧШЕНИЕ 1: Обработка пустых строк
    static func encryptMessage(_ text: String, chatBetween user1: String, and user2: String) -> String? {
        // 🔥 ДОПОЛНИТЕЛЬНАЯ ПРОВЕРКА для пустых строк
        guard let data = text.data(using: .utf8) else {
            print("❌ Ошибка кодирования текста в UTF8")
            return nil
        }
        
        // 🔥 ОСОБЫЙ СЛУЧАЙ: Пустая строка
        if text.isEmpty {
            print("⚠️ Шифрование пустой строки (возможно фото без текста)")
            // Шифруем специальный маркер для пустых сообщений
            let emptyMarker = "__EMPTY_PHOTO_MESSAGE__"
            guard let markerData = emptyMarker.data(using: .utf8) else {
                print("❌ Не удалось закодировать маркер пустого сообщения")
                return nil
            }
            return encryptData(markerData, user1: user1, user2: user2)
        }
        
        // 🔥 ОБЫЧНОЕ ШИФРОВАНИЕ для непустых строк
        return encryptData(data, user1: user1, user2: user2)
    }
    
    // 🔥 УЛУЧШЕНИЕ 2: Вынесена общая логика шифрования
    private static func encryptData(_ data: Data, user1: String, user2: String) -> String? {
        do {
            let key = getChatKey(user1: user1, user2: user2)
            let sealedBox = try AES.GCM.seal(data, using: key)
            
            guard let combined = sealedBox.combined else {
                print("❌ Не удалось получить combined данные")
                return nil
            }
            
            return combined.base64EncodedString()
        } catch {
            print("❌ Ошибка шифрования: \(error.localizedDescription)")
            return nil
        }
    }
    
    // 🔥 УЛУЧШЕНИЕ 3: Обработка пустых сообщений при дешифровании
    static func decryptMessage(_ encryptedText: String, chatBetween user1: String, and user2: String) -> String? {
        guard !encryptedText.isEmpty else {
            print("❌ Пустой зашифрованный текст")
            return ""
        }
        
        guard let combinedData = Data(base64Encoded: encryptedText) else {
            print("❌ Ошибка декодирования Base64")
            return nil
        }
        
        do {
            let key = getChatKey(user1: user1, user2: user2)
            let sealedBox = try AES.GCM.SealedBox(combined: combinedData)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            
            // 🔥 ПРОВЕРКА: Это специальный маркер пустого сообщения?
            if let decryptedString = String(data: decryptedData, encoding: .utf8),
               decryptedString == "__EMPTY_PHOTO_MESSAGE__" {
                print("✅ Дешифрован пустой маркер (фото без текста)")
                return "" // Возвращаем пустую строку для фото без текста
            }
            
            // 🔥 ОБЫЧНОЕ ДЕШИФРОВАНИЕ
            guard let decryptedText = String(data: decryptedData, encoding: .utf8) else {
                print("❌ Ошибка преобразования данных в строку")
                return nil
            }
            
            return decryptedText
        } catch {
            print("❌ Ошибка дешифрования: \(error.localizedDescription)")
            return nil
        }
    }
    

}
