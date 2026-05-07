// MediaCacheManager.swift
import UIKit
import Foundation
import AVFoundation

import SwiftUI
import Photos

//MARK: РАБОТА С ФОТО
class MediaCacheManager {
    static let shared = MediaCacheManager()
    
    private let cacheDirectory: URL
    private let maxCacheSize: Int64 = 2 * 1024 * 1024 * 1024 // 2GB
    private let fileManager = FileManager.default
    private let queue = DispatchQueue(label: "com.ivaaro.mediacache", attributes: .concurrent)
    
  
    
    // Отслеживаем активные загрузки
    private var activeDownloads: Set<String> = []
    private let maxConcurrentDownloads = 2 // Максимум 2 одновременные загрузки
    
    private init() {
        // Создаем директорию для кэша
        let cachesDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        cacheDirectory = cachesDirectory.appendingPathComponent("MediaCache", isDirectory: true)
        
        createCacheDirectory()
        setupCacheMonitoring()
    }
    
    // MARK: - Основные методы
    
    /// Получить изображение из кэша
    func getImage(for messageId: String, mediaURL: String?) -> UIImage? {
        guard let mediaURL = mediaURL, !mediaURL.isEmpty else { return nil }
        
    //    print("🔍 Проверяем кэш для: \(messageId)")
        
        // 1. Проверяем локальный файл
        if let localImage = loadFromFileSystem(messageId: messageId) {
         //   print("✅ Фото из кэша: \(messageId)")
            return localImage
        }
        
        return nil
    }
    
    /// Сохранить изображение в кэш
    func saveImage(_ image: UIImage, messageId: String, mediaURL: String) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            
            // 1. Сохраняем в файловую систему
            self.saveToFileSystem(image: image, messageId: messageId)
            
            // 2. Проверяем размер кэша
            self.checkAndCleanCacheIfNeeded()
            
            // 3. Сохраняем метаданные
            self.saveMetadata(messageId: messageId, mediaURL: mediaURL)
            
