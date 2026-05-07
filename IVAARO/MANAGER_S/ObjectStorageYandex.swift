//
//  ObjectStorageYandex.swift
//  IVAARO
//
//  Created by Evgeniy on 10.07.2025.
//

import Foundation
import AWSS3
import AVFAudio
import AVFoundation

class ObjectStorageYandex {
    private let bucketName = "baket-ivaaro" // Исправлено название бакета
    
    /// СОХРАНИТЬ ФОТО (первоначальное сохранение)

    func uploadImage(_ image: UIImage, userId: String, completion: @escaping (Result<URL, Error>) -> Void) {
        
        guard let imageData = image.jpegData(compressionQuality: 0.4) else {
            
            return completion(.failure(NSError(domain: "ImageError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to Data"])))
        }
        
        let photoUUID = UUID().uuidString
        let key = "users/\(userId)/\(photoUUID).jpg"
        
        let request = AWSS3PutObjectRequest()!
        request.bucket = "baket-ivaaro"
        request.key = key
        request.body = imageData
        request.contentType = "image/jpeg"
        request.contentLength = NSNumber(value: imageData.count) // Важно!
        
        AWSS3.default().putObject(request) { _, error in
            if let error = error {
             //   print(" ОШИБКА = Full error: \(error)")
                completion(.failure(error))
            } else {
              //  print("photoUUID=========================================================================\(photoUUID)")
            //    print("кейкейкейкейкейкейкейкейкейкей\(key)аааааа")
                let url = URL(string: "https://storage.yandexcloud.net/baket-ivaaro/\(key)")! // Thread 41: Fatal error: Unexpectedly found nil while unwrapping an Optional value
            //    print("🤗🤗🤗🤗🤗🤗   🤗🤗🤗сохраненная ссылка на фото в хранилище Yandex: \(url)")
                completion(.success(url))
            }
        }
    }
    // 
    

    
    
    
    
 
    
    /// ЗАГРУЗИТЬ ФОТО
    func downloadImage(photoUUID: String, userId: String, completion: @escaping (Result<UIImage, Error>) -> Void) {
        
      //  print("----------------Original photoUUID: начало\(photoUUID)конец") // что приходит
        
        var myUUIDPhoto = ""
        if let lastPathComponent = URL(string: photoUUID)?.lastPathComponent {
            let photoUUID = lastPathComponent.replacingOccurrences(of: ".jpg", with: "")
          //  print(photoUUID)
            myUUIDPhoto = photoUUID
        }
        
        let key = "users/\(userId)/\(myUUIDPhoto).jpg"
        let request = AWSS3GetObjectRequest()!
        request.bucket = bucketName
        request.key = key

        AWSS3.default().getObject(request) { response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = response?.body as? Data,
                  let image = UIImage(data: data) else {
                completion(.failure(NSError(domain: "ImageError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to decode image"])))
                return
            }
            
            completion(.success(image))
        }
    }
    
    
    /// УДАЛИТЬ ФОТО
    func deleteImage(photoUUID: String, userId: String, completion: @escaping (Error?) -> Void) {
        let key = "users/\(userId)/\(photoUUID).jpg"
        let request = AWSS3DeleteObjectRequest()!
        request.bucket = bucketName
        request.key = key

        AWSS3.default().deleteObject(request) { _, error in
            completion(error)
        }
    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    // MARK: - Аудио функции (новые)
    // MARK: - Аудио функции (новые)
    // MARK: - Аудио функции (новые)
    // MARK: - Аудио функции (новые)
    // MARK: - Аудио функции (новые)
    // MARK: - Аудио функции (новые)
     
     /// ЗАПИСАТЬ И ЗАГРУЗИТЬ АУДИО
     func recordAndUploadAudio(
         userId: String,
         maxDuration: TimeInterval = 300, // 5 минут
         bitRate: Int = 64000, // 64 kbps
         completion: @escaping (Result<(URL, TimeInterval), Error>) -> Void
     ) -> AVAudioRecorder? {
         print("🎙️ Начинаем запись аудио для пользователя: \(userId)")
         
         // Настройка сессии аудио
         let audioSession = AVAudioSession.sharedInstance()
         do {
             try audioSession.setCategory(.playAndRecord, mode: .default)
             try audioSession.setActive(true)
             print("✅ Аудио сессия настроена")
         } catch {
             print("❌ Ошибка настройки аудио сессии: \(error)")
             completion(.failure(error))
             return nil
         }
         
         // Настройка URL для записи
         let audioUUID = UUID().uuidString
         let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
         let localAudioURL = documentsPath.appendingPathComponent("\(audioUUID).m4a")
         
         // Настройки записи
         let settings: [String: Any] = [
             AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
             AVSampleRateKey: 44100.0,
             AVNumberOfChannelsKey: 1,
             AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
             AVEncoderBitRateKey: bitRate
         ]
         
         // Создание рекордера
         do {
             let recorder = try AVAudioRecorder(url: localAudioURL, settings: settings)
             recorder.isMeteringEnabled = true
             recorder.prepareToRecord()
             recorder.record(forDuration: maxDuration)
             
             print("🎤 Запись начата, максимальная длительность: \(maxDuration) секунд")
             
             // Через 5 секунд проверим, идет ли запись
             DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                 if recorder.isRecording {
                     print("✅ Запись успешно продолжается...")
                 }
             }
             
             // Автоматическая остановка и загрузка по истечении времени
             DispatchQueue.main.asyncAfter(deadline: .now() + maxDuration) {
                 if recorder.isRecording {
                     print("⏰ Автоматическая остановка записи (достигнут лимит)")
                     self.stopRecordingAndUpload(recorder: recorder, userId: userId, audioUUID: audioUUID, completion: completion)
                 }
             }
             
             return recorder
             
         } catch {
             print("❌ Ошибка создания рекордера: \(error)")
             completion(.failure(error))
             return nil
         }
     }
     
     /// ОСТАНОВИТЬ ЗАПИСЬ И ЗАГРУЗИТЬ
     func stopRecordingAndUpload(
         recorder: AVAudioRecorder,
         userId: String,
         audioUUID: String,
         completion: @escaping (Result<(URL, TimeInterval), Error>) -> Void
     ) {
         print("🛑 Останавливаем запись...")
         
         let duration = recorder.currentTime
         recorder.stop()
         
         print("📊 Длительность записи: \(duration) секунд")
         
         // Даем время на завершение записи
         DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
             self.uploadAudioFile(localURL: recorder.url, userId: userId, audioUUID: audioUUID, duration: duration, completion: completion)
         }
     }
     
     /// ЗАГРУЗИТЬ АУДИОФАЙЛ В OBJECT STORAGE
     private func uploadAudioFile(
         localURL: URL,
         userId: String,
         audioUUID: String,
         duration: TimeInterval,
         completion: @escaping (Result<(URL, TimeInterval), Error>) -> Void
     ) {
         print("📤 Загружаем аудио файл...")
         print("📍 Локальный путь: \(localURL.path)")
         print("👤 User ID: \(userId)")
         print("🆔 Audio UUID: \(audioUUID)")
         
         // Проверяем размер файла
         do {
             let fileAttributes = try FileManager.default.attributesOfItem(atPath: localURL.path)
             let fileSize = fileAttributes[.size] as? Int64 ?? 0
             print("📦 Размер аудио файла: \(Double(fileSize) / 1024.0) KB")
         } catch {
             print("⚠️ Не удалось получить размер файла: \(error)")
         }
         
         // Читаем файл
         guard let audioData = try? Data(contentsOf: localURL) else {
             let error = NSError(domain: "AudioError", code: -3, userInfo: [NSLocalizedDescriptionKey: "Не удалось прочитать аудио файл"])
             print("❌ Ошибка чтения аудио файла")
             completion(.failure(error))
             return
         }
         
         print("✅ Аудио данные прочитаны: \(audioData.count) байт")
         
         let key = "users/\(userId)/\(audioUUID).m4a"
         let request = AWSS3PutObjectRequest()!
         request.bucket = bucketName
         request.key = key
         request.body = audioData
         request.contentType = "audio/mp4"
         request.contentLength = NSNumber(value: audioData.count)
         
         print("🚀 Отправляем запрос в Object Storage...")
         print("   - Ключ: \(key)")
         print("   - Content-Type: \(request.contentType ?? "unknown")")
         print("   - Размер: \(audioData.count) байт")
         
         AWSS3.default().putObject(request) { _, error in
             // Очищаем локальный файл
             try? FileManager.default.removeItem(at: localURL)
             
             if let error = error {
                 print("❌ Ошибка загрузки аудио: \(error)")
                 completion(.failure(error))
             } else {
                 let url = URL(string: "https://storage.yandexcloud.net/\(self.bucketName)/\(key)")!
                 print("✅ Аудио успешно загружено!")
                 print("   - URL: \(url.absoluteString)")
                 print("   - Длительность: \(duration) секунд")
                 completion(.success((url, duration)))
             }
         }
     }
     
     /// СКАЧАТЬ АУДИОФАЙЛ ИЗ OBJECT STORAGE
     func downloadAudio(
         audioUUID: String,
         userId: String,
         completion: @escaping (Result<(URL, TimeInterval), Error>) -> Void
     ) {
         print("🎧 Загружаем аудио сообщение...")
         
         var myUUIDAudio = ""
         if let lastPathComponent = URL(string: audioUUID)?.lastPathComponent {
             let audioUUID = lastPathComponent.replacingOccurrences(of: ".m4a", with: "")
             myUUIDAudio = audioUUID
         } else {
             // Если это уже UUID без URL
             myUUIDAudio = audioUUID
         }
         
         let key = "users/\(userId)/\(myUUIDAudio).m4a"
         let request = AWSS3GetObjectRequest()!
         request.bucket = bucketName
         request.key = key
         
         print("🔍 Запрос аудио:")
         print("   - Ключ: \(key)")
         print("   - Пользователь: \(userId)")
         
         AWSS3.default().getObject(request) { response, error in
             if let error = error {
                 print("❌ Ошибка загрузки аудио: \(error)")
                 completion(.failure(error))
                 return
             }
             
             guard let data = response?.body as? Data else {
                 let error = NSError(domain: "AudioError", code: -4, userInfo: [NSLocalizedDescriptionKey: "Нет данных в ответе"])
                 print("❌ Нет данных в ответе")
                 completion(.failure(error))
                 return
             }
             
             print("✅ Аудио данные получены: \(data.count) байт")
             
             // Сохраняем временный файл
             let tempDir = FileManager.default.temporaryDirectory
             let tempFileURL = tempDir.appendingPathComponent("\(UUID().uuidString).m4a")
             
             do {
                 try data.write(to: tempFileURL)
                 
                 // Получаем длительность аудио
                 let audioPlayer = try AVAudioPlayer(data: data)
                 let duration = audioPlayer.duration
                 
                 print("🎵 Аудио загружено успешно:")
                 print("   - Длительность: \(duration) секунд")
                 print("   - Временный файл: \(tempFileURL.path)")
                 
                 completion(.success((tempFileURL, duration)))
                 
             } catch {
                 print("❌ Ошибка сохранения аудио файла: \(error)")
                 completion(.failure(error))
             }
         }
     }
     
     /// УДАЛИТЬ АУДИОФАЙЛ
     func deleteAudio(audioUUID: String, userId: String, completion: @escaping (Error?) -> Void) {
         let key = "users/\(userId)/\(audioUUID).m4a"
         let request = AWSS3DeleteObjectRequest()!
         request.bucket = bucketName
         request.key = key
         
         print("🗑️ Удаляем аудио: \(key)")
         
         AWSS3.default().deleteObject(request) { _, error in
             if let error = error {
                 print("❌ Ошибка удаления аудио: \(error)")
             } else {
                 print("✅ Аудио успешно удалено")
             }
             completion(error)
         }
     }
     
     /// ПОЛУЧИТЬ ДЛИТЕЛЬНОСТЬ АУДИО (без скачивания всего файла)
     func getAudioDuration(audioUUID: String, userId: String, completion: @escaping (Result<TimeInterval, Error>) -> Void) {
         print("⏱️ Получаем длительность аудио...")
         
         var myUUIDAudio = ""
         if let lastPathComponent = URL(string: audioUUID)?.lastPathComponent {
             let audioUUID = lastPathComponent.replacingOccurrences(of: ".m4a", with: "")
             myUUIDAudio = audioUUID
         } else {
             myUUIDAudio = audioUUID
         }
         
         let key = "users/\(userId)/\(myUUIDAudio).m4a"
         
         // Используем HEAD запрос для получения метаданных без скачивания файла
         let request = AWSS3HeadObjectRequest()!
         request.bucket = bucketName
         request.key = key
         
         AWSS3.default().headObject(request) { response, error in
             if let error = error {
                 print("❌ Ошибка получения метаданных аудио: \(error)")
                 completion(.failure(error))
                 return
             }
             
             // К сожалению, AWS SDK не возвращает длительность через HEAD
             // Нужно скачать начало файла для анализа
             self.getAudioDurationByPartialDownload(audioUUID: audioUUID, userId: userId, completion: completion)
         }
     }
    
    // В ObjectStorageYandex.swift добавим:

    /// ОБРАБОТКА ПРЕРЫВАНИЙ
    private func setupAudioSessionInterruptionObserver(recorder: AVAudioRecorder) {
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { notification in
            guard let userInfo = notification.userInfo,
                  let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
                return
            }
            
            print("🎙️ Прерывание аудио сессии: \(type == .began ? "начало" : "конец")")
            
            switch type {
            case .began:
                // Пауза записи при прерывании
                if recorder.isRecording {
                    print("⏸️ Пауза записи из-за прерывания")
                    // Можно добавить логику паузы, если нужно
                }
            case .ended:
                // Попытка возобновить запись
                guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                
                if options.contains(.shouldResume) {
                    print("▶️ Возобновление записи после прерывания")
                    // Попытка возобновить запись
                    do {
                        try AVAudioSession.sharedInstance().setActive(true)
                        // Записывать не будем автоматически, чтобы не удивить пользователя
                    } catch {
                        print("❌ Не удалось возобновить запись: \(error)")
                    }
                }
            @unknown default:
                break
            }
        }
    } 
     
     private func getAudioDurationByPartialDownload(
         audioUUID: String,
         userId: String,
         completion: @escaping (Result<TimeInterval, Error>) -> Void
     ) {
         // Для упрощения - скачиваем весь файл, но в реальном приложении
         // можно было бы использовать Range запрос для первых N байт
         self.downloadAudio(audioUUID: audioUUID, userId: userId) { result in
             switch result {
             case .success((let tempURL, let duration)):
                 // Удаляем временный файл
                 try? FileManager.default.removeItem(at: tempURL)
                 completion(.success(duration))
             case .failure(let error):
                 completion(.failure(error))
             }
         }
     }
    
    
    
    
    
}





