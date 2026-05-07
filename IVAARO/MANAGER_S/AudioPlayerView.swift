//// Обновленный AudioPlayerView.swift


import SwiftUI
import AVFoundation
import MediaPlayer

struct AudioPlayerView: View {
    let audioURL: URL
    let duration: TimeInterval
    @State private var isPlaying = false
    @State private var currentTime: TimeInterval = 0
    @State private var audioPlayer: AVAudioPlayer?
    @State private var timer: Timer?
    @State private var nowPlayingInfo: [String: Any] = [:]
    
    private var formattedCurrentTime: String {
        let minutes = Int(currentTime) / 60
        let seconds = Int(currentTime) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private var progress: CGFloat {
        guard duration > 0 else { return 0 }
        return CGFloat(currentTime / duration)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                // Кнопка Play/Pause
                Button(action: togglePlay) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    // Прогресс-бар
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Фон прогресс-бара
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 4)
                            
                            // Прогресс
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.blue)
                                .frame(width: geometry.size.width * progress, height: 4)
                        }
                    }
                    .frame(height: 4)
                    
                    // Время
                    HStack {
                        Text(formattedCurrentTime)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Text(formattedDuration)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(1)) // внутренний фон плеера
        .cornerRadius(10)
        .onAppear {
            setupAudioPlayer()
            setupRemoteCommandCenter()
        }
        .onDisappear {
            stopPlayback()
            cleanupRemoteCommandCenter()
        }
    }
    
    private func setupAudioPlayer() {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
            audioPlayer?.delegate = AudioPlayerDelegate(
                onFinish: { [weak audioPlayer] in
                    DispatchQueue.main.async {
                        // Используем self напрямую
                        isPlaying = false
                        currentTime = 0
                        timer?.invalidate()
                        updateNowPlayingInfo()
                    }
                }
            )
            print("✅ Аудио плеер создан, длительность: \(duration)")
        } catch {
            print("❌ Ошибка создания аудио плеера: \(error)")
        }
    }
    
    private func togglePlay() {
        if isPlaying {
            pausePlayback()
        } else {
            startPlayback()
        }
    }
    
    private func startPlayback() {
        guard let player = audioPlayer else {
            print("❌ Аудио плеер не инициализирован")
            return
        }
        
        print("▶️ Начинаем воспроизведение аудио")
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ Аудио сессия настроена для фонового воспроизведения")
        } catch {
            print("❌ Ошибка настройки аудио сессии: \(error)")
        }
        
        player.play()
        isPlaying = true
        
        setupNowPlayingInfo()
        
        // Таймер обновляет только время, слабая ссылка только на audioPlayer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak audioPlayer] _ in
            guard let player = audioPlayer else {
                // Если audioPlayer уничтожен, останавливаем таймер
                return
            }
            
            // Обновляем время на главном потоке
            DispatchQueue.main.async {
                self.currentTime = player.currentTime
                self.updateNowPlayingInfo()
            }
        }
        
        print("🎵 Воспроизведение начато, текущее время: \(currentTime)")
    }
    
    private func pausePlayback() {
        audioPlayer?.pause()
        isPlaying = false
        timer?.invalidate()
        updateNowPlayingInfo()
        print("⏸️ Воспроизведение приостановлено")
    }
    
    private func stopPlayback() {
        audioPlayer?.stop()
        isPlaying = false
        currentTime = 0
        timer?.invalidate()
        cleanupNowPlayingInfo()
        print("⏹️ Воспроизведение остановлено")
    }
    
    // MARK: - Control Center и фоновое воспроизведение
    
    private func setupNowPlayingInfo() {
        nowPlayingInfo = [
            MPMediaItemPropertyTitle: "Голосовое сообщение",
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
            MPMediaItemPropertyMediaType: MPMediaType.podcast.rawValue
        ]
        
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
        print("📱 Информация для Control Center настроена")
    }
    
    private func updateNowPlayingInfo() {
        nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
        
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }
    
    private func cleanupNowPlayingInfo() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        print("🧹 Информация Control Center очищена")
    }
    
    private func setupRemoteCommandCenter() {
  //      print("🎛️ Настраиваем Remote Command Center")
        
        let commandCenter = MPRemoteCommandCenter.shared()
        
        // Play command
        commandCenter.playCommand.addTarget { [weak audioPlayer] _ in
            print("▶️ Remote: Play command received")
            guard audioPlayer != nil else { return .commandFailed }
            DispatchQueue.main.async {
                self.startPlayback()
            }
            return .success
        }
        
        // Pause command
        commandCenter.pauseCommand.addTarget { [weak audioPlayer] _ in
            print("⏸️ Remote: Pause command received")
            guard audioPlayer != nil else { return .commandFailed }
            DispatchQueue.main.async {
                self.pausePlayback()
            }
            return .success
        }
        
        // Toggle play/pause
        commandCenter.togglePlayPauseCommand.addTarget { [weak audioPlayer] _ in
            print("🔄 Remote: Toggle play/pause command received")
            guard audioPlayer != nil else { return .commandFailed }
            DispatchQueue.main.async {
                self.togglePlay()
            }
            return .success
        }
        
        // Skip forward 15 seconds
        commandCenter.skipForwardCommand.preferredIntervals = [15]
        commandCenter.skipForwardCommand.addTarget { [weak audioPlayer] event in
            print("⏩ Remote: Skip forward command received")
            guard let player = audioPlayer else { return .commandFailed }
            
            let newTime = min(player.currentTime + 15, player.duration)
            player.currentTime = newTime
            DispatchQueue.main.async {
                self.currentTime = newTime
                self.updateNowPlayingInfo()
            }
            
            return .success
        }
        
        // Skip backward 15 seconds
        commandCenter.skipBackwardCommand.preferredIntervals = [15]
        commandCenter.skipBackwardCommand.addTarget { [weak audioPlayer] event in
            print("⏪ Remote: Skip backward command received")
            guard let player = audioPlayer else { return .commandFailed }
            
            let newTime = max(player.currentTime - 15, 0)
            player.currentTime = newTime
            DispatchQueue.main.async {
                self.currentTime = newTime
                self.updateNowPlayingInfo()
            }
            
            return .success
        }
        
        // Change playback position
        commandCenter.changePlaybackPositionCommand.addTarget { [weak audioPlayer] event in
            print("🎚️ Remote: Change playback position command received")
            guard let player = audioPlayer,
                  let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            
            player.currentTime = event.positionTime
            DispatchQueue.main.async {
                self.currentTime = event.positionTime
                self.updateNowPlayingInfo()
            }
            
            return .success
        }
        
        print("✅ Remote Command Center настроен")
    }
    
    private func cleanupRemoteCommandCenter() {
        print("🧹 Очищаем Remote Command Center")
        
        let commandCenter = MPRemoteCommandCenter.shared()
        commandCenter.playCommand.removeTarget(nil)
        commandCenter.pauseCommand.removeTarget(nil)
        commandCenter.togglePlayPauseCommand.removeTarget(nil)
        commandCenter.skipForwardCommand.removeTarget(nil)
        commandCenter.skipBackwardCommand.removeTarget(nil)
        commandCenter.changePlaybackPositionCommand.removeTarget(nil)
    }
}

// Обновленный делегат
class AudioPlayerDelegate: NSObject, AVAudioPlayerDelegate {
    private let onFinish: () -> Void
    
    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        super.init()
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        print("✅ Аудио воспроизведение завершено \(flag ? "успешно" : "с ошибкой")")
        onFinish()
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("❌ Ошибка декодирования аудио: \(error?.localizedDescription ?? "неизвестная")")
    }
}