            print("💾 Сохранено в кэш: \(messageId)")
        }
    }
    
    /// Загрузить фото с сервера (если нет в кэше)
    func downloadImageIfNeeded(messageId: String, urlString: String) {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            // Проверяем, не загружается ли уже
            if self.isDownloading(messageId: messageId) {
                print("⚠️ Уже загружается: \(messageId)")
                return
            }
            
            // Проверяем, есть ли уже в кэше
            if self.loadFromFileSystem(messageId: messageId) != nil {
                print("✅ Уже есть в кэше: \(messageId)")
                return
            }
            
            print("⏬ Начинаем загрузку: \(messageId)")
            
            // Извлекаем данные из URL
            guard let userId = self.extractUserId(from: urlString),
                  let photoUUID = self.extractPhotoUUID(from: urlString) else {
                print("❌ Не могу извлечь данные из URL: \(urlString)")
                return
            }
            
            // Помечаем как загружающееся
            self.queue.async(flags: .barrier) { [weak self] in
                self?.activeDownloads.insert(messageId)
                print("➕ Начинаем загрузку: \(messageId)")
            }
            
            // Загружаем через ObjectStorageYandex
            let storage = ObjectStorageYandex()
            storage.downloadImage(photoUUID: photoUUID, userId: userId) { [weak self] result in
                print("📥 === РЕЗУЛЬТАТ ЗАГРУЗКИ ===")
                print("📌 Message ID: \(messageId)")
                
                // Удаляем из активных загрузок
                self?.queue.async(flags: .barrier) {
                    self?.activeDownloads.remove(messageId)
                    print("🗑️ Завершена загрузка: \(messageId)")
                }
                
                switch result {
                case .success(let image):
                    print("✅ Фото загружено успешно")
                    print("   - Размер: \(image.size.width)x\(image.size.height)")
                    
                    // Сохраняем в кэш
                    self?.saveImage(image, messageId: messageId, mediaURL: urlString)
                    
                    // Отправляем уведомление о загрузке
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(
                            name: Notification.Name("MediaDownloaded"),
                            object: nil,
                            userInfo: ["messageId": messageId]
                        )
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки: \(error.localizedDescription)")
                }
            }
        }
    }
    
    /// Очистить кэш для конкретного сообщения
    func removeCache(for messageId: String) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            
            let fileURL = self.cacheDirectory.appendingPathComponent("\(messageId).jpg")
            let metaURL = self.cacheDirectory.appendingPathComponent("\(messageId).meta")
            
            do {
                if self.fileManager.fileExists(atPath: fileURL.path) {
                    try self.fileManager.removeItem(at: fileURL)
                }
                if self.fileManager.fileExists(atPath: metaURL.path) {
                    try self.fileManager.removeItem(at: metaURL)
                }
                
                print("🗑️ Удален кэш для: \(messageId)")
            } catch {
                print("❌ Ошибка удаления кэша: \(error)")
            }
        }
    }
    
    /// Полностью очистить кэш
    func clearAllCache() {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            
            do {
                let contents = try self.fileManager.contentsOfDirectory(at: self.cacheDirectory,
                                                                       includingPropertiesForKeys: nil)
                for item in contents {
                    try self.fileManager.removeItem(at: item)
                }
                
                print("🧹 Весь кэш очищен")
            } catch {
                print("❌ Ошибка очистки кэша: \(error)")
            }
        }
    }
    
    /// Получить текущий размер кэша
    func getCacheSize() -> Int64 {
        do {
            let contents = try fileManager.contentsOfDirectory(at: cacheDirectory,
                                                              includingPropertiesForKeys: [.fileSizeKey])
            let totalSize = contents.reduce(0) { (size, url) -> Int64 in
                do {
                    let resourceValues = try url.resourceValues(forKeys: [.fileSizeKey])
                    return size + Int64(resourceValues.fileSize ?? 0)
                } catch {
                    return size
                }
            }
            return totalSize
        } catch {
            return 0
        }
    }
    
    // MARK: - Приватные методы
    
    private func createCacheDirectory() {
        if !fileManager.fileExists(atPath: cacheDirectory.path) {
            do {
                try fileManager.createDirectory(at: cacheDirectory,
                                               withIntermediateDirectories: true)
                print("📁 Создана директория кэша: \(cacheDirectory.path)")
            } catch {
                print("❌ Ошибка создания директории кэша: \(error)")
            }
        }
    }
    
    private func saveToFileSystem(image: UIImage, messageId: String) {
        let fileURL = cacheDirectory.appendingPathComponent("\(messageId).jpg")
        
        if let data = image.jpegData(compressionQuality: 0.7) {
            do {
                try data.write(to: fileURL)
                
                // Устанавливаем дату последнего доступа
                var attributes = [FileAttributeKey: Any]()
                attributes[.modificationDate] = Date()
                try fileManager.setAttributes(attributes, ofItemAtPath: fileURL.path)
            } catch {
                print("❌ Ошибка сохранения изображения: \(error)")
            }
        }
    }
    
    private func loadFromFileSystem(messageId: String) -> UIImage? {
        let fileURL = cacheDirectory.appendingPathComponent("\(messageId).jpg")
        
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        // Обновляем дату последнего доступа
        updateLastAccessDate(for: fileURL)
        
        if let data = try? Data(contentsOf: fileURL) {
            return UIImage(data: data)
        }
        
        return nil
    }
    
    private func updateLastAccessDate(for fileURL: URL) {
        var attributes = [FileAttributeKey: Any]()
        attributes[.modificationDate] = Date()
        try? fileManager.setAttributes(attributes, ofItemAtPath: fileURL.path)
    }
    
    private func saveMetadata(messageId: String, mediaURL: String) {
        let metaURL = cacheDirectory.appendingPathComponent("\(messageId).meta")
        let metadata: [String: Any] = [
            "messageId": messageId,
            "mediaURL": mediaURL,
            "timestamp": Date().timeIntervalSince1970,
            "size": getFileSize(for: messageId) ?? 0
        ]
        
        do {
            let data = try JSONSerialization.data(withJSONObject: metadata)
            try data.write(to: metaURL)
        } catch {
            print("❌ Ошибка сохранения метаданных: \(error)")
        }
    }
    
    private func getFileSize(for messageId: String) -> Int64? {
        let fileURL = cacheDirectory.appendingPathComponent("\(messageId).jpg")
        
        do {
            let attributes = try fileManager.attributesOfItem(atPath: fileURL.path)
            return attributes[.size] as? Int64
        } catch {
            return nil
        }
    }
    
    private func checkAndCleanCacheIfNeeded() {
        let currentSize = getCacheSize()
        
        if currentSize > maxCacheSize {
            print("⚠️ Превышен размер кэша: \(formatBytes(currentSize))")
            cleanupOldFiles(targetSize: Int64(Double(maxCacheSize) * 0.7))
        }
    }
    
    private func cleanupOldFiles(targetSize: Int64) {
        do {
            let contents = try fileManager.contentsOfDirectory(at: cacheDirectory,
                                                              includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey])
            
            // Сортируем по дате (старые первыми)
            let sortedFiles = contents.sorted { (url1, url2) -> Bool in
                do {
                    let date1 = try url1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate ?? Date.distantPast
                    let date2 = try url2.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate ?? Date.distantPast
                    return date1 < date2
                } catch {
                    return true
                }
            }
            
            var currentSize = getCacheSize()
            var removedCount = 0
            
            for fileURL in sortedFiles {
                if currentSize <= targetSize {
                    break
                }
                
                do {
                    let fileSize = try fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
                    try fileManager.removeItem(at: fileURL)
                    
                    // Удаляем соответствующий .meta файл
                    let metaURL = cacheDirectory.appendingPathComponent("\(fileURL.deletingPathExtension().lastPathComponent).meta")
                    if fileManager.fileExists(atPath: metaURL.path) {
                        try fileManager.removeItem(at: metaURL)
                    }
                    
                    currentSize -= Int64(fileSize)
                    removedCount += 1
                    
                    print("🗑️ Удален старый файл: \(fileURL.lastPathComponent)")
                    
                } catch {
                    print("❌ Ошибка удаления файла: \(error)")
                }
            }
            
            print("🧹 Очищено файлов: \(removedCount), новый размер: \(formatBytes(currentSize))")
            
        } catch {
            print("❌ Ошибка при очистке кэша: \(error)")
        }
    }
    
    private func setupCacheMonitoring() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            print("⚠️ Получено уведомление о нехватке памяти")
            self?.activeDownloads.removeAll()
        }
        
        // Очистка старых файлов при запуске
        DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 5) { [weak self] in
            self?.checkAndCleanCacheIfNeeded()
        }
    }
    
    private func isDownloading(messageId: String) -> Bool {
        return queue.sync {
            return activeDownloads.contains(messageId)
        }
    }
    
    // MARK: - Вспомогательные методы
    
    private func extractPhotoUUID(from urlString: String) -> String? {
        if let lastComponent = urlString.split(separator: "/").last {
            var fileName = String(lastComponent)
            if fileName.hasSuffix(".jpg") {
                fileName = String(fileName.dropLast(4))
            }
            return fileName
        }
        return nil
    }
    
    private func extractUserId(from urlString: String) -> String? {
        let components = urlString.split(separator: "/")
        for (index, component) in components.enumerated() {
            if component == "users" && index + 1 < components.count {
                return String(components[index + 1])
            }
        }
        return nil
    }
    
    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useGB, .useMB, .useKB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
    
    deinit {
        activeDownloads.removeAll()
    }
}



