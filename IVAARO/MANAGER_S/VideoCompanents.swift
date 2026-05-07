//
//  VideoCompanents.swift
//  IVAARO
//
//  Created by Evgeniy on 23.12.2025.
//


// VideoRecorderView.swift
import SwiftUI
import AVFoundation
import Photos
import AVKit

import AVFoundation
import UIKit

class AdvancedVideoRecorder: NSObject, ObservableObject {
    
    // MARK: - Публичные свойства
    let session = AVCaptureSession()
    @Published var isRecording = false
    @Published var recordingDuration: TimeInterval = 0
    
    // MARK: - Приватные свойства для захвата
    private var videoDeviceInput: AVCaptureDeviceInput?
    private var audioDeviceInput: AVCaptureDeviceInput?
    private var videoDataOutput: AVCaptureVideoDataOutput?
    private var audioDataOutput: AVCaptureAudioDataOutput?
    private let dataOutputQueue = DispatchQueue(label: "video.audio.data.queue")
    
    // MARK: - Приватные свойства для записи
    private var assetWriter: AVAssetWriter?
    private var videoWriterInput: AVAssetWriterInput?
    private var audioWriterInput: AVAssetWriterInput?
    private var currentCameraPosition: AVCaptureDevice.Position = .front
    private var outputURL: URL?
    private var recordingStartTime: CMTime?
    private var lastAudioBufferTime: CMTime = .zero
    private var isAudioInterrupted = false
    
    // MARK: - Таймер и состояние
    private var recordingTimer: Timer?
    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    
    // MARK: - Конфигурация сессии
    func configureSession(position: AVCaptureDevice.Position = .front, completion: @escaping (Bool) -> Void) {
        currentCameraPosition = position
        
        session.beginConfiguration()
        session.sessionPreset = .high
        
        // 1. Удаляем старые inputs/outputs
        removeExistingInputsOutputs()
        
        // 2. Настраиваем видеоустройство
        guard setupVideoDevice(position: position) else {
            session.commitConfiguration()
            completion(false)
            return
        }
        
        // 3. Настраиваем аудиоустройство
        // 3. Настраиваем аудиоустройство
        if !setupAudioDevice() {
            print("⚠️ Не удалось настроить аудио, продолжаем без звука")
            // Продолжаем без звука, но не прерываем настройку
            // Аудиовыход не будет добавлен, видео запишется без звука
        }
        
        
        
        // 4. Настраиваем выводы данных
        setupVideoDataOutput()
        setupAudioDataOutput()
        
        session.commitConfiguration()
        
        // 5. Запускаем сессию
        DispatchQueue.global(qos: .userInitiated).async {
            if !self.session.isRunning {
                self.session.startRunning()
            }
            
            // Настраиваем аудиосессию
            self.setupAudioSessionForRecording()
            
            DispatchQueue.main.async {
                completion(true)
            }
        }
    }
    
    private func removeExistingInputsOutputs() {
        // Удаляем все inputs
        session.inputs.forEach { session.removeInput($0) }
        
        // Удаляем все outputs
        session.outputs.forEach { session.removeOutput($0) }
        
        videoDeviceInput = nil
        audioDeviceInput = nil
        videoDataOutput = nil
        audioDataOutput = nil
    }
    
    private func setupVideoDevice(position: AVCaptureDevice.Position) -> Bool {
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                       for: .video,
                                                       position: position) else {
            print("❌ Не удалось найти видеокамеру")
            return false
        }
        
        do {
            let videoInput = try AVCaptureDeviceInput(device: videoDevice)
            
            if session.canAddInput(videoInput) {
                session.addInput(videoInput)
                videoDeviceInput = videoInput
                print("✅ Видеовход добавлен: \(position == .front ? "передняя" : "задняя") камера")
            } else {
                print("❌ Не удалось добавить видеовход")
                return false
            }
        } catch {
            print("❌ Ошибка создания видеовхода: \(error)")
            return false
        }
        