// ObjectStorageYandex+Video.swift


extension ObjectStorageYandex {
    
    /// ЗАГРУЗИТЬ ВИДЕО В OBJECT STORAGE
    func uploadVideo(_ videoURL: URL, userId: String, completion: @escaping (Result<URL, Error>) -> Void) {
        print("📤 Начинаю загрузку видео...")
        
        // Проверяем файл
        guard FileManager.default.fileExists(atPath: videoURL.path) else {
            print("❌ Файл видео не существует")
            completion(.failure(NSError(domain: "VideoError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Video file not found"])))
            return
        }
        
        // Получаем размер файла
        do {
            let fileAttributes = try FileManager.default.attributesOfItem(atPath: videoURL.path)
            let fileSize = fileAttributes[.size] as? Int64 ?? 0
            print("📦 Размер видео файла: \(Double(fileSize) / 1024.0 / 1024.0) MB")
        } catch {
            print("⚠️ Не удалось получить размер файла: \(error)")
        }
        
        // Читаем видео данные
        guard let videoData = try? Data(contentsOf: videoURL) else {
            print("❌ Не удалось прочитать видео файл")
            completion(.failure(NSError(domain: "VideoError", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to read video file"])))
            return
        }
        
        print("✅ Видео данные прочитаны: \(videoData.count) байт")
        
        // Генерируем уникальный UUID для видео
        let videoUUID = UUID().uuidString
        let key = "users/\(userId)/\(videoUUID).mp4"
        
        let request = AWSS3PutObjectRequest()!
        request.bucket = bucketName
        request.key = key
        request.body = videoData
        request.contentType = "video/mp4"
        request.contentLength = NSNumber(value: videoData.count)
        
        print("🚀 Отправляем видео в Object Storage...")
        print("   - Ключ: \(key)")
        print("   - Content-Type: \(request.contentType ?? "unknown")")
        print("   - Размер: \(videoData.count) байт")
        
        AWSS3.default().putObject(request) { _, error in
            if let error = error {
                print("❌ Ошибка загрузки видео: \(error)")
                completion(.failure(error))
            } else {
                let url = URL(string: "https://storage.yandexcloud.net/\(self.bucketName)/\(key)")!
                print("✅ Видео успешно загружено!")
                print("   - URL: \(url.absoluteString)")
                completion(.success(url))
            }
        }
    }
    
    /// СКАЧАТЬ ВИДЕО ИЗ OBJECT STORAGE
    func downloadVideo(videoUUID: String, userId: String, completion: @escaping (Result<URL, Error>) -> Void) {
        print("🎬 Загружаем видео сообщение...")
        
        // Обрабатываем UUID (может быть полный URL или только UUID)
        var myUUIDVideo = ""
        if let lastPathComponent = URL(string: videoUUID)?.lastPathComponent {
            let videoUUID = lastPathComponent.replacingOccurrences(of: ".mp4", with: "")
            myUUIDVideo = videoUUID
        } else {
            // Если это уже UUID без URL
            myUUIDVideo = videoUUID
        }
        
        let key = "users/\(userId)/\(myUUIDVideo).mp4"
        let request = AWSS3GetObjectRequest()!
        request.bucket = bucketName
        request.key = key
        
        print("🔍 Запрос видео:")
        print("   - Ключ: \(key)")
        print("   - Пользователь: \(userId)")
        
        AWSS3.default().getObject(request) { response, error in
            if let error = error {
                print("❌ Ошибка загрузки видео: \(error)")
                completion(.failure(error))
                return
            }
            
            guard let data = response?.body as? Data else {
                let error = NSError(domain: "VideoError", code: -3, userInfo: [NSLocalizedDescriptionKey: "Нет данных в ответе"])
                print("❌ Нет данных в ответе")
                completion(.failure(error))
                return
            }
            
            print("✅ Видео данные получены: \(data.count) байт")
            
            // Сохраняем временный файл
            let tempDir = FileManager.default.temporaryDirectory
            let tempFileURL = tempDir.appendingPathComponent("\(UUID().uuidString).mp4")
            
            do {
                try data.write(to: tempFileURL)
                
                print("🎥 Видео загружено успешно:")
                print("   - Временный файл: \(tempFileURL.path)")
                
                completion(.success(tempFileURL))
                
            } catch {
                print("❌ Ошибка сохранения видео файла: \(error)")
                completion(.failure(error))
            }
        }
    }
    
    /// УДАЛИТЬ ВИДЕО ИЗ OBJECT STORAGE
    func deleteVideo(videoUUID: String, userId: String, completion: @escaping (Error?) -> Void) {
        let key = "users/\(userId)/\(videoUUID).mp4"
        let request = AWSS3DeleteObjectRequest()!
        request.bucket = bucketName
        request.key = key
        
        print("🗑️ Удаляем видео: \(key)")
        
        AWSS3.default().deleteObject(request) { _, error in
            if let error = error {
                print("❌ Ошибка удаления видео: \(error)")
            } else {
                print("✅ Видео успешно удалено")
            }
            completion(error)
        }
    }
    
    // это ObjectStorageYandex
    /// СЖАТЬ ВИДЕО ДО 480p (исправленная версия для iOS 16+)
    /// Сжать видео до 480p (альтернативный метод с мягким масштабированием)
    func compressVideoTo480p(_ inputURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        print("🎬 Начинаю мягкое сжатие до ~480p...")
        
        let asset = AVAsset(url: inputURL)
        
        // Асинхронная загрузка свойств
        Task {
            do {
                let isExportable = try await asset.load(.isExportable)
                guard isExportable else {
                    print("❌ Видео не доступно для экспорта")
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "VideoCompression", code: -1,
                            userInfo: [NSLocalizedDescriptionKey: "Video is not exportable"])))
                    }
                    return
                }
                
                // Получаем видео трек
                let videoTracks = try await asset.loadTracks(withMediaType: .video)
                guard let videoTrack = videoTracks.first else {
                    print("❌ Нет видео трека")
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "VideoCompression", code: -2,
                            userInfo: [NSLocalizedDescriptionKey: "No video track found"])))
                    }
                    return
                }
                
                // Получаем оригинальный размер
                let naturalSize = try await videoTrack.load(.naturalSize)
                let transform = try await videoTrack.load(.preferredTransform)
                
                print("🎬 Оригинальный размер видео: \(naturalSize)")
                
                // Создаем временный URL
                let tempDirectory = FileManager.default.temporaryDirectory
                let outputURL = tempDirectory.appendingPathComponent("compressed_480p_\(UUID().uuidString).mp4")
                
                // Удаляем старый файл
                if FileManager.default.fileExists(atPath: outputURL.path) {
                    try? FileManager.default.removeItem(at: outputURL)
                }
                
                // Создаем сессию экспорта
                guard let exportSession = AVAssetExportSession(
                    asset: asset,
                    presetName: AVAssetExportPresetMediumQuality // MediumQuality уже дает ~480p
                ) else {
                    print("❌ Не удалось создать сессию экспорта")
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "VideoCompression", code: -3,
                            userInfo: [NSLocalizedDescriptionKey: "Failed to create export session"])))
                    }
                    return
                }
                
                // Базовые настройки - MediumQuality сам регулирует размер
                exportSession.outputURL = outputURL
                exportSession.outputFileType = .mp4
                exportSession.shouldOptimizeForNetworkUse = true
                
                // ВАЖНО: Если видео квадратное - сохраняем квадрат
                // MediumQuality пресет сам подберет оптимальный размер, близкий к 480p
                
                print("⏳ Экспорт видео с MediumQuality пресетом...")
                
                exportSession.exportAsynchronously {
                    DispatchQueue.main.async {
                        switch exportSession.status {
                        case .completed:
                            print("✅ Видео сжато до ~480p (сохранены пропорции)")
                            completion(.success(outputURL))
                            
                        case .failed:
                            if let error = exportSession.error {
                                print("❌ Ошибка сжатия: \(error.localizedDescription)")
                                completion(.failure(error))
                            }
                            
                        case .cancelled:
                            completion(.failure(NSError(domain: "VideoCompression", code: -4,
                                userInfo: [NSLocalizedDescriptionKey: "Compression cancelled"])))
                                
                        default:
                            completion(.failure(NSError(domain: "VideoCompression", code: -5,
                                userInfo: [NSLocalizedDescriptionKey: "Unknown export status"])))
                        }
                    }
                }
                
            } catch {
                print("❌ Ошибка загрузки свойств видео: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    /// Вспомогательная функция для получения размера файла в MB
     func getFileSizeMB(url: URL) -> String {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            let fileSize = attributes[.size] as? Int64 ?? 0
            let mbSize = Double(fileSize) / (1024 * 1024)
            return String(format: "%.2f", mbSize)
        } catch {
            return "Unknown"
        }
    }
}