//MARK: РАБОТА С АУДИО
extension MediaCacheManager {
    
    // MARK: - Аудио методы
    
    /// Получить аудио из кэша
    func getAudio(for messageId: String, mediaURL: String?) -> URL? {
        guard let mediaURL = mediaURL, !mediaURL.isEmpty else { return nil }
        
      //  print("🔍 Проверяем аудио в кэше для: \(messageId)")
        
        // Проверяем локальный файл
        if let localAudioURL = loadAudioFromFileSystem(messageId: messageId) {
         //   print("✅ Аудио из кэша: \(messageId)")
            return localAudioURL
        }
        
        return nil
    }
    
    /// Сохранить аудио в кэш
    func saveAudio(_ audioURL: URL, messageId: String, mediaURL: String, duration: TimeInterval) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            
            // 1. Сохраняем в файловую систему
            self.saveAudioToFileSystem(sourceURL: audioURL, messageId: messageId, duration: duration)
            
            // 2. Проверяем размер кэша
            self.checkAndCleanCacheIfNeeded()
            
            // 3. Сохраняем метаданные
            self.saveAudioMetadata(messageId: messageId, mediaURL: mediaURL, duration: duration)
            
            print("💾 Аудио сохранено в кэш: \(messageId), длительность: \(duration)")
        }
    }
    
    /// Загрузить аудио с сервера (если нет в кэше)
    func downloadAudioIfNeeded(messageId: String, urlString: String, completion: ((Result<URL, Error>) -> Void)? = nil) {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            // Проверяем, не загружается ли уже
            if self.isDownloading(messageId: messageId) {
                print("⚠️ Аудио уже загружается: \(messageId)")
                return
            }
            
            // Проверяем, есть ли уже в кэше
            if self.loadAudioFromFileSystem(messageId: messageId) != nil {
                print("✅ Аудио уже есть в кэше: \(messageId)")
                completion?(.success(self.cacheDirectory.appendingPathComponent("\(messageId).m4a")))
                return
            }
            
            print("⏬ Начинаем загрузку аудио: \(messageId)")
            
            // Извлекаем данные из URL
            guard let userId = self.extractUserId(from: urlString),
                  let audioUUID = self.extractAudioUUID(from: urlString) else {
                print("❌ Не могу извлечь данные из аудио URL: \(urlString)")
                completion?(.failure(NSError(domain: "AudioError", code: -5, userInfo: [NSLocalizedDescriptionKey: "Invalid audio URL"])))
                return
            }
            
            // Помечаем как загружающееся
            self.queue.async(flags: .barrier) {
                self.activeDownloads.insert(messageId)
                print("➕ Начинаем загрузку аудио: \(messageId)")
            }
            
            // Загружаем через ObjectStorageYandex
            let storage = ObjectStorageYandex()
            storage.downloadAudio(audioUUID: audioUUID, userId: userId) { [weak self] result in
                print("📥 === РЕЗУЛЬТАТ ЗАГРУЗКИ АУДИО ===")
                print("📌 Message ID: \(messageId)")
                
                // Удаляем из активных загрузок
                self?.queue.async(flags: .barrier) {
                    self?.activeDownloads.remove(messageId)
                    print("🗑️ Завершена загрузка аудио: \(messageId)")
                }
                
                switch result {
                case .success((let tempURL, let duration)):
                    print("✅ Аудио загружено успешно")
                    print("   - Длительность: \(duration) секунд")
                    
                    // Сохраняем в кэш
                    self?.saveAudio(tempURL, messageId: messageId, mediaURL: urlString, duration: duration)
                    
                    // Отправляем уведомление о загрузке
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(
                            name: Notification.Name("AudioDownloaded"),
                            object: nil,
                            userInfo: ["messageId": messageId, "duration": duration]
                        )
                    }
                    
                    // Возвращаем кэшированный URL
                    if let cachedURL = self?.loadAudioFromFileSystem(messageId: messageId) {
                        completion?(.success(cachedURL))
                    } else {
                        completion?(.success(tempURL))
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки аудио: \(error.localizedDescription)")
                    completion?(.failure(error))
                }
            }
        }
    }
    
    /// Получить длительность аудио из кэша
    func getAudioDuration(for messageId: String) -> TimeInterval? {
        let metaURL = cacheDirectory.appendingPathComponent("\(messageId)_audio.meta")
        
        guard fileManager.fileExists(atPath: metaURL.path),
              let data = try? Data(contentsOf: metaURL),
              let metadata = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        return metadata["duration"] as? TimeInterval
    }
    
    // MARK: - Приватные методы для аудио
    
    private func saveAudioToFileSystem(sourceURL: URL, messageId: String, duration: TimeInterval) {
        let destinationURL = cacheDirectory.appendingPathComponent("\(messageId).m4a")
        
        do {
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
            
            // Устанавливаем дату последнего доступа
            var attributes = [FileAttributeKey: Any]()
            attributes[.modificationDate] = Date()
            try fileManager.setAttributes(attributes, ofItemAtPath: destinationURL.path)
            
        } catch {
            print("❌ Ошибка сохранения аудио: \(error)")
        }
    }
    
    private func loadAudioFromFileSystem(messageId: String) -> URL? {
        let fileURL = cacheDirectory.appendingPathComponent("\(messageId).m4a")
        
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        // Обновляем дату последнего доступа
        updateLastAccessDate(for: fileURL)
        
        return fileURL
    }
    
    private func saveAudioMetadata(messageId: String, mediaURL: String, duration: TimeInterval) {
        let metaURL = cacheDirectory.appendingPathComponent("\(messageId)_audio.meta")
        let metadata: [String: Any] = [
            "messageId": messageId,
            "mediaURL": mediaURL,
            "timestamp": Date().timeIntervalSince1970,
            "duration": duration,
            "type": "audio"
        ]
        
        do {
            let data = try JSONSerialization.data(withJSONObject: metadata)
            try data.write(to: metaURL)
        } catch {
            print("❌ Ошибка сохранения аудио метаданных: \(error)")
        }
    }
    
    private func extractAudioUUID(from urlString: String) -> String? {
        if let lastComponent = urlString.split(separator: "/").last {
            var fileName = String(lastComponent)
            if fileName.hasSuffix(".m4a") {
                fileName = String(fileName.dropLast(4))
            }
            return fileName
        }
        return nil
    }
}