        return true
    }
    
    private func setupAudioDevice() -> Bool {
        guard let audioDevice = AVCaptureDevice.default(for: .audio) else {
            print("❌ Не удалось найти аудиоустройство")
            return false
        }
        
        do {
            let audioInput = try AVCaptureDeviceInput(device: audioDevice)
            
            if session.canAddInput(audioInput) {
                session.addInput(audioInput)
                audioDeviceInput = audioInput
                print("✅ Аудиовход добавлен")
                return true
            }
        } catch {
            print("❌ Ошибка создания аудиовхода: \(error)")
        }
        
        return false
    }
    
    private func setupVideoDataOutput() {
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: dataOutputQueue)
        
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
            videoDataOutput = videoOutput
            
            // Настраиваем соединение для правильной ориентации
            if let connection = videoOutput.connection(with: .video) {
                connection.videoOrientation = .portrait
                
                if currentCameraPosition == .front && connection.isVideoMirroringSupported {
                    connection.isVideoMirrored = true
                }
            }
            
            print("✅ Видеовыход настроен")
        }
    }
    
    private func setupAudioDataOutput() {
        let audioOutput = AVCaptureAudioDataOutput()
        audioOutput.setSampleBufferDelegate(self, queue: dataOutputQueue)
        
        if session.canAddOutput(audioOutput) {
            session.addOutput(audioOutput)
            audioDataOutput = audioOutput
            print("✅ Аудиовыход настроен")
        }
    }
    
    // MARK: - Настройка аудиосессии
    private func setupAudioSessionForRecording() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            
            try audioSession.setCategory(.playAndRecord,
                                        mode: .videoRecording,
                                        options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers])
            
            try audioSession.setActive(true)
            
            print("✅ Аудиосессия настроена для записи")
            
            // Подписываемся на уведомления о прерываниях
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleAudioInterruption),
                name: AVAudioSession.interruptionNotification,
                object: nil
            )
            
        } catch {
            print("❌ Ошибка настройки аудиосессии: \(error)")
        }
    }
    
    @objc private func handleAudioInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let interruptionTypeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let interruptionType = AVAudioSession.InterruptionType(rawValue: interruptionTypeValue) else {
            return
        }
        
        switch interruptionType {
        case .began:
            print("⚠️ Аудиопрерывание началось")
            isAudioInterrupted = true
            
        case .ended:
            print("⚠️ Аудиопрерывание закончилось")
            isAudioInterrupted = false
            
            // Пытаемся возобновить аудиосессию
            do {
                try AVAudioSession.sharedInstance().setActive(true)
                print("✅ Аудиосессия восстановлена после прерывания")
            } catch {
                print("❌ Не удалось восстановить аудиосессию: \(error)")
            }
            
        @unknown default:
            break
        }
    }
    
    // MARK: - Управление записью
    func startRecording(completion: @escaping (URL?, Error?) -> Void) {
        guard !isRecording else {
            completion(nil, NSError(domain: "VideoRecorder", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Запись уже идет"]))
            return
        }
        
        print("🎬 НАЧИНАЮ ЗАПИСЬ ЧЕРЕЗ AVAssetWriter...")
        
        // 1. Создаем URL для файла
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "video_\(UUID().uuidString).mp4"
        outputURL = tempDir.appendingPathComponent(fileName)
        
        guard let outputURL = outputURL else {
            completion(nil, NSError(domain: "VideoRecorder", code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Не удалось создать файл"]))
            return
        }
        
        // 2. Удаляем старый файл если существует
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        // 3. Создаем AVAssetWriter
        do {
            assetWriter = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
        } catch {
            print("❌ Ошибка создания AVAssetWriter: \(error)")
            completion(nil, error)
            return
        }
        
        guard let assetWriter = assetWriter else {
            completion(nil, NSError(domain: "VideoRecorder", code: -3,
                userInfo: [NSLocalizedDescriptionKey: "Не удалось создать writer"]))
            return
        }
        
        // 4. Настраиваем видеовход для writer
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: 1080,  // Квадратное или портретное
            AVVideoHeightKey: 1080, // Квадратное разрешение
            AVVideoScalingModeKey: AVVideoScalingModeResizeAspectFill, // Ключевая настройка!
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 3_000_000, // Немного уменьшим битрейт для квадратного
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
            ]
        ]
        
        videoWriterInput = AVAssetWriterInput(mediaType: .video,
                                             outputSettings: videoSettings)
        videoWriterInput?.expectsMediaDataInRealTime = true
        
        if let videoWriterInput = videoWriterInput, assetWriter.canAdd(videoWriterInput) {
            assetWriter.add(videoWriterInput)
            print("✅ Видеовход writer добавлен")
        }
        
        // 5. Настраиваем аудиовход для writer
        let audioSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderBitRateKey: 64000
        ]
        
        audioWriterInput = AVAssetWriterInput(mediaType: .audio,
                                             outputSettings: audioSettings)
        audioWriterInput?.expectsMediaDataInRealTime = true
        
        if let audioWriterInput = audioWriterInput, assetWriter.canAdd(audioWriterInput) {
            assetWriter.add(audioWriterInput)
            print("✅ Аудиовход writer добавлен")
        }
        
        // 6. Начинаем запись
        if assetWriter.startWriting() {
            isRecording = true
            recordingStartTime = nil
            lastAudioBufferTime = .zero
            isAudioInterrupted = false
            
            // Запускаем таймер длительности
            startRecordingTimer()
            
            // Запускаем фоновую задачу
            startBackgroundTask()
            
            print("✅ Запись начата: \(fileName)")
            completion(outputURL, nil)
        } else {
            print("❌ Не удалось начать запись: \(assetWriter.error?.localizedDescription ?? "unknown")")
            completion(nil, assetWriter.error)
        }
    }
    
    func stopRecording(completion: @escaping (URL?) -> Void) {
        guard isRecording, let assetWriter = assetWriter else {
            print("⚠️ Нечего останавливать")
            completion(nil)
            return
        }
        
        print("🛑 Останавливаю запись...")
        
        // Останавливаем таймер и фоновую задачу
        stopRecordingTimer()
        endBackgroundTask()
        
        let currentOutputURL = outputURL
        
        // Завершаем запись асинхронно
        videoWriterInput?.markAsFinished()
        audioWriterInput?.markAsFinished()
        
        assetWriter.finishWriting {
            DispatchQueue.main.async {
                self.isRecording = false
                self.recordingDuration = 0
                self.assetWriter = nil
                self.videoWriterInput = nil
                self.audioWriterInput = nil
                self.recordingStartTime = nil
                
                if assetWriter.status == .completed {
                    print("✅ Запись успешно завершена")
                    
                    // Проверяем файл
                    if let url = currentOutputURL, FileManager.default.fileExists(atPath: url.path) {
                        do {
                            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                            let fileSize = attributes[.size] as? Int64 ?? 0
                            let mbSize = Double(fileSize) / (1024 * 1024)
                            
                            print("📁 Файл: \(url.lastPathComponent)")
                            print("📏 Размер: \(String(format: "%.2f", mbSize)) MB")
                            
                            // Анализируем записанное видео
                            self.analyzeRecordedVideo(url: url)
                            
                            completion(url)
                        } catch {
                            print("⚠️ Не удалось получить размер файла: \(error)")
                            completion(url)
                        }
                    } else {
                        print("❌ Файл не найден")
                        completion(nil)
                    }
                } else {
                    print("❌ Ошибка завершения записи: \(assetWriter.error?.localizedDescription ?? "unknown")")
                    completion(nil)
                }
            }
        }
    }
    
    private func analyzeRecordedVideo(url: URL) {
        let asset = AVAsset(url: url)
        let audioTracks = asset.tracks(withMediaType: .audio)
        let videoTracks = asset.tracks(withMediaType: .video)
        
        print("📊 Анализ записанного видео:")
        print("   - Аудиодорожек: \(audioTracks.count)")
        print("   - Видеодорожек: \(videoTracks.count)")
        
        if audioTracks.count > 0, let audioTrack = audioTracks.first {
            let duration = CMTimeGetSeconds(audioTrack.timeRange.duration)
            print("✅ Аудио записано: \(String(format: "%.2f", duration)) сек")
        }
        
        if videoTracks.count > 0, let videoTrack = videoTracks.first {
            let duration = CMTimeGetSeconds(videoTrack.timeRange.duration)
            print("✅ Видео записано: \(String(format: "%.2f", duration)) сек")
        }
    }
    
    // MARK: - Переключение камеры
    func switchCamera(to position: AVCaptureDevice.Position) {
        guard !isRecording else {
            print("⚠️ Нельзя переключать камеру во время записи")
            return
        }
        
        currentCameraPosition = position
        
        // Переконфигурируем сессию с новой камерой
        session.beginConfiguration()
        
        // Удаляем старый видеовход
        if let oldVideoInput = videoDeviceInput {
            session.removeInput(oldVideoInput)
            videoDeviceInput = nil
        }
        
        // Добавляем новую камеру
        guard setupVideoDevice(position: position) else {
            session.commitConfiguration()
            return
        }
        
        // Обновляем соединение для видеоoutput
        if let videoOutput = videoDataOutput,
           let connection = videoOutput.connection(with: .video) {
            connection.videoOrientation = .portrait
            
            if position == .front && connection.isVideoMirroringSupported {
                connection.isVideoMirrored = true
            } else {
                connection.isVideoMirrored = false
            }
        }
        
        session.commitConfiguration()
        
        print("✅ Камера переключена на: \(position == .front ? "переднюю" : "заднюю")")
    }
    
    // MARK: - Таймер и фоновая задача
    private func startRecordingTimer() {
        recordingDuration = 0
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.recordingDuration += 0.1
        }
    }
    
    private func stopRecordingTimer() {
        recordingTimer?.invalidate()
        recordingTimer = nil
    }
    
    private func startBackgroundTask() {
        backgroundTaskID = UIApplication.shared.beginBackgroundTask { [weak self] in
            guard let self = self else { return }
            
            print("⚠️ Фоновая задача истекает, пытаюсь завершить запись...")
            
            // Если идет запись, останавливаем ее
            if self.isRecording {
                self.stopRecording { _ in
                    UIApplication.shared.endBackgroundTask(self.backgroundTaskID)
                    self.backgroundTaskID = .invalid
                }
            } else {
                UIApplication.shared.endBackgroundTask(self.backgroundTaskID)
                self.backgroundTaskID = .invalid
            }
        }
        
        print("✅ Фоновая задача начата: \(backgroundTaskID)")
    }
    
    private func endBackgroundTask() {
        if backgroundTaskID != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTaskID)
            backgroundTaskID = .invalid
            print("✅ Фоновая задача завершена")
        }
    }
    
    // MARK: - Управление сессией
    func startSession(completion: @escaping (Bool) -> Void) {
        if session.isRunning {
            completion(true)
            return
        }
        
        configureSession(position: .front, completion: completion)
    }
    
    func stopSession() {
        if isRecording {
            stopRecording { _ in }
        }
        
        if session.isRunning {
            session.stopRunning()
        }
        
        // Удаляем наблюдателя
        NotificationCenter.default.removeObserver(self, name: AVAudioSession.interruptionNotification, object: nil)
    }
    
    deinit {
        stopSession()
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate & AVCaptureAudioDataOutputSampleBufferDelegate
extension AdvancedVideoRecorder: AVCaptureVideoDataOutputSampleBufferDelegate,
                                 AVCaptureAudioDataOutputSampleBufferDelegate {
    
    func captureOutput(_ output: AVCaptureOutput,
                      didOutput sampleBuffer: CMSampleBuffer,
                      from connection: AVCaptureConnection) {
        guard isRecording,
              let assetWriter = assetWriter,
              assetWriter.status == .writing else {
            return
        }
        
        // Определяем тип данных (видео или аудио)
        if output == videoDataOutput {
            processVideoBuffer(sampleBuffer)
        } else if output == audioDataOutput {
            processAudioBuffer(sampleBuffer)
        }
    }
    
    private func processVideoBuffer(_ sampleBuffer: CMSampleBuffer) {
        guard let videoWriterInput = videoWriterInput,
              videoWriterInput.isReadyForMoreMediaData,
              let formatDescription = CMSampleBufferGetFormatDescription(sampleBuffer),
              CMFormatDescriptionGetMediaType(formatDescription) == kCMMediaType_Video else {
            return
        }
        
        // Устанавливаем время начала записи при первом видеокадре
        if recordingStartTime == nil {
            let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
            recordingStartTime = timestamp
            assetWriter?.startSession(atSourceTime: timestamp)
            print("✅ Сессия записи начата в \(CMTimeGetSeconds(timestamp)) сек")
        }
        
        // Записываем видеокадр
        if videoWriterInput.append(sampleBuffer) {
            // Успешно записано
        } else {
            print("⚠️ Ошибка записи видеокадра: \(assetWriter?.error?.localizedDescription ?? "unknown")")
        }
    }
    
    private func processAudioBuffer(_ sampleBuffer: CMSampleBuffer) {
        // Пропускаем аудио если было прерывание
        if isAudioInterrupted {
            return
        }
        
        guard let audioWriterInput = audioWriterInput,
              audioWriterInput.isReadyForMoreMediaData,
              let formatDescription = CMSampleBufferGetFormatDescription(sampleBuffer),
              CMFormatDescriptionGetMediaType(formatDescription) == kCMMediaType_Audio else {
            return
        }
        
        // Ждем пока видео начнет запись
        guard recordingStartTime != nil else {
            return
        }
        
        // Записываем аудиобуфер
        if audioWriterInput.append(sampleBuffer) {
            lastAudioBufferTime = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        } else {
            print("⚠️ Ошибка записи аудиобуфера: \(assetWriter?.error?.localizedDescription ?? "unknown")")
        }
    }
}
// тест
 


// тест




/// ЭКРАН ЗАПИСИ И ПРОСМОТРА ВИДЕО КРУЖКА!!
struct VideoRecorderView: View {
    @Binding var isPresented: Bool
    @Binding var recordedVideoURL: URL?
    @Binding var videoThumbnail: UIImage?
    let onVideoSent: (URL, UIImage?, TimeInterval) -> Void
    
    @StateObject private var recorder = AdvancedVideoRecorder()
    @State private var recordingTime: TimeInterval = 0
    @State private var isRecording = false
    @State private var timer: Timer?
    @State private var previewPlayer: AVPlayer?
    @State private var isPlayingPreview = false
    @State private var previewProgress: Double = 0
    @State private var isSeeking = false
    @State private var currentCameraPosition: AVCaptureDevice.Position = .front
    @State private var isSessionReady = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var recordedVideoDuration: TimeInterval = 0
    @State private var showClearButton = false
    
    private let maxDuration: TimeInterval = 90
    
    
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        ZStack {
            // Полупрозрачный белый фон
            Color.black.opacity(0.4).edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // Верхняя панель
                // Верхняя панель
                HStack {
                    // Кнопка закрытия слева
                    Button(action: {
                        cancelAndClose()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.black)
                            .padding(10)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.8))
                            )
                    }
                    .zIndex(1000) // ← ПОДНИМАЕМ НА ВЕРХ
                    .allowsHitTesting(true) // ← РАЗРЕШАЕМ ТАПЫ
                    
                    Spacer()
                    
                    // Секундомер записи по центру
                    if isRecording {
                        HStack(spacing: 4) {
                            Text(formatTime(recordingTime))
                                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                                .foregroundColor(.green)
                            
                            Text("/ 90 сек")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(10)
                        .allowsHitTesting(false) // Не кликабелен
                    }
                    
                    Spacer()
                    
                    // Кнопка очистки справа (только после записи)
                    if recordedVideoURL != nil && !isRecording {
                        Button(action: {
                            clearRecordedVideo()
                        }) {
                            Text("Очистить")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.red)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.8))
                                .cornerRadius(15)
                        }
                        .zIndex(1000) // ← ПОДНИМАЕМ НА ВЕРХ
                        .allowsHitTesting(true) // ← РАЗРЕШАЕМ ТАПЫ
                    } else {
                        // Заглушка для выравнивания
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 40, height: 40)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .zIndex(1000) // ← ВСЯ ПАНЕЛЬ НА ВЕРХНЕМ СЛОЕ
                .allowsHitTesting(true) // ← РАЗРЕШАЕМ ТАПЫ НА ВСЮ ПАНЕЛЬ
               
                
                Spacer()
                
                // Основной кружок с видео
                // В VideoRecorderView (основной кружок с видео):
                // Основной кружок с видео
                // Основной кружок с видео
                ZStack {
                    if isSessionReady {
                        if let videoURL = recordedVideoURL, !isRecording {
                            // Режим просмотра записанного видео
                            recordedVideoPreviewView(videoURL: videoURL)
                                .frame(width: UIScreen.main.bounds.width - 40,
                                       height: UIScreen.main.bounds.width - 40)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 3)
                                )
                        } else {
                            // Режим записи или ожидания
                            CameraPreviewView(session: recorder.session)
                                .frame(width: UIScreen.main.bounds.width - 40,
                                       height: UIScreen.main.bounds.width - 40)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(isRecording ? Color.green : Color.white, lineWidth: 3)
                                )
                        }
                    } else {
                        // Индикатор загрузки
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.blue)
                            .frame(width: 200, height: 200)
                    }
                    
                    // КНОПКА PLAY поверх записанного видео
                    if let videoURL = recordedVideoURL, !isRecording && !isPlayingPreview {
                        Button(action: {
                            playPreviewVideo(videoURL: videoURL)
                        }) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 70))
                                .foregroundColor(.white)
                                .shadow(radius: 10)
                                .background(
                                    Circle()
                                        .fill(Color.black.opacity(0.3))
                                        .frame(width: 80, height: 80)
                                )
                        }
                        .zIndex(100) // ← ВЫШЕ видео
                        .allowsHitTesting(true) // ← РАЗРЕШАЕМ ТАПЫ
                    }
                    
                    // Кнопка паузы поверх воспроизводимого видео
