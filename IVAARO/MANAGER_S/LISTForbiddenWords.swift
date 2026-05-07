//
//  LISTForbiddenWords.swift
//  IVAARO
//
//  Created by Evgeniy on 21.07.2025.
//

import Foundation

class SearchForbiddenWords {
    
    let forbiddenWords: [String] = {
        guard let url = Bundle.main.url(forResource: "words", withExtension: "txt"),
              let content = try? String(contentsOf: url) else { return [] }
        return content.components(separatedBy: .newlines)
    }()
//
//    // Функция проверки
    func containsBadWord( text: String) -> Bool {
        let lowercasedText = text.lowercased()
        return forbiddenWords.contains { badWord in
            lowercasedText.contains(badWord.lowercased())
        }
    }

    


    // Функция проверки плохих слов с учётом замен символов и корней слов
//    func containsBadWord3(text: String) -> Bool {
//        let normalizedText = text
//            .lowercased()
//            .replacingOccurrences(of: "[@#$%^&*]", with: "а", options: .regularExpression) // Заменяет "еб@ть" на "ебать"
//            .replacingOccurrences(of: " ", with: "") // Удаляет пробелы внутри слова (на случай "е б а т ь")
//        
//        return forbiddenWords.contains { badWord in
//            
//            normalizedText.contains(badWord) // Проверяет вхождение корня
//            
//        }
//    }
    
    func containsBadWord3(text: String) -> Bool {
        let normalizedText = text
            .lowercased()
            .replacingOccurrences(of: "[@#$%^&*]", with: "а", options: .regularExpression)
            .replacingOccurrences(of: " ", with: "")
        
        print("🔍 Проверка слова:")
        print("   Исходный текст: '\(text)'")
        print("   Нормализованный: '\(normalizedText)'")
    
        
        let result = forbiddenWords.contains { badWord in
            let contains = normalizedText.contains(badWord)
            if contains {
                print("   ❌ Найдено запрещенное слово: '\(badWord)'")
            }
            return contains
        }
        
        print("   Результат проверки: \(result ? "❌ Есть плохие слова" : "✅ Чисто")")
        print("---")
        
        return result
    }
    
}

extension String {
    func levenshteinDistance(to string: String) -> Int {
        let empty = Array(repeating: 0, count: string.count)
        var last = [Int](0...string.count)
        
        for (i, char1) in self.enumerated() {
            var cur = [i + 1] + empty
            for (j, char2) in string.enumerated() {
                cur[j + 1] = char1 == char2 ? last[j] : Swift.min(last[j], last[j + 1], cur[j]) + 1
            }
            last = cur
        }
        return last.last!
    }
}