//MARK: РАБОТА С АУДИО ПРЕВЬЮ
extension MediaCacheManager {
    
    // MARK: - Аудио превью (для записи в чате)
    
    /// Сохранить аудио превью (запись из микрофона)
    func saveAudioPreview(_ audioURL: URL, previewId: String, duration: TimeInterval) -> URL? {
        print("💾 Сохраняю аудио превью: \(previewId)")
        print("   - Исходный путь: \(audioURL.path)")
        
        // Проверяем исходный файл
        guard FileManager.default.fileExists(atPath: audioURL.path) else {
            print("❌ Исходный файл не существует")
            return nil
        }
        
        // 🔥 ИСПРАВЛЕНО: Получаем размер до guard
        guard let sourceSize = getFileSize(url: audioURL), sourceSize > 1000 else {
            let actualSize = getFileSize(url: audioURL) ?? 0  // <-- Вот так получаем размер
            print("❌ Исходный файл слишком маленький: \(actualSize) байт")
            return nil
        }
        
        print("   - Размер исходного файла: \(sourceSize) байт")
        
        let destinationURL = cacheDirectory.appendingPathComponent("preview_\(previewId).m4a")
        
        do {
            // Удаляем старый файл если существует
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            
            // 🔥 Копируем файл
            try fileManager.copyItem(at: audioURL, to: destinationURL)
            
            // Проверяем скопированный файл
            guard let destSize = getFileSize(url: destinationURL), destSize > 1000 else {
                let actualDestSize = getFileSize(url: destinationURL) ?? 0
                print("❌ Скопированный файл поврежден: \(actualDestSize) байт")
                try? fileManager.removeItem(at: destinationURL) // Очищаем
                return nil
            }
            
            print("   - Размер скопированного файла: \(destSize) байт")
            
            // Сохраняем метаданные
            let metaURL = cacheDirectory.appendingPathComponent("preview_\(previewId)_audio.meta")
            let metadata: [String: Any] = [
                "previewId": previewId,
                "timestamp": Date().timeIntervalSince1970,
                "duration": duration,
                "type": "audio_preview",
                "fileSize": destSize
            ]
            
            let data = try JSONSerialization.data(withJSONObject: metadata)
            try data.write(to: metaURL)
            
            print("✅ Аудио превью сохранено: \(destinationURL.lastPathComponent)")
            return destinationURL
            
        } catch {
            print("❌ Ошибка сохранения аудио превью: \(error)")
            return nil
        }
    }