//                    if isPlayingPreview {
//                        Button(action: {
//                            pausePreviewVideo()
//                        }) {
//                            Circle()
//                                .fill(Color.black.opacity(0.3))
//                                .frame(width: 80, height: 80)
//                                .overlay(
//                                    Image(systemName: "pause.circle.fill")
//                                        .font(.system(size: 50))
//                                        .foregroundColor(.white)
//                                )
//                        }
//                        .zIndex(100)
//                        .allowsHitTesting(true)
//                    }
                }
                .padding(.horizontal, 20)
                // УБРАТЬ: .allowsHitTesting(false) ← ЭТУ СТРОКУ УДАЛИТЬ!
               
             
                
                // Полоска прогресса (только после записи)
                // Полоска прогресса (только после записи)
                if recordedVideoURL != nil && !isRecording {
                    VStack(spacing: 8) {
                        VideoProgressSlider(
                            progress: $previewProgress,
                            isSeeking: $isSeeking,
                            duration: recordedVideoDuration,
                            onSeek: { progress in
                                seekPreviewVideo(to: progress)
                            }
                        )
                        .frame(height: 4)
                        .padding(.horizontal, 30)
                        .allowsHitTesting(true) // ← РАЗРЕШАЕМ ТАПЫ
                        .zIndex(100) // ← ПОДНИМАЕМ ВЫШЕ ВИДЕО
                        
                        HStack {
                            Text(formatTime(previewProgress * recordedVideoDuration))
                                .font(.caption)
                                .foregroundColor(.black)
                            
                            Spacer()
                            
                            Text(formatTime(recordedVideoDuration))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 30)
                    }
                    .padding(.vertical, 20)
                    .zIndex(100) // ← ПОДНИМАЕМ ВЫШЕ ВИДЕО
                    .allowsHitTesting(true) // ← РАЗРЕШАЕМ ТАПЫ
                }
                
                Spacer()
                
                // Нижняя панель управления
                HStack(spacing: 40) {
                    // Кнопка переключения камеры (слева)
                    Button(action: {
                        toggleCamera()
                    }) {
                        Image(systemName: "camera.rotate")
                            .font(.title2)
                            .foregroundColor(canSwitchCamera ? .black : .gray)
                            .padding(12)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.8))
                            )
                    }
                    .disabled(!canSwitchCamera)
                    
                    // Центральная кнопка записи/остановки
                    Button(action: {
                        if isRecording {
                            stopRecording()
                        } else if recordedVideoURL != nil && !isRecording {
                            // 🔥 ЕСЛИ ЕСТЬ ЗАПИСАННОЕ ВИДЕО И ОНО НЕ ИГРАЕТ - ЗАПУСКАЕМ ПРОСМОТР
                            if let url = recordedVideoURL {
                                playPreviewVideo(videoURL: url)
                            }
                        } else {
                            startRecording()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.8))
                                .frame(width: 70, height: 70)
                                .shadow(radius: 3)
                            
                            if isRecording {
                                // Кнопка остановки (квадрат)
                                Rectangle()
                                    .fill(Color.red)
                                    .frame(width: 30, height: 30)
                                    .cornerRadius(6)
                            } else if recordedVideoURL != nil && !isRecording && !isPlayingPreview {
                                // 🔥 ИКОНКА PLAY после записи (активная!)
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.blue) // Синий вместо серого
                            } else if isPlayingPreview {
                                // 🔥 ИКОНКА PAUSE когда видео играет
                                Image(systemName: "pause.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.blue)
                            } else {
                                // Кнопка записи (красный круг)
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 56, height: 56)
                            }
                        }
                    }
                    // 🔥 ОБНОВЛЯЕМ УСЛОВИЕ ДОСТУПНОСТИ
                    .disabled(recordedVideoURL != nil && isPlayingPreview) // Неактивна только когда видео играет
                    
                    // Кнопка отправки (справа)
                    Button(action: {
                        sendVideo()
                    }) {
                        Image(systemName: "paperplane.circle.fill")
                            .font(.title2)
                            .foregroundColor(canSendVideo ? .blue : .gray.opacity(0.5))
                            .padding(12)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.8))
                            )
                    }
                    .disabled(!canSendVideo)
                }
                .padding(.bottom, 30)
            }
        }
        .alert("Ошибка", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            setupRecorder()
            
            // Дополнительная проверка через 0.5 секунды
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                print("🎬 Проверка сессии: isRunning = \(recorder.session.isRunning)")
                print("🎬 isSessionReady = \(isSessionReady)")
                
                // Принудительно перезагружаем preview если не видно
                if !isSessionReady {
                    setupRecorder()
                }
            }
        }
        
//        .onChange(of: scenePhase) { oldPhase, newPhase in // 'onChange(of:initial:_:)' is only available in iOS 17.0 or newer
//                   handleScenePhaseChange(newPhase)
//               }
        .onChange(of: scenePhase) { newPhase in
            handleScenePhaseChange(newPhase)
        }
        // В VideoRecorderView:
//        .onChange(of: isSessionReady) { oldValue, newValue in // 'onChange(of:initial:_:)' is only available in iOS 17.0 or newer
//            if newValue {
//                print("✅ Сессия готова, обновляю preview")
//                // Принудительное обновление
//            }
//        }
        .onChange(of: isSessionReady) { newValue in
            if newValue {
                print("✅ Сессия готова, обновляю preview")
            }
        }
        .onDisappear {
            cleanup()
        }
    }
    
    // MARK: - Вычисляемые свойства
    
    private var canSwitchCamera: Bool {
        return !isRecording && recordedVideoURL == nil
    }
    
    private var canSendVideo: Bool {
        return recordedVideoURL != nil && !isRecording
    }
    
    
    
    private func handleScenePhaseChange(_ newPhase: ScenePhase) {
           switch newPhase {
           case .background:
               print("📱 Приложение перешло в фон")
               if isRecording {
                   print("⚠️ Идет запись - проверяю аудиосессию...")
                   // Принудительно проверяем аудиосессию
           //        recorder.checkAudioSessionConfiguration() // Cannot call value of non-function type 'Binding<Subject>' / Cannot call value of non-function type 'Binding<Subject>' / Value of type 'AdvancedVideoRecorder' has no dynamic member 'checkAudioSessionConfiguration' using key path from root type 'AdvancedVideoRecorder'
               }
               
           case .inactive:
               print("📱 Приложение неактивно")
               
           case .active:
               print("📱 Приложение активно")
               if isRecording {
                   print("🎬 Запись продолжается - проверяю состояние...")
               }
               
           @unknown default:
               break
           }
       }
    
    
    
    // MARK: - Вью для просмотра записанного видео
    
    // В recordedVideoPreviewView() и videoContentView() используем одинаковые размеры
    private func recordedVideoPreviewView(videoURL: URL) -> some View {
        ZStack {
            if let thumbnail = videoThumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(width: UIScreen.main.bounds.width - 40,
                           height: UIScreen.main.bounds.width - 40)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .fill(Color.black.opacity(isPlayingPreview ? 0 : 0.3))
                    )
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "video.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                    )
            }
            
            // Слой с видеоплеером при воспроизведении
            if isPlayingPreview, let player = previewPlayer {
                VideoPlayerLayerView(player: player)
                    .frame(width: UIScreen.main.bounds.width - 40,
                           height: UIScreen.main.bounds.width - 40)
                    .clipShape(Circle())
            }
            
            // 🔥 КНОПКА PLAY только когда видео НЕ воспроизводится
            if let videoURL = recordedVideoURL, !isPlayingPreview {
                Button(action: {
                    playPreviewVideo(videoURL: videoURL)
                }) {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                        .shadow(radius: 10)
                        .background(
                            Circle()
                                .fill(Color.black.opacity(0.3))
                                .frame(width: 80, height: 80)
                        )
                }
                .zIndex(100)
            }
        }
        // 🔥 ДОБАВЛЯЕМ ОБРАБОТКУ ТАПА ПО ВСЕМУ КРУЖКУ
        .contentShape(Circle()) // Важно: определяем область тапа
        .onTapGesture {
            if isPlayingPreview {
                // Если видео играет - тап ставит на паузу
                pausePreviewVideo()
            } else if recordedVideoURL != nil {
                // Если видео готово к воспроизведению - запускаем
                if let url = recordedVideoURL {
                    playPreviewVideo(videoURL: url)
                }
            }
        }
        .frame(width: UIScreen.main.bounds.width - 40,
               height: UIScreen.main.bounds.width - 40)
    }
    
    // MARK: - Управление записью
    
    // В setupRecorder() VideoRecorderView:
    private func setupRecorder() {
        print("🎬 Настраиваю рекордер...")
        recorder.startSession { success in
            print("🎬 Старт сессии: \(success ? "УСПЕХ" : "ОШИБКА")")
            if success {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.isSessionReady = true
                    print("✅ isSessionReady = true")
                }
            }
        }
    }
    
    // В методе startRecording() ОБНОВИТЕ вызов:
    private func startRecording() {
        recorder.startRecording { url, error in
            if let error = error {
                errorMessage = "Ошибка начала записи: \(error.localizedDescription)"
                showErrorAlert = true
                return
            }
            
            isRecording = true
            startTimer()
        }
    }

    // В методе stopRecording() ОБНОВИТЕ вызов:
    private func stopRecording() {
        recorder.stopRecording { url in
            isRecording = false
            stopTimer()
            
            if let url = url {
                recordedVideoURL = url
                print("🎬 ВИДЕО ЗАПИСАНО: \(url.path)")
                
                // Генерация thumbnail...
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.generateThumbnailSafely(from: url)
                }
            }
        }
    }

    
    private func startTimer() {
        recordingTime = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            recordingTime += 0.1
            
            // Автоматическая остановка при достижении лимита
            if recordingTime >= maxDuration {
                stopRecording()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Управление предпросмотром
    
    private func playPreviewVideo(videoURL: URL) {
        print("🔊 Начинаю воспроизведение видео + звук")
        
        // 1. Настраиваем аудиосессию для воспроизведения
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ Аудиосессия настроена в режиме playback")
        } catch {
            print("❌ Ошибка настройки аудиосессии: \(error)")
        }
        
        // 2. Останавливаем предыдущий плеер
        previewPlayer?.pause()
        
        // 3. Создаем новый плеер
        previewPlayer = AVPlayer(url: videoURL)
        
        guard let player = previewPlayer else {
            print("❌ Не удалось создать AVPlayer")
            return
        }
        
        // 4. Проверяем аудиодорожки
        let asset = AVAsset(url: videoURL)
        let audioTracks = asset.tracks(withMediaType: .audio)
        print("🔊 Аудиодорожек в видео: \(audioTracks.count)")
        
        // 5. Настраиваем обновление прогресса
        let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
        player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            let currentTime = time.seconds
            if recordedVideoDuration > 0 {
                previewProgress = currentTime / recordedVideoDuration
            }
            
            // Автоматически останавливаем по окончании
            if currentTime >= recordedVideoDuration {
                stopPreviewVideo()
            }
        }
        
        // 6. Уведомление об окончании видео
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { _ in
            self.stopPreviewVideo()
        }
        
        // 7. Запускаем воспроизведение
        player.play()
        isPlayingPreview = true
        
        print("▶️ Воспроизведение запущено")
    }
    
    private func pausePreviewVideo() {
        previewPlayer?.pause()
        isPlayingPreview = false
    }
    
    private func stopPreviewVideo() {
        previewPlayer?.pause()
        previewPlayer?.seek(to: .zero)
        isPlayingPreview = false
        previewProgress = 0
    }
    
    private func seekPreviewVideo(to progress: Double) {
        guard let player = previewPlayer else { return }
        
        let targetTime = recordedVideoDuration * progress
        let time = CMTime(seconds: targetTime, preferredTimescale: 600)
        player.seek(to: time)
    }
    
    private func toggleCamera() {
        currentCameraPosition = currentCameraPosition == .front ? .back : .front
        recorder.switchCamera(to: currentCameraPosition)
    }
    // MARK: - Обработка отправки и очистки
    
    private func sendVideo() {
        guard let videoURL = recordedVideoURL,
              recordedVideoDuration > 0 else { return }
        
        // Генерируем thumbnail если еще не создан
        if videoThumbnail == nil {
            generateThumbnailSafely(from: videoURL)
        }
        
        onVideoSent(videoURL, videoThumbnail, recordedVideoDuration)
        isPresented = false
    }
    
    private func clearRecordedVideo() {
        stopPreviewVideo()
        
        if let videoURL = recordedVideoURL {
            try? FileManager.default.removeItem(at: videoURL)
        }
        
        recordedVideoURL = nil
        videoThumbnail = nil
        previewPlayer = nil
        previewProgress = 0
        recordedVideoDuration = 0
        isPlayingPreview = false
        
        // Сбрасываем таймер если был запущен
        if isRecording {
            stopRecording()
        }
    }
    
    private func cancelAndClose() {
        cleanup()
        isPresented = false
    }
    
    private func generateThumbnailSafely(from url: URL) {
        print("🎬 ======= НАЧИНАЮ ГЕНЕРАЦИЮ THUMBNAIL =======")
        print("📁 Файл: \(url.lastPathComponent)")
        print("📂 Путь: \(url.path)")
        
        // ДАЕМ ВРЕМЯ ФАЙЛУ ЗАПИСАТЬСЯ
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            print("⏱️ Проверяю файл через 0.5 сек...")
            
            // 1. ПРОВЕРКА СУЩЕСТВОВАНИЯ ФАЙЛА
            guard FileManager.default.fileExists(atPath: url.path) else {
                print("❌ ФАЙЛ НЕ СУЩЕСТВУЕТ! Пробую еще раз...")
                // Пробуем еще раз через 1 секунду
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.generateThumbnailSafely(from: url)
                }
                return
            }
            
            print("✅ Файл существует")
            
            // 2. ПРОВЕРКА РАЗМЕРА ФАЙЛА
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                let fileSize = attributes[.size] as? Int64 ?? 0
                let mbSize = Double(fileSize) / (1024 * 1024)
                
                print("📏 Размер файла: \(fileSize) байт (\(String(format: "%.2f", mbSize)) MB)")
                
                if fileSize < 1024 { // Меньше 1KB
                    print("❌ Файл слишком маленький (\(fileSize) байт)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.generateThumbnailSafely(from: url)
                    }
                    return
                }
            } catch {
                print("⚠️ Ошибка проверки размера: \(error)")
            }
            
            // 3. АСИНХРОННАЯ ЗАГРУЗКА СВОЙСТВ
            Task {
                let asset = AVAsset(url: url)
                
                do {
                    print("🎬 Загружаю свойства видео...")
                    
                    // Проверяем доступность
                    let isReadable = try await asset.load(.isReadable)
                    let isPlayable = try await asset.load(.isPlayable)
                    let isExportable = try await asset.load(.isExportable)
                    
                    print("🎬 isReadable: \(isReadable)")
                    print("🎬 isPlayable: \(isPlayable)")
                    print("🎬 isExportable: \(isExportable)")
                    
                    if !isReadable {
                        print("❌ Видео не читается! Пробую еще раз...")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            self.generateThumbnailSafely(from: url)
                        }
                        return
                    }
                    
                    // Получаем длительность
                    let duration = try await asset.load(.duration)
                    let durationSeconds = CMTimeGetSeconds(duration)
                    
                    print("🎬 Длительность видео: \(durationSeconds) сек")
                    
                    if durationSeconds.isNaN || durationSeconds <= 0 {
                        print("⚠️ Невалидная длительность: \(durationSeconds)")
                        recordedVideoDuration = 1.0
                    } else {
                        recordedVideoDuration = durationSeconds
                    }
                    
                    // 4. ГЕНЕРАЦИЯ THUMBNAIL
                    print("🎬 Генерирую thumbnail...")
                    
                    let imageGenerator = AVAssetImageGenerator(asset: asset)
                    imageGenerator.appliesPreferredTrackTransform = true
                    imageGenerator.maximumSize = CGSize(width: 400, height: 400)
                    
                    // Берем время в середине видео (но не больше 2 секунд)
                    let thumbnailTimeSeconds = min(2.0, durationSeconds * 0.5)
                    let thumbnailTime = CMTime(seconds: thumbnailTimeSeconds, preferredTimescale: 600)
                    
                    print("🎬 Время для thumbnail: \(thumbnailTimeSeconds) сек")
                    
                    do {
                        let cgImage = try await imageGenerator.image(at: thumbnailTime).image
                        let thumbnail = UIImage(cgImage: cgImage)
                        
                        DispatchQueue.main.async {
                            self.videoThumbnail = thumbnail
                            print("✅ THUMBNAIL УСПЕШНО СГЕНЕРИРОВАН!")
                            print("📷 Размер thumbnail: \(thumbnail.size)")
                        }
                        
                    } catch {
                        print("⚠️ Ошибка генерации thumbnail: \(error)")
                        
                        // Пробуем взять первый кадр
                        let firstTime = CMTime(seconds: 0.1, preferredTimescale: 600)
                        do {
                            let cgImage = try await imageGenerator.image(at: firstTime).image
                            let thumbnail = UIImage(cgImage: cgImage)
                            
                            DispatchQueue.main.async {
                                self.videoThumbnail = thumbnail
                                print("✅ Thumbnail создан из первого кадра")
                            }
                        } catch {
                            print("❌ Не удалось сгенерировать thumbnail вообще")
                            
                            // Создаем placeholder
                            DispatchQueue.main.async {
                                self.videoThumbnail = self.createVideoPlaceholder()
                            }
                        }
                    }
                    
                } catch {
                    print("❌ Ошибка загрузки свойств видео: \(error)")
                    print("🔄 Пробую еще раз через 0.5 сек...")
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.generateThumbnailSafely(from: url)
                    }
                }
            }
        }
    }

    // Вспомогательная функция для placeholder
    private func createVideoPlaceholder() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 400))
        
        return renderer.image { context in
            // Серый фон
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 400, height: 400))
            
            // Иконка видео
            let videoIcon = UIImage(systemName: "video.fill")?
                .withTintColor(.white, renderingMode: .alwaysOriginal)
            
            if let icon = videoIcon {
                let iconSize = CGSize(width: 80, height: 80)
                let iconRect = CGRect(
                    x: (400 - iconSize.width) / 2,
                    y: (400 - iconSize.height) / 2,
                    width: iconSize.width,
                    height: iconSize.height
                )
                icon.draw(in: iconRect)
            }
        }
    }
    
    private func cleanup() {
        stopTimer()
        stopPreviewVideo()
        recorder.stopSession()
        previewPlayer = nil
        
        // Очищаем временные файлы если не отправлено
        if let videoURL = recordedVideoURL {
            try? FileManager.default.removeItem(at: videoURL)
            recordedVideoURL = nil
        }
        
        // Удаляем наблюдателей
        NotificationCenter.default.removeObserver(self)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        guard !time.isNaN && !time.isInfinite else { return "0:00" }
        
        let totalSeconds = Int(time)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}