    private func getFileSize(url: URL) -> Int64? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.size] as? Int64
        } catch {
            return nil
        }
    }
    
    /// Получить аудио превью
    func getAudioPreview(previewId: String) -> URL? {
        let fileURL = cacheDirectory.appendingPathComponent("preview_\(previewId).m4a")
        
        guard fileManager.fileExists(atPath: fileURL.path) else {
            print("❌ Аудио превью не найдено: \(previewId)")
            return nil
        }
        
        print("✅ Нашел аудио превью: \(previewId)")
        return fileURL
    }
    
    /// Удалить аудио превью
    func removeAudioPreview(previewId: String) {
        let fileURL = cacheDirectory.appendingPathComponent("preview_\(previewId).m4a")
        let metaURL = cacheDirectory.appendingPathComponent("preview_\(previewId)_audio.meta")
        
        do {
            if fileManager.fileExists(atPath: fileURL.path) {
                try fileManager.removeItem(at: fileURL)
                print("🗑️ Удалил аудио превью файл: \(previewId)")
            }
            
            if fileManager.fileExists(atPath: metaURL.path) {
                try fileManager.removeItem(at: metaURL)
                print("🗑️ Удалил метаданные превью: \(previewId)")
            }
        } catch {
            print("⚠️ Ошибка удаления аудио превью: \(error)")
        }
    }
}




//MARK: видео

// ObjectStorageYandex+Video.swift
import Foundation
import AVFoundation

extension ObjectStorageYandex {
    
    /// Загрузить видео из Object Storage
//    func downloadVideo(videoUUID: String, userId: String, completion: @escaping (Result<URL, Error>) -> Void) { // Invalid redeclaration of 'downloadVideo(videoUUID:userId:completion:)'
//        let videoPath = "users/\(userId)/\(videoUUID).mp4"
//        
//        getIAMToken { result in // Cannot find 'getIAMToken' in scope
//            switch result {
//            case .success(let iamToken):
//                self.downloadFileFromObjectStorage(
//                    objectPath: videoPath,
//                    iamToken: iamToken,
//                    completion: completion
//                )
//            case .failure(let error):
//                completion(.failure(error))
//            }
//        }
//    }
    
    /// Загрузить видео в Object Storage
//    func uploadVideo(_ videoURL: URL, userId: String, completion: @escaping (Result<URL, Error>) -> Void) { // Invalid redeclaration of 'uploadVideo(_:userId:completion:)'
//        print("📤 Начинаю загрузку видео...")
//        
//        // Генерируем уникальный UUID для видео
//        let videoUUID = UUID().uuidString
//        let fileName = "\(videoUUID).mp4"
//        
//        let yandexVideoPath = "users/\(userId)/\(fileName)"
//        let folderId = "b1g1diqaf6vu2frdlvo8" // ID бакета Yandex Cloud
//        
//        getIAMToken { result in / /Cannot find 'getIAMToken' in scope
//            switch result {
//            case .success(let iamToken):
//                self.uploadFileToObjectStorage(
//                    fileURL: videoURL,
//                    folderId: folderId,
//                    objectName: yandexVideoPath,
//                    iamToken: iamToken,
//                    contentType: "video/mp4",
//                    completion: completion
//                )
//            case .failure(let error):
//                print("❌ Ошибка получения IAM токена: \(error)")
//                completion(.failure(error))
//            }
//        }
//    }
    
    // а это ObjectStorageYandex
    /// Сжать видео до 480p
    func compressVideo(_ inputURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        print("🎬 Начинаю сжатие видео (сохраняю пропорции)...")
        
        let asset = AVAsset(url: inputURL)
        
        // Создаем временный URL для сжатого видео
        let tempDirectory = FileManager.default.temporaryDirectory
        let outputURL = tempDirectory.appendingPathComponent("compressed_video_\(UUID().uuidString).mp4")
        
        // Удаляем старый файл если существует
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        // Используем MediumQuality пресет (он сжимает только качество, не меняет пропорции)
        guard let exportSession = AVAssetExportSession(
            asset: asset,
            presetName: AVAssetExportPresetMediumQuality
        ) else {
            print("❌ Не удалось создать сессию экспорта")
            completion(.failure(NSError(domain: "VideoCompression", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to create export session"])))
            return
        }
        
        // Простые настройки - НЕ МЕНЯЕМ РАЗМЕРЫ И ПРОПОРЦИИ
        exportSession.outputURL = outputURL
        exportSession.outputFileType = .mp4
        exportSession.shouldOptimizeForNetworkUse = true
        
        // ВАЖНО: НЕ используем videoComposition - это изменяет размеры!
        // exportSession.videoComposition = nil
        
        print("⏳ Экспорт видео начат (только сжатие качества)...")
        print("📏 Исходный файл: \(inputURL.lastPathComponent)")
        
        exportSession.exportAsynchronously {
            DispatchQueue.main.async {
                switch exportSession.status {
                case .completed:
                    // Проверяем размер результата
                    do {
                        let attributes = try FileManager.default.attributesOfItem(atPath: outputURL.path)
                        let fileSize = attributes[.size] as? Int64 ?? 0
                        let mbSize = Double(fileSize) / (1024 * 1024)
                        
                        print("✅ Видео успешно сжато!")
                        print("📏 Размер исходного: \(self.getFileSizeMB(url: inputURL)) MB")
                        print("📏 Размер сжатого: \(String(format: "%.2f", mbSize)) MB")
                        
                        completion(.success(outputURL))
                    } catch {
                        print("⚠️ Не удалось проверить размер файла: \(error)")
                        completion(.success(outputURL)) // Все равно успех
                    }
                    
                case .failed:
                    if let error = exportSession.error {
                        print("❌ Ошибка сжатия видео: \(error.localizedDescription)")
                        completion(.failure(error))
                    } else {
                        completion(.failure(NSError(domain: "VideoCompression", code: -2,
                            userInfo: [NSLocalizedDescriptionKey: "Export failed"])))
                    }
                    
                case .cancelled:
                    print("⚠️ Сжатие видео отменено")
                    completion(.failure(NSError(domain: "VideoCompression", code: -3,
                        userInfo: [NSLocalizedDescriptionKey: "Compression cancelled"])))
                        
                default:
                    completion(.failure(NSError(domain: "VideoCompression", code: -4,
                        userInfo: [NSLocalizedDescriptionKey: "Unknown export status"])))
                }
            }
        }
    }
}







// MediaCacheManager+Video.swift - полностью исправленная версия

import SwiftUI
import AVFoundation
import Photos

extension MediaCacheManager {
    /// Сохранить видео превью (запись из камеры до отправки)
    func saveVideoPreview(_ videoURL: URL, previewId: String, duration: TimeInterval, thumbnail: UIImage?) -> URL? {
        print("💾 Сохраняю видео превью: \(previewId)")
        print("   - Исходный путь: \(videoURL.path)")
        
        // Проверяем исходный файл
        guard FileManager.default.fileExists(atPath: videoURL.path) else {
            print("❌ Исходный файл не существует")
            return nil
        }
        
        guard let sourceSize = getFileSize(url: videoURL), sourceSize > 1000 else {
            let actualSize = getFileSize(url: videoURL) ?? 0
            print("❌ Исходный файл слишком маленький: \(actualSize) байт")
            return nil
        }
        
        print("   - Размер исходного файла: \(sourceSize) байт")
        
        let destinationURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId).mp4")
        
        do {
            // Удаляем старый файл если существует
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            
            // Копируем файл
            try fileManager.copyItem(at: videoURL, to: destinationURL)
            
            // Проверяем скопированный файл
            guard let destSize = getFileSize(url: destinationURL), destSize > 1000 else {
                let actualDestSize = getFileSize(url: destinationURL) ?? 0
                print("❌ Скопированный файл поврежден: \(actualDestSize) байт")
                try? fileManager.removeItem(at: destinationURL) // Очищаем
                return nil
            }
            
            print("   - Размер скопированного файла: \(destSize) байт")
            
            // Сохраняем превью если есть
            if let thumbnail = thumbnail {
                let thumbnailURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId)_thumb.jpg")
                if let data = thumbnail.jpegData(compressionQuality: 0.7) {
                    try data.write(to: thumbnailURL)
                }
            }
            
            // Сохраняем метаданные
            let metaURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId)_video.meta")
            let metadata: [String: Any] = [
                "previewId": previewId,
                "timestamp": Date().timeIntervalSince1970,
                "duration": duration,
                "type": "video_preview",
                "fileSize": destSize
            ]
            
            let data = try JSONSerialization.data(withJSONObject: metadata)
            try data.write(to: metaURL)
            
            print("✅ Видео превью сохранено: \(destinationURL.lastPathComponent)")
            return destinationURL
            
        } catch {
            print("❌ Ошибка сохранения видео превью: \(error)")
            return nil
        }
    }
    