// MARK: - Video Progress Slider

struct VideoProgressSlider: View {
    @Binding var progress: Double
    @Binding var isSeeking: Bool
    let duration: TimeInterval
    let onSeek: (Double) -> Void
    
    @State private var dragProgress: Double?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Фоновый трек
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)
                
                // Заполненная часть
                Rectangle()
                    .fill(Color.blue)
                    .frame(width: geometry.size.width * CGFloat(progress), height: 4)
                
                // Ползунок
                Circle()
                    .fill(Color.white)
                    .frame(width: 20, height: 20)
                    .shadow(radius: 2)
                    .position(x: geometry.size.width * CGFloat(dragProgress ?? progress), y: 10)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                isSeeking = true
                                let newProgress = max(0, min(1, Double(value.location.x / geometry.size.width)))
                                dragProgress = newProgress
                                onSeek(newProgress)
                            }
                            .onEnded { _ in
                                isSeeking = false
                                dragProgress = nil
                            }
                    )
            }
        }
    }
}

struct VideoProgressView: View {
    let progress: Double
    let isRecording: Bool
    @Binding var isSeeking: Bool
    let onSeek: (Double) -> Void
    
    @State private var dragProgress: Double?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Фоновый трек
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)
                
                // Прогресс
                Rectangle()
                    .fill(isRecording ? Color.red : Color.blue)
                    .frame(width: geometry.size.width * CGFloat(progress), height: 4)
                
                // Ползунок (только для воспроизведения)
                if !isRecording {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 16, height: 16)
                        .shadow(radius: 2)
                        .position(x: geometry.size.width * CGFloat(dragProgress ?? progress), y: 8)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    isSeeking = true
                                    let newProgress = max(0, min(1, Double(value.location.x / geometry.size.width)))
                                    dragProgress = newProgress
                                    onSeek(newProgress)
                                }
                                .onEnded { _ in
                                    isSeeking = false
                                    dragProgress = nil
                                }
                        )
                }
            }
        }
    }
}

// MARK: - Custom Progress View

struct CustomProgressView: View {
    let progress: Double
    let isRecording: Bool
    @Binding var isSeeking: Bool
    let onSeek: (Double) -> Void
    
    @State private var dragProgress: Double?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Фоновый трек
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)
                
                // Прогресс
                Rectangle()
                    .fill(isRecording ? Color.red : Color.blue)
                    .frame(width: geometry.size.width * CGFloat(progress), height: 4)
                
                // Ползунок
                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                    .position(x: geometry.size.width * CGFloat(dragProgress ?? progress), y: 8)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                if !isRecording {
                                    isSeeking = true
                                    let newProgress = max(0, min(1, Double(value.location.x / geometry.size.width)))
                                    dragProgress = newProgress
                                    onSeek(newProgress)
                                }
                            }
                            .onEnded { _ in
                                if !isRecording {
                                    isSeeking = false
                                    dragProgress = nil
                                }
                            }
                    )
                    .opacity(isRecording ? 0 : 1)
            }
        }
    }
}

// MARK: - Video Preview Player View


// воспроизведение в кругу
// Воспроизведение в кругу (для VideoRecorderView)
struct VideoPlayerLayerView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> UniversalVideoPlayerUIView {
        let view = UniversalVideoPlayerUIView()
        view.setupPlayer(player)
        return view
    }
    
    func updateUIView(_ uiView: UniversalVideoPlayerUIView, context: Context) {
        if uiView.player !== player {
            uiView.setupPlayer(player)
        }
    }
}
      
// MARK: - Вспомогательные View

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.session = session
        return view
    }
    
    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        // Автоматически обрабатывается внутри UIView
    }
    
    static func dismantleUIView(_ uiView: CameraPreviewUIView, coordinator: ()) {
        uiView.session = nil
    }
}

// MARK: - CameraPreviewUIView (отдельный UIView для управления слоем)
class CameraPreviewUIView: UIView {
    var session: AVCaptureSession? {
        didSet {
            setupPreviewLayer()
        }
    }
    
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .black  // Черный фон чтобы был виден круг
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPreviewLayer() {
        // Удаляем старый слой
        previewLayer?.removeFromSuperlayer()
        
        guard let session = session else {
            print("❌ CameraPreviewUIView: нет сессии")
            return
        }
        
        // Создаем новый слой превью
        let newPreviewLayer = AVCaptureVideoPreviewLayer(session: session)
        newPreviewLayer.videoGravity = .resizeAspectFill  // ← ЗАПОЛНЕНИЕ
        newPreviewLayer.connection?.videoOrientation = .portrait
        
        // Добавляем слой
        self.layer.addSublayer(newPreviewLayer)
        previewLayer = newPreviewLayer
        
        // Немедленно устанавливаем frame
        previewLayer?.frame = self.layer.bounds
        
        print("✅ CameraPreviewUIView: слой создан, videoGravity = .resizeAspectFill")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        print("🎬 CameraPreviewUIView layoutSubviews: bounds = \(self.bounds)")
        
        // Обновляем frame previewLayer
        previewLayer?.frame = self.layer.bounds
        
        // Убеждаемся в правильном videoGravity
        previewLayer?.videoGravity = .resizeAspectFill
        
        // Маска для круглой формы
        let maskLayer = CAShapeLayer()
        maskLayer.frame = self.bounds
        
        let circlePath = UIBezierPath(
            ovalIn: CGRect(x: 0, y: 0,
                          width: self.bounds.width,
                          height: self.bounds.height)
        )
        maskLayer.path = circlePath.cgPath
        previewLayer?.mask = maskLayer
        
        print("🎬 Маска применена: размер круга = \(self.bounds.width)x\(self.bounds.height)")
    }
}


// MARK: - Упрощенный видео рекордер


class VideoRecorder: NSObject, ObservableObject, AVCaptureFileOutputRecordingDelegate {
    let session = AVCaptureSession()
    private var movieOutput: AVCaptureMovieFileOutput?
    private var videoInput: AVCaptureDeviceInput?
    private var audioInput: AVCaptureDeviceInput?
    private var outputURL: URL?
    
    private var currentCameraPosition: AVCaptureDevice.Position = .front // ← СОХРАНЯЕМ ПОЗИЦИЮ по горизонт зеркал - да / нет
    private var backgroundTaskIdentifier: UIBackgroundTaskIdentifier?

      private var audioSessionConfiguredForRecording = false
    
    private var audioCheckTimer: Timer?
      private var isRecordingInBackground = false
    
    

    
    
    
    // MARK: - Конфигурация сессии
    
    
    func configureSession(position: AVCaptureDevice.Position = .front, completion: @escaping (Bool) -> Void) {
        currentCameraPosition = position // ← ЗАПОМИНАЕМ ПОЗИЦИЮ КАМЕРЫ
        
        // КРИТИЧЕСКИ ВАЖНО: Настройка аудиосессии ДО начала конфигурации
        do {
            if let audioDevice = AVCaptureDevice.default(for: .audio) {
                print("🎤 Найден аудиоустройство: \(audioDevice.localizedName)")
                
                let newAudioInput = try AVCaptureDeviceInput(device: audioDevice)
                if session.canAddInput(newAudioInput) {
                    session.addInput(newAudioInput)
                    audioInput = newAudioInput
                    print("✅ Аудио вход добавлен успешно")
                    
                    // Проверяем формат
                    print("🎤 Формат аудио: \(audioDevice.activeFormat)")
                    
                } else {
                    print("⚠️ Не удалось добавить аудио вход в сессию")
                }
            } else {
                print("❌ Аудиоустройство не найдено!")
            }
        } catch {
            print("⚠️ Не удалось добавить аудио вход: \(error)")
        }
        
        // Важно: конфигурируем сессию ДО запуска
        session.beginConfiguration()
        session.sessionPreset = .high // Используем .high для лучшей совместимости
        
        // 1. Удаляем старые входы
        if let oldVideoInput = videoInput {
            session.removeInput(oldVideoInput)
        }
        if let oldAudioInput = audioInput {
            session.removeInput(oldAudioInput)
        }
        
        // 2. Добавляем видео устройство
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                       for: .video,
                                                       position: position) else {
            session.commitConfiguration()
            completion(false)
            return
        }
        
        do {
            let newVideoInput = try AVCaptureDeviceInput(device: videoDevice)
            if session.canAddInput(newVideoInput) {
                session.addInput(newVideoInput)
                videoInput = newVideoInput
            } else {
                session.commitConfiguration()
                completion(false)
                return
            }
        } catch {
            print("❌ Ошибка создания видео входа: \(error)")
            session.commitConfiguration()
            completion(false)
            return
        }
        
        // 3. Добавляем аудио устройство - КРИТИЧЕСКИ ВАЖНО для длительной записи
        do {
            if let audioDevice = AVCaptureDevice.default(for: .audio) {
                let newAudioInput = try AVCaptureDeviceInput(device: audioDevice)
                if session.canAddInput(newAudioInput) {
                    session.addInput(newAudioInput)
                    audioInput = newAudioInput
                    print("✅ Аудио вход добавлен успешно для длительной записи")
                    
                    // Настройка аудиоформата для длительной записи
                    try audioDevice.lockForConfiguration()
                    
                    // Используем формат, который поддерживает длительную запись
                    // activeFormat не optional, просто печатаем его
                    let audioFormat = audioDevice.activeFormat
                    print("🎤 Формат аудио:")
                   // print("   - Format Description: \(audioFormat.formatDescription)")
                 //   print("   - Media Type: \(audioFormat.mediaType.rawValue)")
              //      print("   - Sample Rate: \(audioFormat.sampleRate)")
                    
                    audioDevice.unlockForConfiguration()
                }
            }
        } catch {
            print("⚠️ Не удалось добавить аудио вход: \(error)")
            print("⚠️ ВНИМАНИЕ: Видео будет записано БЕЗ ЗВУКА!")
            // Не прерываем - продолжаем без звука
        }
        
        // 4. КРИТИЧЕСКИ ВАЖНО: Добавляем вывод для записи, если еще не добавлен
        if movieOutput == nil {
            let newMovieOutput = AVCaptureMovieFileOutput()
            
            // Устанавливаем максимальную длительность записи (90 секунд)
            newMovieOutput.maxRecordedDuration = CMTime(seconds: 90, preferredTimescale: 600)
            
            // Устанавливаем максимальный размер файла (50MB)
            newMovieOutput.maxRecordedFileSize = 50 * 1024 * 1024 // 50MB
            
            movieOutput = newMovieOutput
        }
        
        // 5. Добавляем вывод к сессии
        if let movieOutput = movieOutput, session.canAddOutput(movieOutput) {
            // Удаляем старый вывод, если был
            if !session.outputs.isEmpty {
                for output in session.outputs {
                    session.removeOutput(output)
                }
            }
            session.addOutput(movieOutput)
            print("✅ AVCaptureMovieFileOutput добавлен к сессии")
            print("   - Макс. длительность: 90 сек")
            print("   - Макс. размер: 50MB")
            
            // Настраиваем соединения для записи
            if let videoConnection = movieOutput.connection(with: .video) {
                videoConnection.isEnabled = true
                videoConnection.videoOrientation = .portrait
                
                // Настраиваем стабилизацию для длительной записи
                if videoConnection.isVideoStabilizationSupported {
                    videoConnection.preferredVideoStabilizationMode = .auto
                    print("🎬 Стабилизация видео включена (auto)")
                }
                
                // Настройка для фронтальной камеры
                if position == .front && videoConnection.isVideoMirroringSupported {
                    videoConnection.isVideoMirrored = true
                    print("🪞 Зеркалирование включено для фронтальной камеры")
                }
                
                print("📹 Видеосоединение настроено: \(videoConnection.isActive ? "активно" : "неактивно")")
            }
            
            // КРИТИЧЕСКИ ВАЖНО: Настраиваем аудиосоединение для длительной записи
            if let audioConnection = movieOutput.connection(with: .audio) {
                audioConnection.isEnabled = true
                print("🎤 Аудиосоединение настроено: \(audioConnection.isActive ? "активно" : "неактивно")")
                
                // ВНИМАНИЕ: Аудиосоединения не имеют свойств isAudioMirroringSupported и isAudioMirrored
                // Это свойства только для видеосоединений
                // Аудио зеркалирование обычно не используется
                
                // Дополнительная диагностика аудиосоединения
                if let audioPort = audioConnection.audioChannels.first {
                    print("   - Аудиопорт: тут ошибка была")
                    print("   - Уровень громкости: тут ошибка была")
                }
            }
            
            print("📱 Камера: \(position == .front ? "передняя" : "задняя")")
        }
        
        session.commitConfiguration() // Завершаем конфигурацию ДО запуска
        
        // 6. Запускаем сессию в фоновом потоке
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            if !self.session.isRunning {
                self.session.startRunning()
                print("▶️ Capture session запущена")
            }
            
            // Небольшая задержка для стабилизации сессии
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                // Проверяем активные соединения для записи
                var hasActiveConnections = false
                
                if let movieOutput = self.movieOutput {
                    if let videoConnection = movieOutput.connection(with: .video),
                       videoConnection.isActive {
                        print("✅ Видеосоединение активно")
                        hasActiveConnections = true
                    }
                    
                    if let audioConnection = movieOutput.connection(with: .audio) {
                        print("🎤 Аудиосоединение: \(audioConnection.isActive ? "активно" : "неактивно")")
                    }
                }
                