    // 🔥 ЕСЛИ НЕТ МЕТОДА getFileSize, ДОБАВЬТЕ ЭТОТ ВСПОМОГАТЕЛЬНЫЙ МЕТОД
    
   
    
    /// Получить видео превью
    func getVideoPreview(previewId: String) -> URL? {
        let fileURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId).mp4")
        
        guard fileManager.fileExists(atPath: fileURL.path) else {
            print("❌ Видео превью не найдено: \(previewId)")
            return nil
        }
        
        print("✅ Нашел видео превью: \(previewId)")
        return fileURL
    }
    
    /// Получить превью видео превью
    func getVideoPreviewThumbnail(previewId: String) -> UIImage? {
        let thumbnailURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId)_thumb.jpg")
        
        guard fileManager.fileExists(atPath: thumbnailURL.path),
              let data = try? Data(contentsOf: thumbnailURL) else {
            return nil
        }
        
        return UIImage(data: data)
    }
    
    /// Удалить видео превью
    func removeVideoPreview(previewId: String) {
        let fileURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId).mp4")
        let thumbnailURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId)_thumb.jpg")
        let metaURL = cacheDirectory.appendingPathComponent("video_preview_\(previewId)_video.meta")
        
        do {
            if fileManager.fileExists(atPath: fileURL.path) {
                try fileManager.removeItem(at: fileURL)
                print("🗑️ Удалил видео превью файл: \(previewId)")
            }
            
            if fileManager.fileExists(atPath: thumbnailURL.path) {
                try fileManager.removeItem(at: thumbnailURL)
                print("🗑️ Удалил превью видео: \(previewId)")
            }
            
            if fileManager.fileExists(atPath: metaURL.path) {
                try fileManager.removeItem(at: metaURL)
                print("🗑️ Удалил метаданные видео превью: \(previewId)")
            }
        } catch {
            print("⚠️ Ошибка удаления видео превью: \(error)")
        }
    }
    
    /// Загрузить видео с сервера (если нет в кэше)
   
    //  Приватные методы для видео
    
    private func saveVideoToFileSystem(sourceURL: URL, messageId: String) {
        let destinationURL = cacheDirectory.appendingPathComponent("\(messageId).mp4")
        
        do {
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
            
            // Устанавливаем дату последнего доступа
            var attributes = [FileAttributeKey: Any]()
            attributes[.modificationDate] = Date()
            try fileManager.setAttributes(attributes, ofItemAtPath: destinationURL.path)
            
        } catch {
            print("❌ Ошибка сохранения видео: \(error)")
        }
    }
    
    private func saveVideoThumbnail(_ thumbnail: UIImage, messageId: String) {
        let thumbnailURL = cacheDirectory.appendingPathComponent("\(messageId)_thumb.jpg")
        
        if let data = thumbnail.jpegData(compressionQuality: 0.7) {
            do {
                try data.write(to: thumbnailURL)
            } catch {
                print("❌ Ошибка сохранения превью видео: \(error)")
            }
        }
    }
    
    private func loadVideoFromFileSystem(messageId: String) -> URL? {
        let fileURL = cacheDirectory.appendingPathComponent("\(messageId).mp4")
        
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        // Обновляем дату последнего доступа
        updateLastAccessDate(for: fileURL)
        
        return fileURL
    }
    
    private func saveVideoMetadata(messageId: String, mediaURL: String, duration: TimeInterval) {
        let metaURL = cacheDirectory.appendingPathComponent("\(messageId)_video.meta")
        let metadata: [String: Any] = [
            "messageId": messageId,
            "mediaURL": mediaURL,
            "timestamp": Date().timeIntervalSince1970,
            "duration": duration,
            "type": "video"
        ]
        
        do {
            let data = try JSONSerialization.data(withJSONObject: metadata)
            try data.write(to: metaURL)
        } catch {
            print("❌ Ошибка сохранения видео метаданных: \(error)")
        }
    }
    
    private func extractVideoUUID(from urlString: String) -> String? {
        if let lastComponent = urlString.split(separator: "/").last {
            var fileName = String(lastComponent)
            if fileName.hasSuffix(".mp4") {
                fileName = String(fileName.dropLast(4))
            }
            return fileName
        }
        return nil
    }
    
    private func getVideoDuration(from url: URL) -> TimeInterval {
        let asset = AVAsset(url: url)
        let duration = asset.duration
        return CMTimeGetSeconds(duration)
    }
    
    private func generateVideoThumbnail(from url: URL) -> UIImage? {
        let asset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.maximumSize = CGSize(width: 300, height: 300)
        
        let time = CMTime(seconds: 0.5, preferredTimescale: 600)
        
        do {
            let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
            return UIImage(cgImage: cgImage)
        } catch {
            print("❌ Ошибка генерации превью видео: \(error)")
            return nil
        }
    }
    
    /// Получить видео из кэша
    func getVideo(for messageId: String, mediaURL: String?) -> URL? {
        guard let mediaURL = mediaURL, !mediaURL.isEmpty else { return nil }
        
        print("🔍 Проверяем видео в кэше для: \(messageId)")
        
        // Проверяем локальный файл
        if let localVideoURL = loadVideoFromFileSystem(messageId: messageId) {
            print("✅ Видео из кэша: \(messageId)")
            return localVideoURL
        }
        
        return nil
    }
    
    /// Сохранить видео в кэш
    func saveVideo(_ videoURL: URL, messageId: String, mediaURL: String, duration: TimeInterval, thumbnail: UIImage?) {
        queue.async(flags: .barrier) { [weak self] in
            guard let strongSelf = self else { return }
            
            // 1. Сохраняем в файловую систему
            strongSelf.saveVideoToFileSystem(sourceURL: videoURL, messageId: messageId)
            
            // 2. Сохраняем превью если есть
            if let thumbnail = thumbnail {
                strongSelf.saveVideoThumbnail(thumbnail, messageId: messageId)
            }
            
            // 3. Проверяем размер кэша
            strongSelf.checkAndCleanCacheIfNeeded()
            
            // 4. Сохраняем метаданные
            strongSelf.saveVideoMetadata(messageId: messageId, mediaURL: mediaURL, duration: duration)
            
            print("💾 Видео сохранено в кэш: \(messageId), длительность: \(duration)")
        }
    }
    
    /// Получить длительность видео из кэша
    func getVideoDuration(for messageId: String) -> TimeInterval? {
        let metaURL = cacheDirectory.appendingPathComponent("\(messageId)_video.meta")
        
        guard fileManager.fileExists(atPath: metaURL.path),
              let data = try? Data(contentsOf: metaURL),
              let metadata = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        return metadata["duration"] as? TimeInterval
    }
    
    /// Получить превью видео из кэша
    func getVideoThumbnail(for messageId: String) -> UIImage? {
        let thumbnailURL = cacheDirectory.appendingPathComponent("\(messageId)_thumb.jpg")
        
        guard fileManager.fileExists(atPath: thumbnailURL.path),
              let data = try? Data(contentsOf: thumbnailURL) else {
            return nil
        }
        
        return UIImage(data: data)
    }
}