                completion(hasActiveConnections)
            }
        }
    }
    
    // MARK: - Управление сессией
    
    func startSession(completion: @escaping (Bool) -> Void) {
        // Если сессия уже запущена, просто возвращаем success
        if session.isRunning {
            completion(true)
            return
        }
        
        // Иначе конфигурируем и запускаем
        configureSession(position: .front, completion: completion)
    }
    
    func stopSession() {
        if session.isRunning {
            session.stopRunning()
        }
    }
    
    // MARK: - Переключение камеры (исправленный метод)
    
    func switchCamera(to position: AVCaptureDevice.Position) {
        guard session.isRunning else {
            print("⚠️ Нельзя менять камеру: сессия не запущена")
            return
        }
        
        // Останавливаем сессию для безопасного переключения
        session.stopRunning()
        
        // Переконфигурируем с новой камерой
        configureSession(position: position) { success in
            if success {
                print("✅ Камера успешно переключена на \(position == .front ? "переднюю" : "заднюю")")
            } else {
                print("❌ Не удалось переключить камеру")
                // Пытаемся вернуться к предыдущей конфигурации
                self.configureSession(position: self.videoInput?.device.position ?? .front) { _ in }
            }
        }
    }
    
    // MARK: - Запись видео
    
    func startRecording(completion: @escaping (URL?, Error?) -> Void) {
        guard let movieOutput = movieOutput, !movieOutput.isRecording else {
            completion(nil, NSError(domain: "VideoRecorder", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Уже идет запись"]))
            return
        }
        
        print("🎬" + String(repeating: "=", count: 50))
        print("🎬 НАЧИНАЮ ЗАПИСЬ... Проверяю все настройки...")
        print("🎬" + String(repeating: "=", count: 50))
        
        // 🔥 КРИТИЧЕСКИ ВАЖНО: Проверяем начальное состояние ДО любых изменений
        let initialAudioSession = AVAudioSession.sharedInstance()
        print("🔍 НАЧАЛЬНОЕ СОСТОЯНИЕ AVAudioSession:")
        print("   - Категория: \(initialAudioSession.category.rawValue)")
        print("   - Режим: \(initialAudioSession.mode.rawValue)")
        print("   - Доступен вход: \(initialAudioSession.isInputAvailable ? "ДА ✅" : "НЕТ ❌")")
        print("   - isOtherAudioPlaying: \(initialAudioSession.isOtherAudioPlaying)")
        print("   - Состояние приложения: \(UIApplication.shared.applicationState.rawValue)")
        print("   - Background time remaining: \(UIApplication.shared.backgroundTimeRemaining)")
        
        // ВАЖНО: Отключаем спящий режим
        UIApplication.shared.isIdleTimerDisabled = true
        print("⏰ Спящий режим ОТКЛЮЧЕН")
        
        // КРИТИЧЕСКИ ВАЖНО: Настройка аудиосессии для длительной записи
        print("\n🎤 ШАГ 1: Настройка AVAudioSession для длительной записи...")
        
        do {
            let audioSession = AVAudioSession.sharedInstance()
            
            print("   - ДО setCategory: категория = \(audioSession.category.rawValue)")
            print("   - ДО setCategory: режим = \(audioSession.mode.rawValue)")
            
            // ВАЖНО: Для длительной записи в фоне используем эти параметры
            try audioSession.setCategory(
                .playAndRecord,
                mode: .videoRecording,
                options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers]
            )
            
            print("   - ПОСЛЕ setCategory: категория = \(audioSession.category.rawValue) ✅")
            print("   - ПОСЛЕ setCategory: режим = \(audioSession.mode.rawValue) ✅")
            
            // Устанавливаем предпочтительные параметры для стабильной записи
            print("   - Устанавливаю предпочтительные параметры...")
            try audioSession.setPreferredSampleRate(44100.0)
            try audioSession.setPreferredIOBufferDuration(0.005)
            
            print("   - ДО setActive: isInputAvailable = \(audioSession.isInputAvailable)")
            print("   - ДО setActive: isOtherAudioPlaying = \(audioSession.isOtherAudioPlaying)")
            
            // Ключевой момент: активируем с опцией для уведомления других приложений
            try audioSession.setActive(true, options: [.notifyOthersOnDeactivation])
            
            print("   - ПОСЛЕ setActive: isInputAvailable = \(audioSession.isInputAvailable ? "ДА ✅" : "НЕТ ❌")")
            print("   - ПОСЛЕ setActive: isOtherAudioPlaying = \(audioSession.isOtherAudioPlaying)")
            
            // Полная проверка всех параметров
            print("\n✅ AVAudioSession успешно настроена:")
            print("   - Категория: \(audioSession.category.rawValue)")
            print("   - Режим: \(audioSession.mode.rawValue)")
            print("   - Sample Rate: \(audioSession.sampleRate) Hz")
            print("   - Preferred Sample Rate: \(audioSession.preferredSampleRate) Hz")
            print("   - I/O Buffer Duration: \(audioSession.ioBufferDuration) сек")
            print("   - Available Inputs: \(audioSession.availableInputs?.count ?? 0)")
            print("   - Current Route Inputs: \(audioSession.currentRoute.inputs)")
            print("   - Current Route Outputs: \(audioSession.currentRoute.outputs)")
            
            // Сохраняем состояние
            self.audioSessionConfiguredForRecording = true
            
        } catch {
            print("\n❌ ОШИБКА настройки AVAudioSession:")
            print("   - Ошибка: \(error.localizedDescription)")
            
            let nsError = error as NSError
            print("   - Domain: \(nsError.domain)")
            print("   - Code: \(nsError.code)")
            print("   - UserInfo: \(nsError.userInfo)")
            
            // Пробуем более простую настройку
            print("\n🔄 Пробую упрощенную настройку...")
            do {
                try AVAudioSession.sharedInstance().setCategory(.playAndRecord)
                try AVAudioSession.sharedInstance().setActive(true)
                print("✅ Использую базовую настройку AVAudioSession")
            } catch let simpleError {
                print("❌ Не удалось настроить AVAudioSession вообще: \(simpleError.localizedDescription)")
                completion(nil, error)
                return
            }
        }
        
        // Проверяем конфигурацию аудиосессии
        print("\n🔍 ШАГ 2: Полная диагностика конфигурации...")
        checkAudioSessionConfiguration()
        
        // Проверяем аудиосоединение
        print("\n🔍 ШАГ 3: Проверка аудиосоединения...")
        checkAndEnableAudioConnection()
        
        // Проверяем активное соединение
        guard let connection = movieOutput.connection(with: .video),
              connection.isActive else {
            print("❌ Нет активного видеосоединения для записи")
            completion(nil, NSError(domain: "VideoRecorder", code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Нет активного соединения для записи"]))
            return
        }
        
        // Проверяем аудиовход
        guard let _ = audioInput else {
            print("❌ Нет аудиовхода!")
            completion(nil, NSError(domain: "VideoRecorder", code: -5,
                userInfo: [NSLocalizedDescriptionKey: "Нет доступа к микрофону"]))
            return
        }
        
        print("\n✅ Все проверки пройдены. Готовлю запись...")
        
        // Создаем файл для записи
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileName = "video_\(UUID().uuidString).mp4"
        outputURL = tempDirectory.appendingPathComponent(fileName)
        
        guard let outputURL = outputURL else {
            print("❌ Не удалось создать URL для файла")
            completion(nil, NSError(domain: "VideoRecorder", code: -3,
                userInfo: [NSLocalizedDescriptionKey: "Не удалось создать файл"]))
            return
        }
        
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        // Настраиваем соединение
        connection.videoOrientation = .portrait
        
        if currentCameraPosition == .front && connection.isVideoMirroringSupported {
            connection.isVideoMirrored = true
            print("🪞 Зеркалирование включено для фронтальной камеры")
        }
        
        print("\n🎬" + String(repeating: "=", count: 50))
        print("🎬 ЗАПУСК ЗАПИСИ...")
        print("🎬" + String(repeating: "=", count: 50))
        print("📁 Файл: \(fileName)")
        print("📱 Камера: \(currentCameraPosition == .front ? "передняя" : "задняя")")
        print("📊 Состояние AVAudioSession перед записью:")
        print("   - Категория: \(AVAudioSession.sharedInstance().category.rawValue)")
        print("   - Режим: \(AVAudioSession.sharedInstance().mode.rawValue)")
        
        // ЗАПУСК МОНИТОРИНГА АУДИОСЕССИИ
        startAudioSessionMonitoring()
        
        print("\n▶️ Вызываю movieOutput.startRecording...")
        
        // Начинаем запись
        movieOutput.startRecording(to: outputURL, recordingDelegate: self)
        
        // Проверяем через 0.5 секунды
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            print("\n🔍 Проверка через 0.5 секунд...")
            
            if movieOutput.isRecording {
                print("✅ Запись УСПЕШНО началась!")
                
                // ВАЖНО: Проверяем аудиосоединение еще раз после начала записи
                if let audioConnection = movieOutput.connection(with: .audio) {
                    print("🎤 Аудиосоединение после старта записи: \(audioConnection.isActive ? "АКТИВНО ✅" : "НЕАКТИВНО ❌")")
                    print("   - Audio Channels: \(audioConnection.audioChannels.count)")
                    
                    // Если неактивно, пытаемся восстановить
                    if !audioConnection.isActive {
                        print("⚠️ Аудиосоединение неактивно после старта, восстанавливаю...")
                        audioConnection.isEnabled = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            print("🎤 Аудиосоединение после восстановления: \(audioConnection.isActive ? "АКТИВНО ✅" : "НЕАКТИВНО ❌")")
                        }
                    }
                }
                
                // Проверяем состояние AVAudioSession
                print("📊 AVAudioSession после начала записи:")
                let audioSession = AVAudioSession.sharedInstance()
                print("   - Категория: \(audioSession.category.rawValue)")
                print("   - Режим: \(audioSession.mode.rawValue)")
                print("   - isInputAvailable: \(audioSession.isInputAvailable ? "ДА" : "НЕТ")")
                
                completion(outputURL, nil)
            } else {
                print("❌ Запись НЕ началась!")
                print("   - isRecording: \(movieOutput.isRecording)")
                print("   - movieOutput: \(movieOutput)")
                
                // Проверяем AVAudioSession состояние
                print("📊 AVAudioSession состояние при ошибке:")
                let audioSession = AVAudioSession.sharedInstance()
                print("   - Категория: \(audioSession.category.rawValue)")
                print("   - isInputAvailable: \(audioSession.isInputAvailable)")
                print("   - isOtherAudioPlaying: \(audioSession.isOtherAudioPlaying)")
                
                completion(nil, NSError(domain: "VideoRecorder", code: -4,
                    userInfo: [NSLocalizedDescriptionKey: "Не удалось начать запись"]))
            }
        }
    }
    
    
    // MARK: - Мониторинг аудиосессии

    private func startAudioSessionMonitoring() {
        // Останавливаем старый таймер если был
        audioCheckTimer?.invalidate()
        
        print("\n🎤 Запускаю мониторинг AVAudioSession каждые 2 секунды...")
        
        // Счетчик для отслеживания времени
        var monitoringCounter = 0
        var startTime = Date()
        
        // Запускаем таймер для периодической проверки аудиосессии
        audioCheckTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            monitoringCounter += 1
            let currentTime = Date()
            let elapsedTime = currentTime.timeIntervalSince(startTime)
            let audioSession = AVAudioSession.sharedInstance()
            
            print("\n🎤 Мониторинг #\(monitoringCounter) - \(String(format: "%.1f", elapsedTime)) сек:")
            print("   - Время: \(currentTime)")
            print("   - Состояние приложения: \(UIApplication.shared.applicationState.rawValue)")
            print("   - Категория: \(audioSession.category.rawValue)")
            print("   - Режим: \(audioSession.mode.rawValue)")
            print("   - isInputAvailable: \(audioSession.isInputAvailable ? "ДА" : "НЕТ")")
            print("   - isOtherAudioPlaying: \(audioSession.isOtherAudioPlaying)")
            
            // Проверяем аудиосоединение
            if let movieOutput = self.movieOutput,
               let audioConnection = movieOutput.connection(with: .audio) {
                
                print("   - Аудиосоединение: \(audioConnection.isActive ? "АКТИВНО ✅" : "НЕАКТИВНО ❌")")
                print("   - Audio Channels: \(audioConnection.audioChannels.count)")
                
                // КРИТИЧЕСКАЯ ПРОВЕРКА: Если прошло более 8 секунд и аудио отключилось
                if elapsedTime > 8.0 && !audioConnection.isActive {
                    print("🚨 КРИТИЧЕСКОЕ СОБЫТИЕ: Аудиосоединение отключилось на \(String(format: "%.1f", elapsedTime)) секунде!")
                    print("   - Восстанавливаю соединение...")
                    audioConnection.isEnabled = true
                    
                    // Экстренное восстановление AVAudioSession
                    do {
                        try audioSession.setActive(false)
                        try audioSession.setCategory(.playAndRecord, mode: .videoRecording)
                        try audioSession.setActive(true)
                        print("   - AVAudioSession экстренно восстановлена")
                    } catch {
                        print("   - Ошибка восстановления: \(error)")
                    }
                }
            }
            
            // Если приложение в фоне и аудиосессия неактивна - переактивируем
            if (UIApplication.shared.applicationState == .background ||
                UIApplication.shared.applicationState == .inactive) &&
                self.isRecordingInBackground {
                
                print("📱 Приложение в фоне, проверяю аудиосессию...")
                
                do {
                    if !audioSession.isOtherAudioPlaying {
                        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
                        print("   - AVAudioSession переактивирована в фоне")
                    }
                } catch {
                    print("   - Ошибка переактивации: \(error)")
                }
            }
        }
    }
    
    
    private func checkAndEnableAudioConnection() {
        guard let movieOutput = movieOutput else { return }
        
        if let audioConnection = movieOutput.connection(with: .audio) {
            print("🔍 Проверка аудиосоединения:")
            print("   - isEnabled: \(audioConnection.isEnabled)")
            print("   - isActive: \(audioConnection.isActive)")
            print("   - Audio Channels: \(audioConnection.audioChannels.count)")
            
            // Проверяем аудиоканалы
            for (index, channel) in audioConnection.audioChannels.enumerated() {
                print("   - Канал \(index): громкость тут ошибка 'volume' is unavailable in iOS")
                // AVCaptureAudioChannel не имеет portType, только volume
            }
            
            // Если не активно, пытаемся включить
            if !audioConnection.isActive {
                print("⚠️ Аудиосоединение неактивно, пытаюсь включить...")
                audioConnection.isEnabled = true
                
                // Перепроверяем через 0.1 секунды
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    print("   - После активации: \(audioConnection.isActive ? "активно ✅" : "неактивно ❌")")
                }
            }
        } else {
            print("❌ Аудиосоединение не найдено в movieOutput!")
        }
    }
    
    
    // VideoRecorder.swift - исправленный метод stopRecording
    // В методе stopRecording добавьте:

    func stopRecording(completion: @escaping (URL?) -> Void) {
        guard let movieOutput = movieOutput, movieOutput.isRecording else {
            print("⚠️ Нечего останавливать: запись не идет")
            completion(nil)
            return
        }
        
        print("🛑 Останавливаю запись видео...")
        
        // 1. Останавливаем мониторинг аудиосессии
        audioCheckTimer?.invalidate()
        audioCheckTimer = nil
        print("🎤 Мониторинг аудиосессии остановлен")
        
        // 2. Сохраняем URL перед остановкой
        let currentOutputURL = outputURL
        
        // 3. Останавливаем запись
        movieOutput.stopRecording()
        
        // 4. Восстанавливаем спящий режим
        UIApplication.shared.isIdleTimerDisabled = false
        print("⏰ Спящий режим восстановлен")
        
        // 5. Сбрасываем флаги
        isRecordingInBackground = false
        
        // НЕ деактивируем аудиосессию сразу - пользователь может смотреть видео со звуком
        
        // Даем время на обработку файла
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else {
                completion(nil)
                return
            }
            
            // Проверяем наличие аудиодорожки в записанном видео
            if let url = currentOutputURL {
                self.analyzeRecordedVideo(url: url)
            }
            
            if let url = currentOutputURL, FileManager.default.fileExists(atPath: url.path) {
                do {
                    let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                    let fileSize = attributes[.size] as? Int64 ?? 0
                    let mbSize = Double(fileSize) / (1024 * 1024)
                    
                    print("✅ Файл записан успешно!")
                    print("📁 Путь: \(url.path)")
                    print("📏 Размер файла: \(fileSize) байт (\(String(format: "%.2f", mbSize)) MB)")
                    
                    completion(url)
                } catch {
                    print("⚠️ Не удалось получить размер файла: \(error)")
                    completion(url)
                }
            } else {
                print("❌ Файл не найден или поврежден")
                completion(nil)
            }
        }
    }
    
    private func analyzeRecordedVideo(url: URL) {
        let asset = AVAsset(url: url)
        let audioTracks = asset.tracks(withMediaType: .audio)
        let videoTracks = asset.tracks(withMediaType: .video)
        
        print("📊 ПОДРОБНЫЙ АНАЛИЗ записанного видео:")
        print("   - Аудиодорожек: \(audioTracks.count)")
        print("   - Видеодорожек: \(videoTracks.count)")
        
        if audioTracks.isEmpty {
            print("⚠️ ВНИМАНИЕ: Видео записано БЕЗ ЗВУКА!")
            
            // Дополнительная диагностика
            let assetDuration = CMTimeGetSeconds(asset.duration)
            print("   - Длительность видео: \(assetDuration) сек")
            
            if let movieOutput = movieOutput,
               let audioConnection = movieOutput.connection(with: .audio) {
                print("🎤 Аудиосоединение было: \(audioConnection.isEnabled ? "включено" : "выключено")")
            }
        } else if let audioTrack = audioTracks.first {
            print("✅ Аудио записано успешно!")
            
            // Получаем детали аудиодорожки
            let formatDescriptions = audioTrack.formatDescriptions
            let naturalTimeScale = audioTrack.naturalTimeScale
            let duration = CMTimeGetSeconds(audioTrack.timeRange.duration)
            
            print("   - Формат аудио: \(formatDescriptions.count > 0 ? "есть" : "нет данных")")
            print("   - Частота дискретизации: \(naturalTimeScale)")
            print("   - Продолжительность аудио: \(duration) сек")
            
            // Сравниваем с видеодорожкой
            if let videoTrack = videoTracks.first {
                let videoDuration = CMTimeGetSeconds(videoTrack.timeRange.duration)
                print("   - Продолжительность видео: \(videoDuration) сек")
                
                let durationDifference = abs(videoDuration - duration)
                if durationDifference > 0.5 {
                    print("⚠️ РАСХОЖДЕНИЕ: аудио (\(duration) сек) и видео (\(videoDuration) сек) разной длины!")
                }
            }
        }
    }
    
    func checkAudioSessionConfiguration() {
        let audioSession = AVAudioSession.sharedInstance()
        
        print("\n🔍" + String(repeating: "=", count: 50))
        print("🔍 ПОЛНАЯ ДИАГНОСТИКА AVAudioSession")
        print("🔍" + String(repeating: "=", count: 50))
        
        print("📊 Основные параметры:")
        print("   - Категория: \(audioSession.category.rawValue)")
        print("   - Режим: \(audioSession.mode.rawValue)")
        print("   - Sample Rate: \(audioSession.sampleRate) Hz")
        print("   - Preferred Sample Rate: \(audioSession.preferredSampleRate) Hz")
        print("   - I/O Buffer Duration: \(audioSession.ioBufferDuration) сек")
        
        print("\n📊 Состояние устройства:")
        print("   - Можно записывать: \(audioSession.isInputAvailable ? "ДА ✅" : "НЕТ ❌")")
        print("   - Других аудио играет: \(audioSession.isOtherAudioPlaying ? "ДА" : "НЕТ")")
        print("   - Record Permission: \(audioSession.recordPermission.rawValue)")
        
        print("\n📊 Входы/выходы:")
        print("   - Current Input: \(audioSession.currentRoute.inputs)")
        print("   - Current Output: \(audioSession.currentRoute.outputs)")
        print("   - Available Inputs: \(audioSession.availableInputs ?? [])")
        print("   - Preferred Input: \(audioSession.preferredInput?.portName ?? "нет")")
        
        print("\n📊 Контекст приложения:")
        print("   - App State: \(UIApplication.shared.applicationState.rawValue)")
        print("   - Background Time Remaining: \(UIApplication.shared.backgroundTimeRemaining)")
        print("   - Idle Timer Disabled: \(UIApplication.shared.isIdleTimerDisabled)")
        
        // Проверяем разрешение на запись
        audioSession.requestRecordPermission { granted in
            print("   - Разрешение на запись: \(granted ? "ДА ✅" : "НЕТ ❌")")
        }
        
        print("🔍" + String(repeating: "=", count: 50))
    }

    // Добавьте этот вспомогательный метод в класс:
    private func getFileSize(url: URL) -> Int64? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.size] as? Int64
        } catch {
            print("⚠️ Не удалось получить размер файла: \(error)")
            return nil
        }
    }
    
    func cancelRecording() {
        if movieOutput?.isRecording == true {
            movieOutput?.stopRecording()
        }
        
        if let url = outputURL, FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: url)
        }
    }
    
    // MARK: - AVCaptureFileOutputRecordingDelegate
    
    func fileOutput(_ output: AVCaptureFileOutput,
                   didStartRecordingTo fileURL: URL,
                   from connections: [AVCaptureConnection]) {
        print("✅ Запись начата: \(fileURL.lastPathComponent)")
    }
    
    func fileOutput(_ output: AVCaptureFileOutput,
                   didFinishRecordingTo outputFileURL: URL,
                   from connections: [AVCaptureConnection],
                   error: Error?) {
        if let error = error {
            print("❌ Ошибка записи: \(error)")
        } else {
            print("✅ Запись завершена: \(outputFileURL.lastPathComponent)")
        }
    }
}



// 0000

// MARK: - Camera Manager
class CameraManager: NSObject, ObservableObject, AVCaptureFileOutputRecordingDelegate {
    let session = AVCaptureSession()
    private var movieOutput: AVCaptureMovieFileOutput?
    private var activeInput: AVCaptureDeviceInput?
    private var outputURL: URL?
    private var isRecordingPaused = false
    
    private var recordedSegments: [(url: URL, duration: TimeInterval)] = []
    
      private var currentSegmentURL: URL?
    
    func configureSession(position: AVCaptureDevice.Position, completion: @escaping (Bool) -> Void) {
        session.beginConfiguration()
        session.sessionPreset = .medium
        
        // Настройка устройства
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice) else {
            completion(false)
            return
        }
        
        if session.canAddInput(videoInput) {
            session.addInput(videoInput)
            activeInput = videoInput
        }
        
        // Настройка аудио
        guard let audioDevice = AVCaptureDevice.default(for: .audio),
              let audioInput = try? AVCaptureDeviceInput(device: audioDevice) else {
            completion(false)
            return
        }
        
        if session.canAddInput(audioInput) {
            session.addInput(audioInput)
        }
        
        // Настройка вывода
        movieOutput = AVCaptureMovieFileOutput()
        if let movieOutput = movieOutput, session.canAddOutput(movieOutput) {
            session.addOutput(movieOutput)
        }
        
        session.commitConfiguration()
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
            DispatchQueue.main.async {
                completion(true)
            }
        }
    }
    
    func switchCamera(to position: AVCaptureDevice.Position) {
        session.beginConfiguration()
        
        if let activeInput = activeInput {
            session.removeInput(activeInput)
        }
        
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice) else {
            session.commitConfiguration()
            return
        }
        
        if session.canAddInput(videoInput) {
            session.addInput(videoInput)
            self.activeInput = videoInput
        }
        
        session.commitConfiguration()
    }
    
    func startRecording(completion: @escaping (URL?, Error?) -> Void) {
        guard let movieOutput = movieOutput else {
            completion(nil, NSError(domain: "CameraManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Movie output not configured"]))
            return
        }
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileName = "video_segment_\(UUID().uuidString).mp4"
        outputURL = tempDirectory.appendingPathComponent(fileName)
        
        guard let outputURL = outputURL else { return }
        
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        movieOutput.startRecording(to: outputURL, recordingDelegate: self)
        completion(outputURL, nil)
    }
    
    func pauseRecording(completion: @escaping (URL?, TimeInterval) -> Void) {
         guard let movieOutput = movieOutput, movieOutput.isRecording else {
             completion(nil, 0)
             return
         }
         
         // Останавливаем запись текущего сегмента
         movieOutput.stopRecording()
         isRecordingPaused = true
         
         // Сохраняем информацию о сегменте
         if let outputURL = outputURL {
             let asset = AVAsset(url: outputURL)
             let duration = CMTimeGetSeconds(asset.duration)
             recordedSegments.append((url: outputURL, duration: duration))
             print("⏸️ Сегмент записан: \(outputURL.lastPathComponent), длительность: \(duration)")
             completion(outputURL, duration)
         } else {
             completion(nil, 0)
         }
     }
    
    func continueRecording(completion: @escaping (Bool) -> Void) {
          guard isRecordingPaused else {
              completion(false)
              return
          }
          
          // Создаем новый файл для следующего сегмента
          let tempDirectory = FileManager.default.temporaryDirectory
          let fileName = "video_segment_\(UUID().uuidString).mp4"
          let newSegmentURL = tempDirectory.appendingPathComponent(fileName)
          
          // Удаляем старый файл если существует
          if FileManager.default.fileExists(atPath: newSegmentURL.path) {
              try? FileManager.default.removeItem(at: newSegmentURL)
          }
          
          outputURL = newSegmentURL
          
          guard let movieOutput = movieOutput else {
              completion(false)
              return
          }
          
          // Начинаем запись нового сегмента
          movieOutput.startRecording(to: newSegmentURL, recordingDelegate: self)
          isRecordingPaused = false
          completion(true)
      }
      
      
    func mergeAllSegments(completion: @escaping (URL?) -> Void) {
           guard !recordedSegments.isEmpty else {
               completion(nil)
               return
           }
           
           // Если только один сегмент, просто возвращаем его
           if recordedSegments.count == 1 {
               completion(recordedSegments[0].url)
               return
           }
           
           let composition = AVMutableComposition()
           var currentTime = CMTime.zero
           
           // Добавляем все сегменты в композицию
           for segment in recordedSegments {
               let asset = AVAsset(url: segment.url)
               let videoDuration = CMTime(seconds: segment.duration, preferredTimescale: 600)
               
               do {
                   // Видео
                   if let videoTrack = asset.tracks(withMediaType: .video).first {
                       let compositionVideoTrack = composition.addMutableTrack(
                           withMediaType: .video,
                           preferredTrackID: kCMPersistentTrackID_Invalid
                       )
                       try compositionVideoTrack?.insertTimeRange(
                           CMTimeRange(start: .zero, duration: videoDuration),
                           of: videoTrack,
                           at: currentTime
                       )
                   }
                   
                   // Аудио
                   if let audioTrack = asset.tracks(withMediaType: .audio).first {
                       let compositionAudioTrack = composition.addMutableTrack(
                           withMediaType: .audio,
                           preferredTrackID: kCMPersistentTrackID_Invalid
                       )
                       try compositionAudioTrack?.insertTimeRange(
                           CMTimeRange(start: .zero, duration: videoDuration),
                           of: audioTrack,
                           at: currentTime
                       )
                   }
                   
                   currentTime = CMTimeAdd(currentTime, videoDuration)
                   
               } catch {
                   print("Ошибка добавления сегмента: \(error)")
               }
           }
           
           // Экспортируем объединённое видео
           let exportSession = AVAssetExportSession(
               asset: composition,
               presetName: AVAssetExportPresetMediumQuality
           )
           
           let outputURL = FileManager.default.temporaryDirectory
               .appendingPathComponent("merged_video_\(UUID().uuidString).mp4")
           
           exportSession?.outputURL = outputURL
           exportSession?.outputFileType = .mp4
           exportSession?.shouldOptimizeForNetworkUse = true
           
           exportSession?.exportAsynchronously {
               switch exportSession?.status {
               case .completed:
                   // Очищаем временные сегменты
                   self.recordedSegments.forEach { segment in
                       try? FileManager.default.removeItem(at: segment.url)
                   }
                   self.recordedSegments.removeAll()
                   completion(outputURL)
               default:
                   completion(nil)
               }
           }
       }
    
    func stopRecording(completion: @escaping (URL?, TimeInterval) -> Void) {
            guard let movieOutput = movieOutput, movieOutput.isRecording else {
                completion(nil, 0)
                return
            }
            
            // Останавливаем запись текущего сегмента
            movieOutput.stopRecording()
            isRecordingPaused = false
            
            // Если есть текущий сегмент, добавляем его
            if let outputURL = outputURL {
                let asset = AVAsset(url: outputURL)
                let duration = CMTimeGetSeconds(asset.duration)
                recordedSegments.append((url: outputURL, duration: duration))
            }
            
            // Объединяем все сегменты
            mergeVideoSegments { mergedURL in
                if let mergedURL = mergedURL {
                    let asset = AVAsset(url: mergedURL)
                    let totalDuration = CMTimeGetSeconds(asset.duration)
                    print("✅ Все сегменты объединены: \(mergedURL.lastPathComponent), общая длительность: \(totalDuration)")
                    completion(mergedURL, totalDuration)
                } else {
                    completion(nil, 0)
                }
            }
        }
    
    private func mergeVideoSegments(completion: @escaping (URL?) -> Void) {
         guard !recordedSegments.isEmpty else {
             completion(nil)
             return
         }
         
         // Если только один сегмент, просто возвращаем его
         if recordedSegments.count == 1 {
             completion(recordedSegments[0].url)
             return
         }
         
         print("🔗 Объединяю \(recordedSegments.count) сегментов...")
         
         let composition = AVMutableComposition()
         var currentTime = CMTime.zero
         
         // Добавляем все сегменты
         for segment in recordedSegments {
             let asset = AVAsset(url: segment.url)
             let videoDuration = CMTime(seconds: segment.duration, preferredTimescale: 600)
             
             do {
                 // Добавляем видео дорожку
                 if let videoTrack = asset.tracks(withMediaType: .video).first {
                     let compositionVideoTrack = composition.addMutableTrack(
                         withMediaType: .video,
                         preferredTrackID: kCMPersistentTrackID_Invalid
                     )
                     try compositionVideoTrack?.insertTimeRange(
                         CMTimeRange(start: .zero, duration: videoDuration),
                         of: videoTrack,
                         at: currentTime
                     )
                 }
                 
                 // Добавляем аудио дорожку
                 if let audioTrack = asset.tracks(withMediaType: .audio).first {
                     let compositionAudioTrack = composition.addMutableTrack(
                         withMediaType: .audio,
                         preferredTrackID: kCMPersistentTrackID_Invalid
                     )
                     try compositionAudioTrack?.insertTimeRange(
                         CMTimeRange(start: .zero, duration: videoDuration),
                         of: audioTrack,
                         at: currentTime
                     )
                 }
                 
                 currentTime = CMTimeAdd(currentTime, videoDuration)
                 
             } catch {
                 print("❌ Ошибка добавления сегмента: \(error)")
             }
         }
         
         // Экспортируем объединенное видео
         let exportSession = AVAssetExportSession(
             asset: composition,
             presetName: AVAssetExportPresetMediumQuality
         )
         
         let outputURL = FileManager.default.temporaryDirectory
             .appendingPathComponent("merged_video_\(UUID().uuidString).mp4")
         
         exportSession?.outputURL = outputURL
         exportSession?.outputFileType = .mp4
         exportSession?.shouldOptimizeForNetworkUse = true
         
         print("⏳ Начинаю экспорт объединенного видео...")
         
         exportSession?.exportAsynchronously {
             DispatchQueue.main.async {
                 switch exportSession?.status {
                 case .completed:
                     print("✅ Видео успешно объединено!")
                     
                     // Очищаем временные сегменты
                     self.recordedSegments.forEach { segment in
                         try? FileManager.default.removeItem(at: segment.url)
                     }
                     self.recordedSegments.removeAll()
                     
                     completion(outputURL)
                     
                 case .failed:
                     if let error = exportSession?.error {
                         print("❌ Ошибка объединения видео: \(error)")
                     }
                     completion(nil)
                     
                 default:
                     completion(nil)
                 }
             }
         }
     }
    
    func stopSession() {
        session.stopRunning()
    }
    
    // MARK: - AVCaptureFileOutputRecordingDelegate
    func fileOutput(_ output: AVCaptureFileOutput, didStartRecordingTo fileURL: URL, from connections: [AVCaptureConnection]) {
        print("Начало записи видео")
    }
    
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        if let error = error {
            print("Ошибка записи видео: \(error)")
        } else {
            print("Запись видео завершена: \(outputFileURL)")
        }
    }
    
    
    
}





// MARK: - Video Player View
struct VideoPlayerView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.frame = view.bounds
        
        // Создаем круглую маску
        let maskLayer = CAShapeLayer()
        let circlePath = UIBezierPath(ovalIn: view.bounds)
        maskLayer.path = circlePath.cgPath
        playerLayer.mask = maskLayer
        
        view.layer.addSublayer(playerLayer)
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        guard let playerLayer = uiView.layer.sublayers?.first as? AVPlayerLayer else { return }
        
        playerLayer.frame = uiView.bounds
        playerLayer.player = player
        
        // Обновляем круглую маску
        if let maskLayer = playerLayer.mask as? CAShapeLayer {
            let circlePath = UIBezierPath(ovalIn: uiView.bounds)
            maskLayer.path = circlePath.cgPath
        }
    }
    
    static func dismantleUIView(_ uiView: UIView, coordinator: ()) {
        if let playerLayer = uiView.layer.sublayers?.first as? AVPlayerLayer {
            playerLayer.removeFromSuperlayer()
        }
    }
}



// MARK: - FullscreenVideoView.swift
struct FullscreenVideoView: View {
    let videoURL: URL
    @Binding var isPlaying: Bool
    @Binding var player: AVPlayer?
    @Binding var isPresented: Bool
    
    @State private var currentTime: Double = 0
    @State private var duration: Double = 0
    @State private var isSeeking = false
    @State private var showControls = true
    @State private var controlsTimer: Timer?
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VideoPlayer(player: player)
                .ignoresSafeArea()
                .onTapGesture {
                    toggleControls()
                }
            
            if showControls {
                VStack {
                    // Верхняя панель
                    HStack {
                        Button(action: {
                            player?.pause()
                            isPresented = false
                        }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(.white)
                                .padding()
                                .background(Circle().fill(Color.black.opacity(0.5)))
                        }
                        .padding()
                        
                        Spacer()
                    }
                    
                    Spacer()
                    
                    // Центральная кнопка плей/пауза
                    Button(action: togglePlayback) {
                        Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.white)
                            .shadow(radius: 10)
                    }
                    .padding(.bottom, 30)
                    
                    // Нижняя панель с прогрессом
                    VStack(spacing: 10) {
                        HStack {
                            Text(formatTime(currentTime))
                                .font(.caption)
                                .foregroundColor(.white)
                            
                            Slider(
                                value: $currentTime,
                                in: 0...max(duration, 1),
                                onEditingChanged: { editing in
                                    isSeeking = editing
                                    if !editing, let player = player {
                                        let time = CMTime(seconds: currentTime, preferredTimescale: 600)
                                        player.seek(to: time)
                                    }
                                }
                            )
                            .accentColor(.blue)
                            
                            Text(formatTime(duration))
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal)
                        
                        HStack(spacing: 40) {
                            Button(action: rewind15) {
                                Image(systemName: "gobackward.15")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                            
                            Button(action: forward15) {
                                Image(systemName: "goforward.15")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    .padding()
                    .background(Color.black.opacity(0.7))
                }
            }
        }
        .onAppear {
            setupPlayer()
            setupTimer()
            startControlsTimer()
        }
        .onDisappear {
            controlsTimer?.invalidate()
            player?.pause()
        }
        .onChange(of: isPlaying) {  newValue in
            if !newValue {
                showControls = true
                startControlsTimer()
            }
        }
    }
    
    private func setupPlayer() {
        if player == nil {
            player = AVPlayer(url: videoURL)
        }
        
        // Получаем длительность видео
        let asset = AVAsset(url: videoURL)
        duration = CMTimeGetSeconds(asset.duration)
        
        // Таймер для обновления прогресса
        let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
        player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            if !isSeeking {
                currentTime = CMTimeGetSeconds(time)
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { _ in
            isPlaying = false
            player?.seek(to: .zero)
            currentTime = 0
        }
    }
    
    private func setupTimer() {
        let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
        player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            if !isSeeking {
                currentTime = CMTimeGetSeconds(time)
            }
        }
    }
    
    private func togglePlayback() {
        if isPlaying {
            player?.pause()
        } else {
            player?.play()
        }
        isPlaying.toggle()
        startControlsTimer()
    }
    
    private func toggleControls() {
        withAnimation {
            showControls.toggle()
        }
        if showControls {
            startControlsTimer()
        }
    }
    
    private func startControlsTimer() {
        controlsTimer?.invalidate()
        controlsTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            withAnimation {
                showControls = false
            }
        }
    }
    
    private func rewind15() {
        let newTime = max(currentTime - 15, 0)
        seekTo(time: newTime)
    }
    
    private func forward15() {
        let newTime = min(currentTime + 15, duration)
        seekTo(time: newTime)
    }
    
    private func seekTo(time: Double) {
        currentTime = time
        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        player?.seek(to: cmTime)
        startControlsTimer()
    }
    
    private func formatTime(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

class UniversalVideoPlayerUIView: UIView {
    var playerLayer: AVPlayerLayer?
    var player: AVPlayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .clear
        self.clipsToBounds = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupPlayer(_ player: AVPlayer) {
        print("🎬 UniversalVideoPlayerUIView: setupPlayer")
        
        playerLayer?.removeFromSuperlayer()
        
        let newPlayerLayer = AVPlayerLayer(player: player)
        
        // ВАЖНО: Убираем transform, т.к. видео уже зеркалировано при записи
        newPlayerLayer.videoGravity = .resizeAspectFill
        newPlayerLayer.contentsGravity = .center
        newPlayerLayer.frame = self.bounds
        
        // НЕ применяем mirroring transform
        // newPlayerLayer.transform = CATransform3DMakeScale(-1, 1, 1) // ← УДАЛИТЬ!
        
        // Круглая маска
        let maskLayer = CAShapeLayer()
        maskLayer.frame = self.bounds
        let circlePath = UIBezierPath(ovalIn: self.bounds)
        maskLayer.path = circlePath.cgPath
        newPlayerLayer.mask = maskLayer
        
        self.layer.addSublayer(newPlayerLayer)
        self.playerLayer = newPlayerLayer
        self.player = player
        
        print("🎬 Видео отображается БЕЗ зеркалирования (уже записано зеркалированным)")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        playerLayer?.frame = self.bounds
        playerLayer?.videoGravity = .resizeAspectFill
        playerLayer?.contentsGravity = .center
        
        // НЕ применяем transform
        // playerLayer?.transform = CATransform3DMakeScale(-1, 1, 1) // ← УДАЛИТЬ!
        
        // Обновляем маску
        if let maskLayer = playerLayer?.mask as? CAShapeLayer {
            maskLayer.frame = self.bounds
            let circlePath = UIBezierPath(ovalIn: self.bounds)
            maskLayer.path = circlePath.cgPath
        }
    }
}

