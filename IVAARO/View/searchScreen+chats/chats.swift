//  chats.swift
//  IVAARO
//
//  Created by Евгений Черников on 19.05.2025.
//

import SwiftUI
//import FirebaseCore
//import FirebaseAuth
//import FirebaseFirestore
import PhotosUI
import AVFoundation
import AVKit // Для VideoPlayer

// Удалил класс ScrollManager - больше не нужен

// Структура для превью аудио - ОБНОВЛЕННАЯ ВЕРСИЯ
struct AudioPreviewView: View {
    let duration: TimeInterval
    @Binding var isPlaying: Bool
    let onPlay: () -> Void
    let onPause: () -> Void
    let onDelete: () -> Void
    
    private var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Кнопка воспроизведения/паузы
            Button(action: {
                if isPlaying {
                    onPause()
                } else {
                    onPlay()
                }
            }) {
                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.blue)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Аудио сообщение")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                
                Text("Длительность: \(formattedDuration)")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Кнопка удаления
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.gray.opacity(0.08))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// Структура для комбинированного превью
struct CombinedPreviewView: View {
    let photoImage: UIImage?
    let audioDuration: TimeInterval?
    @Binding var isAudioPlaying: Bool
    let onDeletePhoto: () -> Void
    let onDeleteAudio: () -> Void
    let onPlayAudio: () -> Void
    let onPauseAudio: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Фото превью
            if let photoImage = photoImage {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: photoImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12, corners: [.topLeft, .topRight])
                    
                    // Кнопка удаления фото
                    Button(action: onDeletePhoto) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding(8)
                }
            }
            
            // Аудио превью (если есть)
            if let duration = audioDuration {
                AudioPreviewView(
                    duration: duration,
                    isPlaying: $isAudioPlaying,
                    onPlay: onPlayAudio,
                    onPause: onPauseAudio,
                    onDelete: onDeleteAudio
                )
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
                .background(
                    photoImage != nil ?
                    Color.white.opacity(0.95) :
                    Color.gray.opacity(0.08)
                )
                .cornerRadius(photoImage != nil ? 0 : 10, corners: photoImage != nil ? [] : .allCorners)
                .overlay(
                    Group {
                        if photoImage != nil {
                            Rectangle()
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 1)
                                .offset(y: -5)
                        }
                    }
                )
            }
        }
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

// Вью для индикатора записи
struct RecordingIndicatorView: View {
    let recordingTime: TimeInterval
    let audioLevel: Float
    @State private var pulseAnimation = false
    
    private var formattedTime: String {
        let minutes = Int(recordingTime) / 60
        let seconds = Int(recordingTime) % 60
        let milliseconds = Int((recordingTime.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%d:%02d.%02d", minutes, seconds, milliseconds)
    }
    
    var body: some View {
        HStack(spacing: 20) {
            // Пульсирующий индикатор записи
            Circle()
                .fill(Color.red)
                .frame(width: 20, height: 20)
                .scaleEffect(pulseAnimation ? 1.2 : 0.8)
                .animation(
                    Animation.easeInOut(duration: 0.6)
                        .repeatForever(autoreverses: true),
                    value: pulseAnimation
                )
                .onAppear {
                    pulseAnimation = true
                }
            
            // Визуализатор аудио
            AudioVisualizerView(level: audioLevel)
            
            // Таймер
            Text(formattedTime)
                .font(.system(size: 24, weight: .semibold, design: .monospaced))
                .foregroundColor(.red)
                .frame(minWidth: 100)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
        .background(Color.red.opacity(0.1))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.red.opacity(0.3), lineWidth: 2)
        )
    }
}

// Визуализатор аудио волн
struct AudioVisualizerView: View {
    let level: Float
    @State private var animationValues: [CGFloat] = Array(repeating: 0.3, count: 5)
    
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { index in
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.red)
                    .frame(width: 3, height: 20 * CGFloat(animationValues[index]))
                    .animation(
                        Animation.spring(response: 0.2, dampingFraction: 0.5)
                            .delay(Double(index) * 0.05),
                        value: animationValues[index]
                    )
            }
        }
        .onChange(of: level) {  newValue in
            updateAnimationValues(with: newValue)
        }
    }
    
    private func updateAnimationValues(with level: Float) {
        let normalizedLevel = max(0.1, min(1.0, CGFloat(level) * 2))
        
        for i in 0..<animationValues.count {
            if Bool.random() || i == 2 {
                animationValues[i] = normalizedLevel * CGFloat.random(in: 0.7...1.3)
            }
        }
    }
}

struct MessageAnchorKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] = [:]
    
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

struct Chats: View {
    // для состояния загруки даннных юзера
    @State private var isLoadingProfile = false
    @State private var isTransitionInProgress = false
    
    // Глобальные переменные для управления REACTION PICKER
    @State private var activeReactionPickerMessageId: String? = nil
    @State private var reactionPickerFrame: CGRect = .zero
    
    // Состояния для аудио
    @State private var isAudioPreviewPlaying = false
    @State private var audioPreviewPlayer: AVAudioPlayer?
    @State private var audioPlayerObservation: NSKeyValueObservation?
    @State private var currentAudioPreviewId: String?
    
    // Состояния для аудио записи
    @State private var isRecordingAudio = false
    @State private var audioRecorder: AVAudioRecorder?
    @State private var audioRecorder_2: AVAudioRecorder?
    @State private var recordingTime: TimeInterval = 0
    @State private var recordingTimer: Timer?
    @State private var audioLevelTimer: Timer?
    @State private var currentAudioLevel: Float = 0
    @State private var recordedAudioURL: URL?
    @State private var recordedAudioURL_2: URL?
    @State private var recordedAudioDuration: TimeInterval = 0
    
    // Для превью
    @State private var combinedPreviewPhoto: UIImage?
    @State private var combinedPreviewAudioDuration: TimeInterval?
    
    // Цвет для предупреждения о конце записи
    @State private var warningColor: Color = .red
    
    @State private var localAudioFileURL: URL?
    @State private var selectedPhotoForPreview: UIImage? = nil
    
    // Для медиа
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var showPhotoLibraryPermissionAlert = false
    @State private var imagePickerConfiguration = PHPickerConfiguration()
    
    @State private var lastMessageLoadTime: Date = .distantPast
    
    // для видео
    @State private var showVideoRecorder = false
    @State private var recordedVideoURL: URL?
    @State private var videoPreviewThumbnail: UIImage?
    @State private var recordedVideoDuration: TimeInterval = 0
    @State private var videoPreviewId: String?
    @State private var showCameraPermissionAlert = false
    @State private var showMicrophonePermissionAlert = false
    @State private var showVideoRecorderOverlay = false
    
    
    
    
    
    
    @State private var isRefreshing = false
    @State private var isLoadingMore = false
    @State private var hasMoreMessages = true
    @State private var isFirstLoad = true
    
    @State private var notificationToken: NSObjectProtocol?
    @State private var scrollToBottomID: UUID = UUID()
    
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    @State private var textField: String = ""
    @FocusState private var textFieldFocused: Bool
    @State private var messages: [Message] = []
    
    @State private var countryUser: String = ""
    @State private var languageUser: String = ""
    @State private var professionUser: String = ""
    @State private var nameUser: String = ""
    @State private var avatarURLUser: String = ""
    @State private var rating: String = ""
    @State private var nickName: String = ""
    @State private var ratingAllInfo: [String : String] = [:]
    @State private var userID: String = ""
    
    // Локальные сообщения до подтверждения от сервера
    @State private var pendingMessages: [String: Message] = [:]
    @State private var pendingReactions: [String: [String: String]] = [:]
    
    
    
    // Модель для сообщения
    struct Message: Identifiable {
        let id: String
        let text: String
        let senderId: String
        let timestamp: Date
        let isRead: Bool
        var reactions: [String: String]?
        
        let photoURL: String?
        let videoURL: String?
        let voiceURL: String?
        let stickerURL: String?
        
        var hasMedia: Bool {
            return (photoURL != nil && !photoURL!.isEmpty) ||
            (voiceURL != nil && !voiceURL!.isEmpty)
        }
        
        init(id: String, text: String, senderId: String, timestamp: Date,
             isRead: Bool, reactions: [String: String]? = nil,
             photoURL: String? = nil, videoURL: String? = nil,
             voiceURL: String? = nil, stickerURL: String? = nil) {
            self.id = id
            self.text = text
            self.senderId = senderId
            self.timestamp = timestamp
            self.isRead = isRead
            self.reactions = reactions
            self.photoURL = photoURL
            self.videoURL = videoURL
            self.voiceURL = voiceURL
            self.stickerURL = stickerURL
        }
        
        //        init?(document: QueryDocumentSnapshot) {
        //            let data = document.data()
        //            guard let text = data["text"] as? String,
        //                  let senderId = data["senderId"] as? String,
        //                  let timestamp = data["timestamp"] as? Timestamp else {
        //                return nil
        //            }
        //
        //            self.id = document.documentID
        //            self.text = text
        //            self.senderId = senderId
        //            self.timestamp = timestamp.dateValue()
        //            self.isRead = data["read"] as? Bool ?? false
        //            self.reactions = data["reactions"] as? [String: String]
        //
        //            self.photoURL = data["photo_url"] as? String
        //            self.videoURL = data["video_url"] as? String
        //            self.voiceURL = data["voice_url"] as? String
        //            self.stickerURL = data["sticker_url"] as? String
        //        }
        
        init?(fromYandexData data: [String: Any]) {
            guard let id = data["id"] as? String,
                  let text = data["text"] as? String,
                  let senderId = data["senderId"] as? String,
                  let timestampString = data["timestamp"] as? String else {
                print("❌ Не удалось распарсить обязательные поля сообщения")
                return nil
            }
            
            let isRead: Bool
            if let boolValue = data["isRead"] as? Bool {
                isRead = boolValue
            } else if let intValue = data["isRead"] as? Int {
                isRead = intValue == 1
            } else if let stringValue = data["isRead"] as? String {
                isRead = stringValue == "true" || stringValue == "1"
            } else {
                isRead = false
            }
            
            let dateFormatter = ISO8601DateFormatter()
            dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            guard let timestamp = dateFormatter.date(from: timestampString) else {
                print("❌ Не удалось распарсить timestamp: \(timestampString)")
                return nil
            }
            
            self.id = id
            self.text = text
            self.senderId = senderId
            self.timestamp = timestamp
            self.isRead = isRead
            self.reactions = data["reactions"] as? [String: String]
            
            self.photoURL = data["photo_url"] as? String
            self.videoURL = data["video_url"] as? String
            self.voiceURL = data["voice_url"] as? String
            self.stickerURL = data["sticker_url"] as? String
            
            print("✅ Создано сообщение: от \(senderId), фото: \(photoURL?.prefix(20) ?? "нет")")
        }
    }
    
    // Ключ для трекинга позиции сообщения
    struct MessageFramePreferenceKey: PreferenceKey {
        static var defaultValue: CGRect = .zero
        
        static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
            value = nextValue()
        }
    }
    
    
    //MARK: MessageItemView
    struct MessageItemView: View {
        
        
        // аллерты сохр видео
        @State private var showSaveError: Bool = false
        @State private var showSaveSuccessAlert: Bool = false
        
        // для видео
        @State private var isVideoExpanded: Bool = false
        @State private var playerStatusObservation: NSKeyValueObservation? // храню наблюдателя + передача
        @State private var currentItemStatusObservation: NSKeyValueObservation? // ДОБАВЬТЕ ЭТУ
        @State private var playerRateObservation: NSKeyValueObservation?
        // состояние для видео:
        @State private var videoURL: URL?
        @State private var videoDuration: TimeInterval = 0
        @State private var isLoadingVideo = false
        @State private var videoLoadError = false
        @State private var videoThumbnail: UIImage?
        @State private var showFullScreenVideo = false
        @State private var videoPlayer: AVPlayer?
        @State private var isVideoPlaying = false
        
        @State private var showVideoErrorAlert = false
        @State private var videoErrorMessage = ""
     
        @State private var videoPlayerLayer: AVPlayerLayer?
        
        
        
        let message: Message
        @ObservedObject var viewModel: ViewModel
        let onReaction: (String) -> Void
        
        @Binding var activeReactionPickerMessageId: String?
        @Binding var reactionPickerFrame: CGRect
        @State private var messageFrame: CGRect = .zero
        
        @State private var currentUserId: String?
        @State private var showReactions = false
        
        // Для фото
        @State private var photoImage: UIImage?
        @State private var isLoadingPhoto = false
        @State private var photoLoadError = false
        @State private var showFullScreenImage = false
        
        // Для аудио
        @State private var audioURL: URL?
        @State private var audioDuration: TimeInterval = 0
        @State private var isLoadingAudio = false
        @State private var audioLoadError = false
        
        @State private var mediaDownloadObserver: Any?
        
        @State private var photoDisplaySize: CGSize = CGSize(width: UIScreen.main.bounds.width * 0.75, height: UIScreen.main.bounds.width * 0.75)
        @State private var hasCalculatedSize = false
        
        @State private var messageReactions: [String: String] = [:]
        
        private let maxPhotoWidth: CGFloat = UIScreen.main.bounds.width * 0.75
        private let minPhotoWidth: CGFloat = 100
        private let photoCornerRadius: CGFloat = 10
        private let messageCornerRadius: CGFloat = 16
        private let photoBorderWidth: CGFloat = 0.5
        private let photoBorderOpacity: CGFloat = 0.15
        
        private var isTempMessage: Bool {
            message.id.hasPrefix("temp_")
        }
        
        private var hasPhoto: Bool {
            if let photoURL = message.photoURL, !photoURL.isEmpty {
                return true
            }
            return false
        }
        
        private var hasAudio: Bool {
            message.voiceURL != nil
        }
        
        private var hasCustomText: Bool {
            let text = message.text
            return !text.isEmpty && text != "📷 Фото" && text != "📷 фото" && text != "🎤 Аудио"
        }
        
        private var hasOnlyAudio: Bool {
            hasAudio && !hasPhoto && !hasCustomText
        }
        
        private var hasOnlyPhoto: Bool {
            hasPhoto && !hasAudio && !hasCustomText
        }
        
        private var hasPhotoAndAudio: Bool {
            hasPhoto && hasAudio && !hasCustomText
        }
        
        private var hasAllThree: Bool {
            hasPhoto && hasAudio && hasCustomText
        }
        
        private var photoCorners: UIRectCorner {
            if hasCustomText || hasAudio {
                return [.topLeft, .topRight]
            } else {
                return .allCorners
            }
        }
        
        private var audioCorners: UIRectCorner {
            if hasCustomText {
                return [.bottomLeft, .bottomRight]
            } else if hasPhoto {
                return [.bottomLeft, .bottomRight]
            } else {
                return .allCorners
            }
        }
        
        private var fixedPhotoHeight: CGFloat {
            if hasCalculatedSize {
                return photoDisplaySize.height
            }
            return maxPhotoWidth * 0.75
        }
        
        private var fixedPhotoWidth: CGFloat {
            if hasCalculatedSize {
                return photoDisplaySize.width
            }
            return maxPhotoWidth * 0.75
        }
        
        private var currentUserReaction: String? {
            guard let userId = currentUserId else { return nil }
            return messageReactions[userId]
        }
        
        
        // видео
        private var hasVideo: Bool {
            if let videoURL = message.videoURL, !videoURL.isEmpty {
                return true
            }
            return false
        }

        private var hasVideoAndPhoto: Bool {
            hasVideo && hasPhoto
        }
 
        //
        private var hasOnlyVideo: Bool {
            hasVideo && !hasPhoto && !hasAudio && !hasCustomVideoText
        }

        private var hasVideoAndText: Bool {
            hasVideo && hasCustomVideoText
        }

        private var hasCustomVideoText: Bool {
            let text = message.text
            return !text.isEmpty && text != "📹 Видео" && text != "📹 видео"
        }

        //
        
        var body: some View {
            let isCurrentUser = message.senderId == viewModel.myidProffile
            
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
                
                // cтатус реакции
                messageStatusView(isCurrentUser: isCurrentUser).offset(y: 3 )
                
                ZStack(alignment: .bottom) {
                    
                    mainContentView(isCurrentUser: isCurrentUser)
                        .contentShape(Rectangle())
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onAppear {
                                        messageFrame = geometry.frame(in: .global)
                                    }
                                    .onChange(of: geometry.frame(in: .global)) {  newFrame in
                                        let distance = hypot(
                                            newFrame.origin.x - messageFrame.origin.x,
                                            newFrame.origin.y - messageFrame.origin.y
                                        )
                                        if distance > 1 {
                                            messageFrame = newFrame
                                        }
                                    }
                            }
                        )
                        .onPreferenceChange(MessageFramePreferenceKey.self) { frame in
                            messageFrame = frame
                        }
                        .onTapGesture(count: 1) {
                            print("какой-то тап!!! 😎") // нужно пикер зарывть епта
                        }
                }
                
                // отображение реакции
                ZStack(alignment: .bottomLeading  ){
                    if !messageReactions.isEmpty {
                        reactionsOverlayView(isCurrentUser: isCurrentUser)
                        
                            .transition(.scale.combined(with: .opacity))
                    }
                } .offset(y: -15)
                
                //пикер реакцмй
                if activeReactionPickerMessageId == message.id {
                    VStack {
                        Spacer()
                            .frame(height: 1)
                        
                        ReactionPickerView(
                            onReactionSelected: { reaction in
                                onReaction(reaction)
                                activeReactionPickerMessageId = nil
                            },
                            onTextReactionSelected: { textReaction in
                                onReaction(textReaction)
                                activeReactionPickerMessageId = nil
                            },
                            onDismiss: {
                                activeReactionPickerMessageId = nil
                                viewModel.scrollOffsetReactions = 0
                            },
                            currentReaction: currentUserReaction,
                            isPresented: $showReactions,
                            // 🔥 ДОБАВЛЯЕМ НОВЫЕ ПАРАМЕТРЫ
                            message: message,
                            onSaveVideo: {
                                // Вызываем функцию сохранения видео
                                saveVideoFromMessage(message: message)
                            }
                        )
                        .transition(.scale.combined(with: .opacity))
                    }
                    .zIndex(100)
                }
                
                
            }
            .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
            .padding(.horizontal)
            .padding(.vertical, 0)
            
            
            //  АЛЕРТЫ
            .alert("Успешно!", isPresented: $showSaveSuccessAlert) {
                Button("OK", role: .cancel) {
                    showSaveError = false
                    showSaveSuccessAlert = false
                }
            } message: {
                Text("Видео успешно сохранено в галерею 📱")
            }
            
            
            
            .alert("Ошибка сохранения", isPresented: $showSaveError) {
                Button("OK", role: .cancel) {
                    showSaveError = false
                    showSaveSuccessAlert = false
                }
            } message: {
                Text("")
            }
            
            
            
            .sheet(isPresented: $showFullScreenImage) {
                if let photoImage = photoImage {
                    FullscreenImageView(image: photoImage, isPresented: $showFullScreenImage)
                }
            }
            
            // для видео
            .sheet(isPresented: $showFullScreenVideo) {
                if let videoURL = videoURL {
                    FullscreenVideoView(
                        videoURL: videoURL,
                        isPlaying: $isVideoPlaying,
                        player: $videoPlayer,
                        isPresented: $showFullScreenVideo
                    )
                }
            }
            
            .onAppear {
               
                setupVideoCollapseObserver()
            }
            
            
            .onChange(of: activeReactionPickerMessageId) {  newValue in
                showReactions = (newValue == message.id)
            }
            .onAppear {
                // currentUserId = Auth.auth().currentUser?.uid
                currentUserId = viewModel.myidProffile
                setupMediaDownloadObserver()
                
                messageReactions = message.reactions ?? [:]
                
                if !isTempMessage {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        checkCacheForAllMedia()
                    }
                }
            }
            .onChange(of: message.reactions) {  newValue in
                messageReactions = newValue ?? [:]
            }
            .onDisappear {
                if let observer = mediaDownloadObserver {
                    NotificationCenter.default.removeObserver(observer)
                }
                
                NotificationCenter.default.removeObserver(
                       self,
                       name: Notification.Name("TapOnScrollViewToCollapseVideo"),
                       object: nil
                   )
                
                
            }
        }
        
        // главный!
        private func mainContentView(isCurrentUser: Bool) -> some View {
            Group {
                   if hasOnlyVideo {
                       videoMessageView(isCurrentUser: isCurrentUser, showText: false)
                   } else if hasVideoAndText {
                       videoAndTextMessageView(isCurrentUser: isCurrentUser)
                   } else if hasVideoAndPhoto {
                       // Существующая логика
                       videoMessageView(isCurrentUser: isCurrentUser, showText: false)
                   } else if hasOnlyAudio {
                       audioMessageView(isCurrentUser: isCurrentUser)
                   } else if hasOnlyPhoto {
                       photoMessageView(isCurrentUser: isCurrentUser, showText: false)
                   } else if hasPhotoAndAudio {
                       photoAndAudioMessageView(isCurrentUser: isCurrentUser, showText: false)
                   } else if hasAllThree {
                       allThreeMessageView(isCurrentUser: isCurrentUser)
                   } else if hasAudio && hasCustomText {
                       audioAndTextMessageView(isCurrentUser: isCurrentUser)
                   } else if hasPhoto && hasCustomText {
                       photoMessageView(isCurrentUser: isCurrentUser, showText: true)
                   } else {
                       textMessageView(isCurrentUser: isCurrentUser)
                   }
               }
        
            
            .onLongPressGesture(minimumDuration: 0.25) {
                print("показать пикер!!!!!")
                print("все смс \(viewModel.preloadedMessages.count)")
                
                showReactions = true
                activeReactionPickerMessageId = message.id
                reactionPickerFrame = messageFrame
                
                print("activeReactionPickerMessageId = \(String(describing: activeReactionPickerMessageId))")
                print(" reactionPickerFrame = \(reactionPickerFrame)")
                
                // добавление отступов в скролл (скрол - помним - перевернут)
                for (chatId, messages) in viewModel.preloadedMessages {
                    if let index = messages.firstIndex(where: { $0.id == message.id }) {
                        
                        let isLastMessage = (index == messages.count - 1)
                        let isSecondLastMessage = (index == messages.count - 2)
                        
                        print("Найдено в чате: \(chatId)")
                        print("Индекс: \(index), Всего сообщений: \(messages.count)")
                        let endIndex = messages.count - index
                        
                        // 🔥 РАССЧИТЫВАЕМ ВЫСОТУ СООБЩЕНИЙ ДО ЭТОГО
                        var totalHeight: CGFloat = 0
                        
                        // Считаем высоту сообщений от текущего до конца (которые выше в перевернутом скролле)
                        for i in index..<min(index + 3, messages.count) { // Берем следующие 3 сообщений
                            let msg = messages[i]
                            
                            // Базовая высота текстового сообщения
                            var messageHeight: CGFloat = 20
                            
                            // Если есть фото - увеличиваем высоту
                            if msg.photoURL != nil && !msg.photoURL!.isEmpty {
                                messageHeight = 100
                            }
                            
                            // Если есть видео - увеличиваем высоту (добавлено)
                            if msg.videoURL != nil && !msg.videoURL!.isEmpty {
                                messageHeight = 100 // Видео обычно больше фото
                            }
                            
                            // Если есть аудио - немного увеличиваем
                            if msg.voiceURL != nil && !msg.voiceURL!.isEmpty {
                                messageHeight = max(messageHeight, 40)
                            }
                            
                            // Если есть и фото и аудио
                            if msg.photoURL != nil && msg.voiceURL != nil {
                                messageHeight = 150
                            }
                            
                            // Если есть и видео и текст (добавлено)
                            if msg.videoURL != nil && msg.text != nil {
                                messageHeight = 110
                            }
                            
                            totalHeight += messageHeight
                            
                            print("  Сообщение \(i): фото=\(msg.photoURL != nil), видео=\(msg.videoURL != nil), аудио=\(msg.voiceURL != nil), высота=\(messageHeight)")
                        }
                        
                        // 🔥 ДИНАМИЧЕСКИЙ РАСЧЕТ ОТСТУПА
                        let _: CGFloat = 10
                        var calculatedOffset: CGFloat = 0
                        
                        if endIndex == 2 {
                            // Последнее/предпоследнее - минимальный отступ
                            calculatedOffset = min(totalHeight * 0.7, 300)
                            print("🔽 Последние сообщения: высота=\(totalHeight), отступ=\(calculatedOffset)")
                        }
                        else if endIndex == 1 {
                            calculatedOffset = 300
                            print("📏 1-е с конца: высота=\(totalHeight), отступ=\(calculatedOffset)")
                        }
                        else if endIndex == 3 {
                            calculatedOffset = min(totalHeight * 0.8, 220)
                            print("📏 3-е с конца: высота=\(totalHeight), отступ=\(calculatedOffset)")
                        }
                        else if endIndex == 4 {
                            calculatedOffset = min(totalHeight * 0.9, 160)
                            print("📏 4-е с конца: высота=\(totalHeight), отступ=\(calculatedOffset)")
                        }
                        
                        // 🔥 ПРОВЕРКА НАЛИЧИЯ ВИДЕО В НАЖАТОМ СООБЩЕНИИ
                        let hasVideo = message.videoURL != nil && !message.videoURL!.isEmpty
                        let hasPhoto = message.photoURL != nil && !message.photoURL!.isEmpty
                        
                        if hasVideo {
                            // Если в нажатом сообщении есть видео - увеличиваем отступ на 180
                            calculatedOffset += 120
                            print("📹 В нажатом сообщении ЕСТЬ ВИДЕО! +180 к отступу")
                        }
                        else if hasPhoto {
                            // Если в нажатом сообщении есть фото - увеличиваем отступ на 100
                            calculatedOffset += 100
                            print("📸 В нажатом сообщении ЕСТЬ ФОТО! +100 к отступу")
                        }
                        
                        // 🔥 УЧИТЫВАЕМ ВЫСОТУ ЭКРАНА
                        let screenHeight = UIScreen.main.bounds.height
                        calculatedOffset = min(calculatedOffset, screenHeight * 0.7) // Не больше 70% экрана
                        
                        // 🔥 ПРИМЕНЯЕМ ОТСТУП
                        viewModel.scrollOffsetReactions = max(10, calculatedOffset) // Минимум 10
                        print("🎯 Установлен отступ: \(viewModel.scrollOffsetReactions)")
                        
                        if isLastMessage || isSecondLastMessage {
                            print("✅ Сообщение последнее или предпоследнее!")
                            break
                        }
                    }
                }
            }
        }
        
        // видео сохр
        private func saveVideoFromMessage(message: Message) {
            guard let videoURLString = message.videoURL,
                  !videoURLString.isEmpty else {
                return
            }
            
            print("💾 Начинаю сохранение видео: \(message.id)")
            
            // Проверяем кэш
            if let cachedVideoURL = MediaCacheManager.shared.getVideo(for: message.id, mediaURL: videoURLString) {
                saveToGallery(videoURL: cachedVideoURL)
            } else {
                // Загружаем видео
                guard let userId = extractUserId(from: videoURLString),
                      let videoUUID = extractVideoUUID(from: videoURLString) else {
                    return
                }
                
                let storage = ObjectStorageYandex()
                
                storage.downloadVideo(videoUUID: videoUUID, userId: userId) { result in
                    DispatchQueue.main.async {
                        switch result {
                        case .success(let url):
                            // Сохраняем в кэш
                            let asset = AVAsset(url: url)
                            let duration = CMTimeGetSeconds(asset.duration)
                            let thumbnail = self.generateVideoThumbnail(from: url)
                            
                            MediaCacheManager.shared.saveVideo(
                                url,
                                messageId: message.id,
                                mediaURL: videoURLString,
                                duration: duration,
                                thumbnail: thumbnail
                            )
                            
                            // Сохраняем в галерею
                            self.saveToGallery(videoURL: url)
                            
                        case .failure(let error):
                            print("❌ Ошибка загрузки видео для сохранения: \(error)")
                        }
                    }
                }
            }
        }

        private func saveToGallery(videoURL: URL) {
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                switch status {
                case .authorized, .limited:
                    PHPhotoLibrary.shared().performChanges({
                        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoURL)
                    }) { success, error in
                        DispatchQueue.main.async {
                            if success {
                                print("✅ Видео успешно сохранено в галерею")
                                // Можно показать уведомление об успехе
                                showSaveError = false
                                showSaveSuccessAlert = true
                            } else {
                                print("❌ Ошибка сохранения в галерею: \(error?.localizedDescription ?? "неизвестно")")
                                showSaveError = true
                                showSaveSuccessAlert  = false
                            }
                        }
                    }
                    
                case .denied, .restricted:
                    print("❌ Нет доступа к фото")
                    // Можно показать алерт с предложением открыть настройки
                    
                case .notDetermined:
                    print("❌ Необходимо разрешение")
                    
                @unknown default:
                    break
                }
            }
        }
        // Добавляем метод для видео сообщения:
        // Обновляем videoAndTextMessageView
        private func videoAndTextMessageView(isCurrentUser: Bool) -> some View {
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 8) {
                // Круг с видео
                ZStack {
                    videoContentView()
                        .frame(width: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180,
                               height: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180)
                        .clipShape(Circle())
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isVideoExpanded.toggle()
                            }
                            if !isVideoExpanded {
                                playVideoInChat()
                            }
                        }
                    
                    // Тень под кружком (на 2 поинта больше)
                    if hasVideoAndText {
                        Circle()
                            .fill(Color.black.opacity(0.1))
                            .frame(width: 184, height: 184)
                            .offset(y: 2)
                    }
                }
                
                // Текст сообщения
                Text(message.text)
                    .font(.system(size: 16))
                    .foregroundColor(isCurrentUser ? .white : .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: 180, alignment: .leading)
                    .background(
                        isCurrentUser ?
                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                            Color.gray.opacity(0.2)
                    )
                    .cornerRadius(12)
            }
            .background(Color.clear)
            .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
            .padding(.horizontal, isVideoExpanded ? 20 : 16)
        }

        
        private func setupVideoCollapseObserver() {
            NotificationCenter.default.addObserver(
                forName: Notification.Name("TapOnScrollViewToCollapseVideo"),
                object: nil,
                queue: .main
            ) { _ in
                if self.isVideoExpanded {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        self.isVideoExpanded = false
                        self.stopVideoPlayback()
                    }
                }
            }
        }
        
        
      
        
        
        // Обновляем videoMessageView
        private func videoMessageView(isCurrentUser: Bool, showText: Bool) -> some View {
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 0) {
                ZStack {
                    // Фон кружка (только для видео+текст)
                    if hasVideoAndText && hasCustomVideoText {
                        Circle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: 184, height: 184) // На 4 поинта больше
                    }
                    
                    // Основной кружок с видео
                    videoContentView()
                        .frame(width: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180,
                               height: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180)
                        .clipShape(Circle())
                        .overlay(
                            Group {
                                if hasOnlyVideo {
                                    // Обводка для видео без текста
                                    Circle()
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                } else if hasVideoAndText && !hasCustomVideoText {
                                    // Обводка для видео с только техническим текстом
                                    Circle()
                                        .stroke(
                                            viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop,
                                            lineWidth: 2
                                        )
                                }
                            }
                        )
                        .onTapGesture {
                            // Воспроизведение видео при нажатии на play кнопку внутри кружка
                            // (не здесь - в отдельной кнопке)
                        }
                }
                
                // Текст сообщения (если есть пользовательский текст)
                if showText && hasCustomVideoText {
                    Text(message.text)
                        .font(.system(size: 16))
                        .foregroundColor(isCurrentUser ? .white : .primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: 180, alignment: .leading)
                        .background(
                            isCurrentUser ?
                            viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                                Color.gray.opacity(0.2)
                        )
                        .cornerRadius(12)
                        .padding(.top, 8)
                }
            }
            .background(Color.clear)
            .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
            .padding(.horizontal, isVideoExpanded ? 20 : 16)
            .onTapGesture {
                // Сворачивание кружка при нажатии на пустое место
                if isVideoExpanded {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isVideoExpanded = false
                        stopVideoPlayback()
                    }
                }
            }
        }


        
        // Новая функция для воспроизведения видео прямо в чате
     
        // Новая функция для воспроизведения видео прямо в чате
        private func playVideoInChat() {
            guard let videoURL = videoURL else { return }
            
            if isVideoPlaying {
                videoPlayer?.pause()
                isVideoPlaying = false
            } else {
                if videoPlayer == nil {
                    videoPlayer = AVPlayer(url: videoURL)
                    
                    // Настраиваем наблюдатель за окончанием воспроизведения
                    NotificationCenter.default.addObserver(
                        forName: .AVPlayerItemDidPlayToEndTime,
                        object: videoPlayer?.currentItem,
                        queue: .main
                    ) { _ in
                        self.isVideoPlaying = false
                        self.videoPlayer?.seek(to: .zero)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            self.isVideoExpanded = false
                        }
                    }
                }
                
                videoPlayer?.play()
                isVideoPlaying = true
            }
        }


               
        // Обновляем videoContentView с плеером внутри круга
        // В videoContentView() MessageItemView:
        private func videoContentView() -> some View {
            Group {
                if videoLoadError || showVideoErrorAlert {
                    videoErrorView()
                }
                else if isTempMessage {
                    videoPlaceholderView(isLoading: true)
                }
                else if let videoThumbnail = videoThumbnail {
                    ZStack {
                        Image(uiImage: videoThumbnail)
                            .resizable()
                            .scaledToFill()
                    //        .scaleEffect(x: -1, y: 1) // Горизонтальное зеркалирование
                            .frame(
                                width: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180,
                                height: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180
                            )
                            .clipped()
                    }
                    .frame(
                        width: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180,
                        height: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180
                    )
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .fill(Color.black.opacity(isVideoPlaying ? 0 : 0.3))
                    )
                    .overlay(
                        Group {
                            if isVideoPlaying, let player = videoPlayer {
                                CircleVideoPlayerView(player: player)
                                    .frame(
                                        width: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180,
                                        height: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180
                                    )
                              //      .scaleEffect(x: -1, y: 1) // ← ГОРИЗОНТАЛЬНОЕ ЗЕРКАЛИРОВАНИЕ
                                    .clipShape(Circle())
                                    .onTapGesture {
                                        toggleVideoPlayback() // Тап по видео останавливает
                                    }
                            }
                        }
                    )
                    .overlay(
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                
                                if !isVideoPlaying {
                                    Button(action: {
                                        toggleVideoPlayback() // Тап по кнопке запускает
                                    }) {
                                        Image(systemName: "play.circle.fill")
                                            .font(.system(size: isVideoExpanded ? 60 : 40))
                                            .foregroundColor(.white)
                                            .shadow(radius: 5)
                                            .padding(isVideoExpanded ? 20 : 10)
                                    }
                                }
                                
                                Spacer()
                            }
                            Spacer()
                        }
                    )
                    .overlay(
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                if !isVideoPlaying && videoDuration > 0 {
                                    Text(formatVideoDuration(videoDuration))
                                        .font(.caption2)
                                        .foregroundColor(.white)
                                        .padding(5)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(5)
                                        .padding(8)
                                }
                            }
                        }
                    )
                    // ОДИН обработчик тапа на весь кружок
                    .onTapGesture {
                        toggleVideoPlayback()
                    }
                }
                else if isLoadingVideo {
                    videoPlaceholderView(isLoading: true)
                }
                else {
                    videoPlaceholderView(isLoading: false)
                        .onAppear {
                            loadVideo()
                        }
                }
            }
        }

        
        
        
        
        

        // CircleVideoPlayerView - ИСПРАВЛЕННАЯ ВЕРСИЯ с центрированием
        // В MessageItemView заменяем CircleVideoPlayerView:
        struct CircleVideoPlayerView: UIViewRepresentable {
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

        // Отдельный UIView для лучшего контроля с центрированием
        class VideoPlayerUIView: UIView {
            var playerLayer: AVPlayerLayer?
            var player: AVPlayer?
            
            override init(frame: CGRect) {
                super.init(frame: frame)
                self.backgroundColor = .black  // Черный фон для полосок
                self.clipsToBounds = true
            }
            
            required init?(coder: NSCoder) {
                fatalError("init(coder:) has not been implemented")
            }
            
            func setupPlayer(_ player: AVPlayer) {
                print("🎬 setupPlayer: показываем видео в оригинальном размере")
                
                // Удаляем старый слой
                playerLayer?.removeFromSuperlayer()
                
                // Создаем новый слой
                let newPlayerLayer = AVPlayerLayer(player: player)
                
                // ВАЖНО: .resizeAspect сохраняет оригинальные пропорции
                newPlayerLayer.videoGravity = .resizeAspect  // ← сохраняет пропорции, добавляет черные полосы
                newPlayerLayer.contentsGravity = .center      // ← центрирует
                
                newPlayerLayer.frame = self.bounds
                
                // НЕ ДОБАВЛЯЕМ МАСКУ - видим прямоугольник
                // Если хотите видеть круг - раскомментируйте:
                
                let maskLayer = CAShapeLayer()
                maskLayer.frame = self.bounds
                
                let circlePath = UIBezierPath(
                    ovalIn: CGRect(x: 0, y: 0,
                                  width: self.bounds.width,
                                  height: self.bounds.height)
                )
                maskLayer.path = circlePath.cgPath
                newPlayerLayer.mask = maskLayer
                
                
                self.layer.addSublayer(newPlayerLayer)
                self.playerLayer = newPlayerLayer
                self.player = player
                
                print("🎬 videoGravity = \(newPlayerLayer.videoGravity.rawValue)")
                print("🎬 layer.frame = \(newPlayerLayer.frame)")
            }
            
            override func layoutSubviews() {
                super.layoutSubviews()
                
                print("🎬 layoutSubviews: bounds = \(self.bounds)")
                
                // Обновляем frame
                playerLayer?.frame = self.bounds
                
                // Убеждаемся в настройках
                playerLayer?.videoGravity = .resizeAspect
                playerLayer?.contentsGravity = .center
                
                print("🎬 playerLayer?.frame = \(playerLayer?.frame ?? .zero)")
            }
        }
        
        // новый универсальный
      
        
        
        
        // Новая функция для переключения воспроизведения
        private func toggleVideoPlayback() {
            if isVideoPlaying {
                // Останавливаем воспроизведение
                stopVideoPlayback()
                
                // Сворачиваем кружок
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isVideoExpanded = false
                }
            } else {
                // Начинаем воспроизведение
                startVideoPlayback()
                
                // Разворачиваем кружок
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isVideoExpanded = true
                }
            }
        }

        private func startVideoPlayback() {
            print("🎬 =========== START VIDEO PLAYBACK ===========")
            
            guard let videoURL = videoURL else {
                print("❌ videoURL = nil")
                return
            }
            
            print("✅ videoURL: \(videoURL.lastPathComponent)")
            
            // Проверяем валидность видео файла
            let asset = AVAsset(url: videoURL)
            print("🎬 Проверяем ассет...")
            
            // Проверяем playable
            asset.loadValuesAsynchronously(forKeys: ["playable"]) {
                var error: NSError?
                let status = asset.statusOfValue(forKey: "playable", error: &error)
                
                DispatchQueue.main.async {
                    print("🎬 Статус playable: \(status.rawValue)")
                    
                    if status == .loaded {
                        print("✅ Ассет playable")
                        
                        // Проверяем видео дорожки
                        let videoTracks = asset.tracks(withMediaType: .video)
                        let audioTracks = asset.tracks(withMediaType: .audio)
                        
                        print("🎬 Видео дорожек: \(videoTracks.count)")
                        print("🎬 Аудио дорожек: \(audioTracks.count)")
                        
                        if videoTracks.isEmpty {
                            print("❌ Нет видео дорожек!")
                            return
                        }
                        
                        // Теперь создаем плеер
                        self.createAndPlayPlayer(with: videoURL)
                        
                    } else if let error = error {
                        print("❌ Ошибка загрузки ассета: \(error)")
                    }
                }
            }
        }
        
        
        
        private func createAndPlayPlayer(with url: URL) {
            print("🎬 Создаем AVPlayer")
            
            stopVideoPlayback()
            
            videoPlayer = AVPlayer(url: url)
            
            guard let player = videoPlayer else {
                print("❌ Не удалось создать AVPlayer")
                return
            }
            
            print("✅ AVPlayer создан")
            
            // Увеличиваем кружок
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isVideoExpanded = true
            }
            
            // Наблюдаем за currentItem
            playerStatusObservation = player.observe(\.currentItem?.status, options: [.new]) { player, _ in
                if let status = player.currentItem?.status {
                    print("🎬 currentItem.status: \(status.rawValue)")
                    
                    if status == .readyToPlay {
                        print("✅ currentItem readyToPlay!")
                        
                        // Проверяем длительность
                        let duration = player.currentItem?.duration.seconds ?? 0
                        print("🎬 Длительность: \(duration) сек")
                        
                        if !self.isVideoPlaying {
                            print("🎬 Запускаем воспроизведение")
                            player.play()
                            self.isVideoPlaying = true
                        }
                    }
                }
            }
            
            // Прямое воспроизведение через 0.2 сек
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                print("🎬 Прямой запуск воспроизведения")
                player.play()
                self.isVideoPlaying = true
            }
        }
        
        

        private func stopVideoPlayback() {
            print("🎬 =========== STOP VIDEO PLAYBACK ===========")
            print("🎬 videoPlayer существует: \(videoPlayer != nil)")
            print("🎬 isVideoPlaying: \(isVideoPlaying)")
            
            // Освобождаем observation
            playerStatusObservation?.invalidate()
            playerStatusObservation = nil
            
            currentItemStatusObservation?.invalidate()
            currentItemStatusObservation = nil
            
            if let player = videoPlayer {
                print("🎬 Статус плеера перед остановкой: \(player.status.rawValue)")
                print("🎬 Скорость воспроизведения: \(player.rate)")
                player.pause()
                player.seek(to: .zero)
            }
            
            videoPlayer = nil
            isVideoPlaying = false
            
            print("🎬 =========== VIDEO STOPPED ===========")
        }

        private func getFileSize(url: URL) -> Int64? { /// удалить ли сер ?
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                return attributes[.size] as? Int64
            } catch {
                print("⚠️ Не удалось получить размер файла: \(error)")
                return nil
            }
        }
        
        private func compactVideoView() -> some View {
            Group {
                if isTempMessage {
                    videoPlaceholderView(isLoading: true)
                } else if let videoThumbnail = videoThumbnail {
                    Image(uiImage: videoThumbnail)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 180, height: 180)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .fill(Color.black.opacity(0.3))
                        )
                        .overlay(
                            // Кнопка play поверх превью
                            Button(action: playVideoInChat) {
                                Image(systemName: isVideoPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white)
                                    .shadow(radius: 5)
                            }
                        )
                        .overlay(
                            // Длительность в углу
                            VStack {
                                Spacer()
                                HStack {
                                    Spacer()
                                    Text(formatVideoDuration(videoDuration))
                                        .font(.caption2)
                                        .foregroundColor(.white)
                                        .padding(5)
                                        .background(Color.black.opacity(0.6))
                                        .cornerRadius(5)
                                        .padding(8)
                                }
                            }
                        )
                } else if isLoadingVideo {
                    videoPlaceholderView(isLoading: true)
                } else if videoLoadError {
                    videoErrorView()
                } else {
                    videoPlaceholderView(isLoading: false)
                        .onAppear {
                            loadVideo()
                        }
                }
            }
        }
        
        
        private func expandedVideoView() -> some View {
            ZStack {
                if let videoThumbnail = videoThumbnail {
                    Image(uiImage: videoThumbnail)
                        .resizable()
                        .scaledToFill()
                        .frame(width: UIScreen.main.bounds.width - 40,
                               height: UIScreen.main.bounds.width - 40)
                        .clipShape(Circle())
                        .overlay(
                            // Встроенный видеоплеер
                            VideoPlayer(player: videoPlayer)
                                .frame(width: UIScreen.main.bounds.width - 40,
                                       height: UIScreen.main.bounds.width - 40)
                                .clipShape(Circle())
                                .disabled(false)
                        )
                        .overlay(
                            // Элементы управления поверх видео
                            VStack {
                                Spacer()
                                HStack {
                                    // Кнопка закрытия
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            isVideoExpanded = false
                                        }
                                        videoPlayer?.pause()
                                        isVideoPlaying = false
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 30))
                                            .foregroundColor(.white)
                                            .padding()
                                    }
                                    
                                    Spacer()
                                    
                                    // Кнопка play/pause
                                    Button(action: playVideoInChat) {
                                        Image(systemName: isVideoPlaying ? "pause.circle.fill" : "play.circle.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(.white)
                                            .shadow(radius: 5)
                                    }
                                }
                                .padding()
                            }
                        )
                }
            }
        }

                     
        private func videoThumbnailView(image: UIImage) -> some View {
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: fixedPhotoWidth, height: fixedPhotoHeight)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .fill(Color.black.opacity(0.3))
                    )
                
                // Кнопка play поверх превью
                Button(action: playVideo) {
                    Image(systemName: isVideoPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                        .shadow(radius: 5)
                }
                
                // Длительность в углу
                if videoDuration > 0 {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Text(formatVideoDuration(videoDuration))
                                .font(.caption2)
                                .foregroundColor(.white)
                                .padding(5)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(5)
                                .padding(8)
                        }
                    }
                }
            }
        }
        
        private func videoPlaceholderView(isLoading: Bool) -> some View {
            Circle()
                .fill(Color.gray.opacity(0.2))
                .overlay(
                    VStack(spacing: 12) {
                        if isLoading {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Загрузка видео...")
                                .font(.caption)
                                .foregroundColor(.gray)
                        } else {
                            Image(systemName: "video.fill")
                                .font(.title)
                                .foregroundColor(.gray)
                            Text("Видео")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                )
        }
        
        private func videoErrorView() -> some View {
            Circle()
                .fill(Color.red.opacity(0.1))
                .frame(
                    width: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180,
                    height: isVideoExpanded ? (UIScreen.main.bounds.width - 40) : 180
                )
                .clipShape(Circle())
                .overlay(
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: isVideoExpanded ? 40 : 24))
                            .foregroundColor(.red)
                        
                        Text(videoErrorMessage.isEmpty ? "Ошибка видео" : videoErrorMessage)
                            .font(.system(size: isVideoExpanded ? 14 : 12))
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Повторить") {
                            videoLoadError = false
                            showVideoErrorAlert = false
                            videoErrorMessage = ""
                            loadVideo()
                        }
                        .font(.system(size: isVideoExpanded ? 14 : 12))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .padding()
                )
                .overlay(
                    Circle()
                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                )
        }
        
        private func loadVideo() {
            guard let videoURLString = message.videoURL, !videoURLString.isEmpty else { return }
            
            if isLoadingVideo { return }
            
            print("🚀 Начинаем загрузку видео: \(message.id)")
            
            // Сначала проверяем кэш
            if let cachedVideoURL = MediaCacheManager.shared.getVideo(for: message.id, mediaURL: videoURLString),
               let duration = MediaCacheManager.shared.getVideoDuration(for: message.id),
               let thumbnail = MediaCacheManager.shared.getVideoThumbnail(for: message.id) {
                
                DispatchQueue.main.async {
                    self.videoURL = cachedVideoURL
                    self.videoDuration = duration
                    self.videoThumbnail = thumbnail
                    self.isLoadingVideo = false
                    self.videoLoadError = false
                    self.showVideoErrorAlert = false
                }
                return
            }
            
            DispatchQueue.main.async {
                self.isLoadingVideo = true
                self.videoLoadError = false
                self.showVideoErrorAlert = false
            }
            
            // Загружаем с сервера
            guard let userId = extractUserId(from: videoURLString),
                  let videoUUID = extractVideoUUID(from: videoURLString) else {
                print("❌ Не могу извлечь данные из видео URL")
                DispatchQueue.main.async {
                    self.videoLoadError = true
                    self.videoErrorMessage = "Некорректная ссылка на видео"
                    self.isLoadingVideo = false
                }
                return
            }
            
            let storage = ObjectStorageYandex()
            
            storage.downloadVideo(videoUUID: videoUUID, userId: userId) { result in
                DispatchQueue.main.async {
                    self.isLoadingVideo = false
                    
                    switch result {
                    case .success(let url):
                        print("✅ Видео загружено: \(self.message.id)")
                        
                        // Получаем длительность
                        let asset = AVAsset(url: url)
                        let duration = CMTimeGetSeconds(asset.duration)
                        
                        // Генерируем превью
                        let thumbnail = self.generateVideoThumbnail(from: url)
                        
                        // Сохраняем в кэш
                        MediaCacheManager.shared.saveVideo(
                            url,
                            messageId: self.message.id,
                            mediaURL: videoURLString,
                            duration: duration,
                            thumbnail: thumbnail
                        )
                        
                        self.videoURL = url
                        self.videoDuration = duration
                        self.videoThumbnail = thumbnail
                        self.videoLoadError = false
                        self.showVideoErrorAlert = false
                        
                    case .failure(let error):
                        print("❌ Ошибка загрузки видео: \(error.localizedDescription)")
                        self.videoLoadError = true
                        self.videoErrorMessage = error.localizedDescription
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            if self.videoURL == nil {
                                print("🔄 Повторная попытка загрузки видео: \(self.message.id)")
                                self.loadVideo()
                            }
                        }
                    }
                }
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
        
        private func generateVideoThumbnail(from url: URL) -> UIImage? {
            let asset = AVAsset(url: url)
            let imageGenerator = AVAssetImageGenerator(asset: asset)
            imageGenerator.appliesPreferredTrackTransform = true
            
            let time = CMTime(seconds: 0.5, preferredTimescale: 600)
            
            do {
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                return UIImage(cgImage: cgImage)
            } catch {
                print("❌ Ошибка генерации превью видео: \(error)")
                return nil
            }
        }
        
        private func playVideo() {
            guard let videoURL = videoURL else { return }
            
            if isVideoPlaying {
                videoPlayer?.pause()
                isVideoPlaying = false
            } else {
                if videoPlayer == nil {
                    videoPlayer = AVPlayer(url: videoURL)
                    
                    NotificationCenter.default.addObserver(
                        forName: .AVPlayerItemDidPlayToEndTime,
                        object: videoPlayer?.currentItem,
                        queue: .main
                    ) { _ in
                        self.isVideoPlaying = false
                        self.videoPlayer?.seek(to: .zero)
                    }
                }
                
                videoPlayer?.play()
                isVideoPlaying = true
                showFullScreenVideo = true
            }
        }
        
        private func formatVideoDuration(_ duration: TimeInterval) -> String {
            let minutes = Int(duration) / 60
            let seconds = Int(duration) % 60
            return String(format: "%d:%02d", minutes, seconds)
        }
        
        
        // выше видео
        
        
        private func audioMessageView(isCurrentUser: Bool) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                if isLoadingAudio {
                    audioLoadingView()
                } else if audioLoadError {
                    audioErrorView()
                } else if let audioURL = audioURL, audioDuration > 0 {
                    AudioPlayerView(audioURL: audioURL, duration: audioDuration)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                } else {
                    audioPlaceholderView()
                }
            }
            .background(
                isCurrentUser ?
                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                    Color.gray.opacity(0.2)
            )
            .frame(width: UIScreen.main.bounds.width * 0.7)
            .cornerRadius(messageCornerRadius)
        }
        
        private func photoMessageView(isCurrentUser: Bool, showText: Bool) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                photoContentView()
                    .frame(width: fixedPhotoWidth, height: fixedPhotoHeight)
                    .clipShape(RoundedCorner(radius: showText ? photoCornerRadius : 0, corners: showText ? [.topLeft, .topRight] : .allCorners))
                
                if showText && hasCustomText {
                    Text(message.text)
                        .font(.system(size: 18))
                        .foregroundColor(isCurrentUser ? .white : .primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: fixedPhotoWidth, alignment: .leading)
                        .background(
                            isCurrentUser ?
                            viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                                Color.gray.opacity(0.2)
                        )
                        .clipShape(RoundedCorner(radius: messageCornerRadius, corners: [.bottomLeft, .bottomRight]))
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: showText ? messageCornerRadius : photoCornerRadius)
                    .stroke(Color.gray.opacity(photoBorderOpacity), lineWidth: photoBorderWidth)
            )
        }
        
        private func photoAndAudioMessageView(isCurrentUser: Bool, showText: Bool) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                photoContentView()
                    .frame(width: fixedPhotoWidth, height: fixedPhotoHeight)
                    .clipShape(RoundedCorner(radius: photoCornerRadius, corners: [.topLeft, .topRight]))
                
                if isLoadingAudio {
                    audioLoadingView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else if audioLoadError {
                    audioErrorView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else if let audioURL = audioURL, audioDuration > 0 {
                    AudioPlayerView(audioURL: audioURL, duration: audioDuration)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else {
                    audioPlaceholderView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                }
            }
            .background(
                isCurrentUser ?
                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                    Color.gray.opacity(0.2)
            )
            .cornerRadius(messageCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: messageCornerRadius)
                    .stroke(Color.gray.opacity(photoBorderOpacity), lineWidth: photoBorderWidth)
            )
        }
        
        private func allThreeMessageView(isCurrentUser: Bool) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                photoContentView()
                    .frame(width: fixedPhotoWidth, height: fixedPhotoHeight)
                    .clipShape(RoundedCorner(radius: photoCornerRadius, corners: [.topLeft, .topRight]))
                
                if isLoadingAudio {
                    audioLoadingView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else if audioLoadError {
                    audioErrorView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else if let audioURL = audioURL, audioDuration > 0 {
                    AudioPlayerView(audioURL: audioURL, duration: audioDuration)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else {
                    audioPlaceholderView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                }
                
                Text(message.text)
                    .font(.system(size: 18))
                    .foregroundColor(isCurrentUser ? .white : .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: fixedPhotoWidth, alignment: .leading)
                    .background(
                        isCurrentUser ?
                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                            Color.gray.opacity(0.2)
                    )
                    .clipShape(RoundedCorner(radius: messageCornerRadius, corners: [.bottomLeft, .bottomRight]))
            }
            .background(
                isCurrentUser ?
                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                    Color.gray.opacity(0.2)
            )
            .cornerRadius(messageCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: messageCornerRadius)
                    .stroke(Color.gray.opacity(photoBorderOpacity), lineWidth: photoBorderWidth)
            )
        }
        
        private func reactionsOverlayView(isCurrentUser: Bool) -> some View {
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
                let uniqueReactions = Array(Set(messageReactions.values)).sorted()
                
                HStack(spacing: 6) {
                    ForEach(uniqueReactions, id: \.self) { reaction in
                        Text(reaction)
                            .font(.system(size: 14))
                            .padding(.horizontal, 8 )
                            .padding(.vertical, 4)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.white.opacity(0.5),
                                        Color.white.opacity(0.3)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .cornerRadius(13)
                            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13 )
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
                            )
                    }
                }
                
                if messageReactions.count > 1 {
                    Text("\(messageReactions.count)")
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
        }
        
        private func audioAndTextMessageView(isCurrentUser: Bool) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                Text(message.text)
                    .font(.system(size: 18))
                    .foregroundColor(isCurrentUser ? .white : .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: maxPhotoWidth, alignment: .leading)
                    .background(
                        isCurrentUser ?
                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                            Color.gray.opacity(0.2)
                    )
                    .clipShape(RoundedCorner(radius: messageCornerRadius, corners: [.topLeft, .topRight]))
                
                if isLoadingAudio {
                    audioLoadingView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else if audioLoadError {
                    audioErrorView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else if let audioURL = audioURL, audioDuration > 0 {
                    AudioPlayerView(audioURL: audioURL, duration: audioDuration)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                } else {
                    audioPlaceholderView()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                }
            }
            .background(
                isCurrentUser ?
                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                    Color.gray.opacity(0.2)
            )
            .cornerRadius(messageCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: messageCornerRadius)
                    .stroke(Color.gray.opacity(photoBorderOpacity), lineWidth: photoBorderWidth)
            )
        }
        
        private func textMessageView(isCurrentUser: Bool) -> some View {
            Text(message.text)
                .padding(12)
                .background(isCurrentUser ?
                            viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                                Color.gray.opacity(0.2))
                .cornerRadius(16)
                .foregroundColor(isCurrentUser ? .white : .primary)
                .font(.system(size: 16))
        }
        
        private func photoContentView() -> some View {
            Group {
                if isTempMessage {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay(
                            VStack {
                                Image(systemName: "photo")
                                    .font(.title)
                                    .foregroundColor(.gray)
                                Text("Загрузка...")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        )
                } else if let photoImage = photoImage {
                    Image(uiImage: photoImage)
                        .resizable()
                        .scaledToFill()
                        .clipped()
                        .onTapGesture {
                            showFullScreenImage = true
                        }
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onAppear {
                                        let realSize = calculateProperSize(for: photoImage)
                                        if !self.hasCalculatedSize {
                                            self.photoDisplaySize = realSize
                                            self.hasCalculatedSize = true
                                        }
                                    }
                            }
                        )
                } else if isLoadingPhoto {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay(
                            VStack(spacing: 12) {
                                ProgressView()
                                    .scaleEffect(1.2)
                                Text("Загрузка фото...")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        )
                } else if photoLoadError {
                    Rectangle()
                        .fill(Color.red.opacity(0.1))
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.title2)
                                    .foregroundColor(.red)
                                Text("Ошибка загрузки")
                                    .font(.caption)
                                    .foregroundColor(.red)
                                Button("Повторить") {
                                    loadPhoto()
                                }
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }
                        )
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.15))
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "photo")
                                    .font(.title)
                                    .foregroundColor(.gray)
                            }
                        )
                }
            }
        }
        
        private func audioLoadingView() -> some View {
            HStack(spacing: 12) {
                Image(systemName: "waveform")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Загрузка аудио...")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
        
        private func audioErrorView() -> some View {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 20))
                    .foregroundColor(.red)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ошибка загрузки")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                    
                    Button("Повторить") {
                        loadAudio()
                    }
                    .font(.system(size: 12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(6)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.red.opacity(0.1))
            .cornerRadius(8)
        }
        
        private func audioPlaceholderView() -> some View {
            HStack(spacing: 12) {
                Image(systemName: "play.circle")
                    .font(.system(size: 24))
                    .foregroundColor(.gray)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Аудио сообщение")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    if audioDuration > 0 {
                        Text(formatDuration(audioDuration))
                            .font(.system(size: 12))
                            .foregroundColor(.gray.opacity(0.7))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
        
        private func messageStatusView(isCurrentUser: Bool) -> some View {
            HStack(spacing: 6) {
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                if isCurrentUser {
                    Image(systemName: message.isRead ? "checkmark.circle.fill" : "checkmark.circle")
                        .font(.caption2)
                        .foregroundColor(message.isRead ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop : .black)
                }
                
                if hasPhoto {
                    Image(systemName: "photo")
                        .font(.caption2)
                        .foregroundColor(.gray.opacity(0.7))
                }
                
                if hasAudio {
                    Image(systemName: "speaker.wave.2")
                        .font(.caption2)
                        .foregroundColor(.gray.opacity(0.7))
                }
            }
        }
        
        private func calculateProperSize(for image: UIImage) -> CGSize {
            let imageWidth = image.size.width
            let imageHeight = image.size.height
            let aspectRatio = imageWidth / imageHeight
            
            var targetWidth = min(imageWidth, maxPhotoWidth)
            
            if aspectRatio < 0.7 {
                targetWidth = maxPhotoWidth * 0.6
            } else if aspectRatio < 1.0 {
                targetWidth = maxPhotoWidth * 0.7
            }
            
            let targetHeight = targetWidth / aspectRatio
            let finalWidth = max(targetWidth, minPhotoWidth)
            
            return CGSize(width: finalWidth, height: targetHeight)
        }
        
        private func formatDuration(_ duration: TimeInterval) -> String {
            let minutes = Int(duration) / 60
            let seconds = Int(duration) % 60
            return String(format: "%d:%02d", minutes, seconds)
        }
        
        private func checkCacheForAllMedia() {
            checkCacheForPhoto()
            checkCacheForAudio()
        }
        
        private func checkCacheForPhoto() {
            guard !isTempMessage,
                  let photoURL = message.photoURL,
                  !photoURL.isEmpty,
                  photoImage == nil,
                  !isLoadingPhoto else { return }
            
            if let cachedImage = MediaCacheManager.shared.getImage(for: message.id, mediaURL: photoURL) {
                DispatchQueue.main.async {
                    self.photoImage = cachedImage
                    self.isLoadingPhoto = false
                    self.photoLoadError = false
                    
                    let calculatedSize = self.calculateProperSize(for: cachedImage)
                    self.photoDisplaySize = calculatedSize
                    self.hasCalculatedSize = true
                }
                return
            }
            
            print("⚠️ В кэше нет фото, загружаем: \(message.id)")
            loadPhoto()
        }
        
        private func checkCacheForAudio() {
            guard let audioURLString = message.voiceURL,
                  !audioURLString.isEmpty,
                  self.audioURL == nil,
                  !isLoadingAudio else { return }
            
            if let cachedAudioURL = MediaCacheManager.shared.getAudio(for: message.id, mediaURL: audioURLString),
               let duration = MediaCacheManager.shared.getAudioDuration(for: message.id) {
                DispatchQueue.main.async {
                    self.audioURL = cachedAudioURL
                    self.audioDuration = duration
                    self.isLoadingAudio = false
                    self.audioLoadError = false
                }
                return
            }
            
            print("⚠️ В кэше нет аудио, загружаем: \(message.id)")
            loadAudio()
        }
        
        private func loadPhoto() {
            guard let photoURL = message.photoURL, !photoURL.isEmpty else { return }
            
            if isLoadingPhoto { return }
            
            print("🚀 Начинаем загрузку фото: \(message.id)")
            
            guard let userId = extractUserId(from: photoURL),
                  let photoUUID = extractPhotoUUID(from: photoURL) else {
                print("❌ Не могу извлечь данные из URL")
                DispatchQueue.main.async {
                    self.photoLoadError = true
                    self.isLoadingPhoto = false
                }
                return
            }
            
            DispatchQueue.main.async {
                self.isLoadingPhoto = true
                self.photoLoadError = false
            }
            
            let storage = ObjectStorageYandex()
            
            storage.downloadImage(photoUUID: photoUUID, userId: userId) { result in
                DispatchQueue.main.async {
                    self.isLoadingPhoto = false
                    
                    switch result {
                    case .success(let image):
                        print("✅ Фото загружено: \(self.message.id)")
                        
                        MediaCacheManager.shared.saveImage(
                            image,
                            messageId: self.message.id,
                            mediaURL: photoURL
                        )
                        
                        self.photoImage = image
                        self.photoLoadError = false
                        
                        let calculatedSize = self.calculateProperSize(for: image)
                        self.photoDisplaySize = calculatedSize
                        self.hasCalculatedSize = true
                        
                    case .failure(let error):
                        print("❌ Ошибка загрузки фото: \(error.localizedDescription)")
                        self.photoLoadError = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            if self.photoImage == nil {
                                print("🔄 Повторная попытка загрузки фото: \(self.message.id)")
                                self.loadPhoto()
                            }
                        }
                    }
                }
            }
        }
        
        private func loadAudio() {
            guard let audioURLString = message.voiceURL, !audioURLString.isEmpty else { return }
            
            if isLoadingAudio { return }
            
            print("🚀 Начинаем загрузку аудио: \(message.id)")
            
            guard let userId = extractUserId(from: audioURLString),
                  let audioUUID = extractAudioUUID(from: audioURLString) else {
                print("❌ Не могу извлечь данные из аудио URL")
                DispatchQueue.main.async {
                    self.audioLoadError = true
                    self.isLoadingAudio = false
                }
                return
            }
            
            DispatchQueue.main.async {
                self.isLoadingAudio = true
                self.audioLoadError = false
            }
            
            let storage = ObjectStorageYandex()
            
            storage.downloadAudio(audioUUID: audioUUID, userId: userId) { result in
                DispatchQueue.main.async {
                    self.isLoadingAudio = false
                    
                    switch result {
                    case .success((let tempURL, let duration)):
                        print("✅ Аудио загружено: \(self.message.id)")
                        
                        MediaCacheManager.shared.saveAudio(
                            tempURL,
                            messageId: self.message.id,
                            mediaURL: audioURLString,
                            duration: duration
                        )
                        
                        self.audioURL = tempURL
                        self.audioDuration = duration
                        self.audioLoadError = false
                        
                    case .failure(let error):
                        print("❌ Ошибка загрузки аудио: \(error.localizedDescription)")
                        self.audioLoadError = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            if self.audioURL == nil {
                                print("🔄 Повторная попытка загрузки аудио: \(self.message.id)")
                                self.loadAudio()
                            }
                        }
                    }
                }
            }
        }
        
        private func setupMediaDownloadObserver() {
            mediaDownloadObserver = NotificationCenter.default.addObserver(
                forName: Notification.Name("MediaDownloaded"),
                object: nil,
                queue: .main
            ) { notification in
                guard let downloadedMessageId = notification.userInfo?["messageId"] as? String,
                      downloadedMessageId == self.message.id else { return }
                
                print("📱 Получено уведомление о загрузке медиа: \(self.message.id)")
                
                if let photoURL = self.message.photoURL,
                   let cachedImage = MediaCacheManager.shared.getImage(for: self.message.id, mediaURL: photoURL) {
                    DispatchQueue.main.async {
                        self.photoImage = cachedImage
                        self.isLoadingPhoto = false
                        self.photoLoadError = false
                        
                        let calculatedSize = self.calculateProperSize(for: cachedImage)
                        self.photoDisplaySize = calculatedSize
                        self.hasCalculatedSize = true
                    }
                }
                
                if let audioURL = self.message.voiceURL,
                   let cachedAudioURL = MediaCacheManager.shared.getAudio(for: self.message.id, mediaURL: audioURL),
                   let duration = MediaCacheManager.shared.getAudioDuration(for: self.message.id) {
                    DispatchQueue.main.async {
                        self.audioURL = cachedAudioURL
                        self.audioDuration = duration
                        self.isLoadingAudio = false
                        self.audioLoadError = false
                    }
                }
            }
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
        
        
    } // конец - MessageItemView
    
    

    
    
    struct ReactionPickerView: View {
        let onReactionSelected: (String) -> Void
        let onTextReactionSelected: (String) -> Void
        let onDismiss: () -> Void
        let currentReaction: String?
        @Binding var isPresented: Bool
        
        // 🔥 ДОБАВЛЯЕМ НОВЫЕ ПАРАМЕТРЫ
        var message: Message? = nil
        var onSaveVideo: (() -> Void)? = nil
        
        @EnvironmentObject var viewModel: ViewModel
        @State private var customText: String = ""
        @FocusState private var textFieldFocused: Bool
        
        @State private var isSavingVideo = false
        @State private var showSaveSuccess = false
        @State private var showSaveError = false
//        @State private var saveErrorMessage = ""
//        @State private var showSaveSuccessAlert = false
        
        let emojiRows: [[String]] = [
            ["👍", "❤️", "😂", "😮", "😢", "👏", "🔥", "🎉", "😀", "😁", "😃", "😄", "😆", "😊", "😎", "🤩", "😍", "🥰", "😘", "😚", "😙", "🥲", "😻", "💖", "🎁", "🏆", "💯", "✨", "🌟", "💎", "🏅"],
            ["😲", "😳", "🥺", "😱", "😨", "😰", "😥", "🤯", "🤣", "😜", "😝", "😛", "🤪", "😋", "😇", "🥳", "😔", "😟", "😕", "🙁", "😞", "😒", "😖", "😫", "👌", "🤘", "✌️", "🤞", "🤙", "🤝", "🙏", "💪", "⭐️"]
        ]
        
        private let pickerWidth: CGFloat = 350
        private let pickerHeight: CGFloat = 260 // 🔥 УВЕЛИЧИВАЕМ ВЫСОТУ для новой кнопки
        
        var body: some View {
            ZStack(alignment: .bottomLeading) {
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.gray)
                        .background(Circle().fill(Color.white).frame(width: 32, height: 32))
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                }
                .offset(x: -16, y: 16)
                .zIndex(1)
                
                VStack(spacing: 12) {
                    HStack {
                        TextField("Напишите реакцию...", text: $customText)
                            .focused($textFieldFocused)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(20)
                            .font(.system(size: 16))
                            .disabled(false)
                        
                        if !customText.isEmpty {
                            Button(action: submitCustomReaction) {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.blue)
                            }
                            .transition(.scale)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .animation(.spring(), value: customText.isEmpty)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                ForEach(emojiRows[0], id: \.self) { emoji in
                                    emojiButton(emoji: emoji)
                                }
                            }
                            .padding(.horizontal, 12)
                            
                            HStack(spacing: 8) {
                                ForEach(emojiRows[1], id: \.self) { emoji in
                                    emojiButton(emoji: emoji)
                                }
                            }
                            .padding(.horizontal, 12)
                        }
                        .padding(.vertical, 8)
                    }
                    .frame(height: 140)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(12)
                    .padding(.horizontal, 8)
                    
                    // 🔥 ДОБАВЛЯЕМ НОВУЮ СЕКЦИЮ С КНОПКОЙ СОХРАНЕНИЯ ВИДЕО
                    if let message = message, message.videoURL != nil && !message.videoURL!.isEmpty {
                        VStack() {
//                            Divider()
//                                .padding(.horizontal, 12)
                            
                            Button(action: {
                                onSaveVideo?()
                            }) {
                                HStack() {
                                    if isSavingVideo {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                            .tint(.blue)
                                    } else {
                                        Image(systemName: "arrow.down.circle.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                    }
                                    
                                    Text(isSavingVideo ? "Сохранение..." : "Сохранить видео")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.blue)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 0)
                                .padding(.horizontal, 40)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop.opacity(0.1))
                                .cornerRadius(12)
                                
                            }
                            .disabled(isSavingVideo)
                            .padding(.horizontal, 12)
                            

                        }
                    }
                    
                    HStack {

                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }
                .frame(width: pickerWidth, height: pickerHeight)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
            }
            
            
          
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    textFieldFocused = true
                }
            }
        }
        
        private func emojiButton(emoji: String) -> some View {
            Button(action: {
                customText = customText + emoji
                textFieldFocused = true
            }) {
                Text(emoji)
                    .font(.system(size: 28))
                    .frame(width: 44, height: 44)
                    .background(
                        emoji == currentReaction ?
                        Color.blue.opacity(0.3) :
                            Color.gray.opacity(0.1)
                    )
                    .cornerRadius(22)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(
                                emoji == currentReaction ?
                                Color.blue.opacity(0.5) :
                                    Color.clear,
                                lineWidth: 2
                            )
                    )
            }
            .buttonStyle(PlainButtonStyle())
        }
        
        private func submitCustomReaction() {
            let trimmedText = customText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedText.isEmpty else { return }
            
            onTextReactionSelected(trimmedText)
            customText = ""
            viewModel.scrollOffsetReactions = 0
            isPresented = false
        }
    }
    
    
    
    
   
    var body: some View {
        
        ZStack {
            
            
            if showVideoRecorderOverlay {
               
                VideoRecorderView(
                    isPresented: $showVideoRecorderOverlay,
                    recordedVideoURL: $recordedVideoURL,
                    videoThumbnail: $videoPreviewThumbnail,
                    onVideoSent: { videoURL, thumbnail, duration in
                        // Этот блок ВЫЗОВЕТСЯ при нажатии кнопки в VideoRecorderView
                        print("🟢🟢🟢🟢🟢🟢🟢 onVideoSent ВЫЗВАН! videoURL: \(videoURL.path)")
                        self.handleVideoRecorded(videoURL: videoURL, thumbnail: thumbnail, duration: duration)
                    }
                )
                .transition(.opacity)
                .zIndex(1000)
                
            }
        
        VStack(spacing: 0) {
            
            
            /// верхняя часть
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            // Кнопка "Назад" с лоадером рядом
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Назад")
                                    .font(.system(size: 16))
                            }
                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen)
                            .onTapGesture {
                                if viewModel.newMessageID == userID {
                                    viewModel.newMessageIcon = "message.fill"
                                }
                                router.navigateBack()
                            }
                            
                            // Лоадер справа от кнопки "Назад"
                            if isLoadingProfile {
                                ProgressView()
                                    .scaleEffect(0.7)
                                    .tint(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                            }
                            
                            Spacer()
                            
                            Text("\(nameUser)")
                                .foregroundStyle(.primary)
                                .font(.system(size: 18, weight: .semibold))
                                .lineLimit(1)
                        }
                        .onTapGesture {
                            guard !isLoadingProfile && !isTransitionInProgress else { return }
                            
                            print("проверка ключа \(userID)")
                            print("имя пользователя \(nameUser)")
                            viewModel.idUserhats = userID
                            print("😛😛😛 id пользователя \(userID)")
                            
                            // Блокируем повторные нажатия
                            isLoadingProfile = true
                            isTransitionInProgress = true
                            
                            // Показываем короткую задержку для UX
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                viewModel.seett(yandex_id: userID) {
                                    DispatchQueue.main.async {
                                        isLoadingProfile = false
                                        viewModel.changeColorforBackTopBar.toggle()
                                        router.navigateTo(.FirstScreenUserView)
                                        // Снимаем блокировку через небольшое время
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            isTransitionInProgress = false
                                        }
                                    }
                                }
                            }
                        }
                        .allowsHitTesting(!isLoadingProfile && !isTransitionInProgress)
                        
                        HStack {
                            Text("\(countryUser)")
                                .foregroundStyle(.secondary)
                                .font(.system(size: 13))
                            
                            Spacer()
                            
                            Text("\(professionUser)")
                                .foregroundStyle(.primary)
                                .font(.system(size: 14, weight: .medium))
                                .lineLimit(1)
                        }
                        
                        HStack {
                            Image(systemName: viewModel.ratingChange(rating: rating)[0])
                                .font(.system(size: 14))
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .onTapGesture {
                                    viewModel.chatUsersInfo = [:]
                                    self.rating = viewModel.changeRating(userRating: rating, userAllInfo: ratingAllInfo, newRating: "1", idUser: userID) {
                                        print("tap - 1 ай-ди юзера \(userID)")
                                    }
                                }
                            
                            Image(systemName: viewModel.ratingChange(rating: rating)[1])
                                .font(.system(size: 14))
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .onTapGesture {
                                    viewModel.chatUsersInfo = [:]
                                    self.rating = viewModel.changeRating(userRating: rating, userAllInfo: ratingAllInfo, newRating: "2", idUser: userID) {
                                        print("tap - 2 ай-ди юзера \(userID)")
                                    }
                                }
                            
                            Image(systemName: viewModel.ratingChange(rating: rating)[2])
                                .font(.system(size: 14))
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .onTapGesture {
                                    viewModel.chatUsersInfo = [:]
                                    self.rating = viewModel.changeRating(userRating: rating, userAllInfo: ratingAllInfo, newRating: "3", idUser: userID) {
                                        print("tap - 3 ай-ди юзера \(userID)")
                                    }
                                }
                            
                            Image(systemName: viewModel.ratingChange(rating: rating)[3])
                                .font(.system(size: 14))
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .onTapGesture {
                                    viewModel.chatUsersInfo = [:]
                                    self.rating = viewModel.changeRating(userRating: rating, userAllInfo: ratingAllInfo, newRating: "4", idUser: userID) {
                                        print("tap - 4 ай-ди юзера \(userID)")
                                    }
                                }
                            
                            Image(systemName: viewModel.ratingChange(rating: rating)[4])
                                .font(.system(size: 14))
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .onTapGesture {
                                    viewModel.chatUsersInfo = [:]
                                    self.rating = viewModel.changeRating(userRating: rating, userAllInfo: ratingAllInfo, newRating: "5", idUser: userID) {
                                        print("tap - 5 ай-ди юзера \(userID)")
                                    }
                                }
                            
                            Spacer()
                            
                            Text("\(countryUser)")
                                .foregroundStyle(.secondary)
                                .font(.system(size: 12))
                        }
                        .padding(.top, 2)
                    }
                    
                    if let avatarImage = viewModel.loadedImagesAvatarChats[viewModel.idUserhats] {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 70, height: 70)
                            .clipShape(Circle())
                            .overlay(
                                Group {
                                    if isLoadingProfile {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                            .frame(width: 70, height: 70)
                                            .background(Color.black.opacity(0.4))
                                            .clipShape(Circle())
                                    }
                                }
                            )
                            .onTapGesture {
                                guard !isLoadingProfile && !isTransitionInProgress else { return }
                                
                                print("проверка ключа \(userID)")
                                print("имя пользователя \(nameUser)")
                                viewModel.idUserhats = userID
                                print("😛😛😛 id пользователя \(userID)")
                                
                                // Блокируем повторные нажатия
                                isLoadingProfile = true
                                isTransitionInProgress = true
                                
                                // Показываем короткую задержку для UX
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    viewModel.seett(yandex_id: userID) {
                                        DispatchQueue.main.async {
                                            isLoadingProfile = false
                                            viewModel.changeColorforBackTopBar.toggle()
                                            router.navigateTo(.FirstScreenUserView)
                                            // Снимаем блокировку через небольшое время
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                isTransitionInProgress = false
                                            }
                                        }
                                    }
                                }
                            }
                            .allowsHitTesting(!isLoadingProfile && !isTransitionInProgress)
                    } else {
                        ZStack {
                            Circle()
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
                                .frame(width: 70, height: 70)
                            
                            if isLoadingProfile {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .frame(width: 70, height: 70)
                                    .background(Color.black.opacity(0.4))
                                    .clipShape(Circle())
                            }
                        }
                        .onTapGesture {
                            guard !isLoadingProfile && !isTransitionInProgress else { return }
                            
                            print("проверка ключа \(userID)")
                            print("имя пользователя \(nameUser)")
                            viewModel.idUserhats = userID
                            print("😛😛😛 id пользователя \(userID)")
                            
                            // Блокируем повторные нажатия
                            isLoadingProfile = true
                            isTransitionInProgress = true
                            
                            // Показываем короткую задержку для UX
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                viewModel.seett(yandex_id: userID) {
                                    DispatchQueue.main.async {
                                        isLoadingProfile = false
                                        viewModel.changeColorforBackTopBar.toggle()
                                        router.navigateTo(.FirstScreenUserView)
                                        // Снимаем блокировку через небольшое время
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            isTransitionInProgress = false
                                        }
                                    }
                                }
                            }
                        }
                        .allowsHitTesting(!isLoadingProfile && !isTransitionInProgress)
                        .onAppear {
                            print("👤 нет фото - грузим!")
                            if let userInfo = viewModel.chatUsersInfo[viewModel.idUserhats] {
                                let storage = ObjectStorageYandex()
                                storage.downloadImage(photoUUID: userInfo.avatarURL, userId: viewModel.idUserhats) { result in
                                    DispatchQueue.main.async {
                                        if case .success(let image) = result {
                                            viewModel.loadedImagesAvatarChats[viewModel.idUserhats] = image
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 5)
            }
            .background(
                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop.opacity(0.1)
                    .ignoresSafeArea(edges: .top)
            )
            .frame(height: 120, alignment: .top)
            
            
            
            /// аудио таймер
            if isRecordingAudio {
                VStack(spacing: 10) {
                    RecordingIndicatorView(
                        recordingTime: recordingTime,
                        audioLevel: currentAudioLevel
                    )
                    .padding(.top, 10)
                    
                    if recordingTime >= 270 {
                        Text("Запись скоро завершится")
                            .font(.caption)
                            .foregroundColor(warningColor)
                            .transition(.opacity)
                            .onAppear {
                                withAnimation(
                                    Animation.easeInOut(duration: 1)
                                        .repeatForever(autoreverses: true)
                                ) {
                                    warningColor = warningColor == .red ? .orange : .red
                                }
                            }
                    }
                }
                .padding(.horizontal)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            
            /// УПРОЩЕННЫЙ SCROLLVIEW без управления скроллом
            ScrollView { // помним - что перееврнут он у меня
                
                Color.clear.frame(height: viewModel.scrollOffsetReactions)
                
                LazyVStack {
                    ForEach(messages.reversed()) { message in
                        MessageItemView(
                            message: message,
                            viewModel: viewModel,
                            onReaction: { reaction in
                                addReaction(to: message.id, reaction: reaction)
                            },
                            activeReactionPickerMessageId: $activeReactionPickerMessageId,
                            reactionPickerFrame: $reactionPickerFrame
                        )
                        .scaleEffect(x: 1, y: -1)
                        .id(message.id)
                        .onAppear {
                           
                            guard !messages.isEmpty else { return }
                            
                            // Находим позицию в ОРИГИНАЛЬНОМ массиве
                            let positionInReversed = messages.firstIndex(where: { $0.id == message.id }) ?? 0
                            let positionInOriginal = messages.count - positionInReversed - 1
                            
                            let totalMessages = messages.count
                            let remainingMessages = totalMessages - positionInOriginal - 1
                            
                            //                            print("""
                            //                            📍 Сообщение \(positionInOriginal + 1) из \(totalMessages)
                            //                            - ID: \(message.id)
                            //                            - Текст: \(message.text.prefix(20))...
                            //                            - Осталось до конца: \(remainingMessages) сообщений
                            //                            - Прокручено: \(  Int(Double(positionInOriginal + 1) / Double(totalMessages) * 100)  )%
                            //                            """)
                            let rez = Int(Double(positionInOriginal + 1) / Double(totalMessages) * 100)
                            
                            if rez >= 70 {
                                print(" ПРОКРУЧЕНО 70%  - загрузить! ♻️🟢🚀 ")
                                // вызов функции подгрузки смс
                                loadMoreMessagesForiOS17()
                            }
                        }
                        
                    }
                    
                }
                
                
                
            }
            .padding(.bottom,  -35)
            .scrollDismissesKeyboard(.interactively)
       //     .defaultScrollAnchor(.top) // переход на ios 16 нужно тестить - так как не заменил ничем это пока что
            .scaleEffect(x: 1, y: -1)
            .scrollIndicators(.hidden)
            .offset(x: 0, y: 0)
            
            .onTapGesture {
                
                
                
                viewModel.scrollOffsetReactions = 0 // убираю Color.clear
                
              
                
                NotificationCenter.default.post(
                      name: Notification.Name("TapOnScrollViewToCollapseVideo"), //свернуть кружки
                      object: nil
                  )
                
                
                
                
                if viewModel.newMessageID == userID {
                    viewModel.newMessageForScroll = true
                }
                
                if activeReactionPickerMessageId != nil {
                    activeReactionPickerMessageId = nil
                    
                }
                
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
            
            /// нижняя часть поле ввода
            VStack(spacing: 0) {
                // превью
                if combinedPreviewPhoto != nil || combinedPreviewAudioDuration != nil {
                    VStack(alignment: .trailing, spacing: 8) {
                        CombinedPreviewView(
                            photoImage: combinedPreviewPhoto,
                            audioDuration: combinedPreviewAudioDuration,
                            isAudioPlaying: $isAudioPreviewPlaying,
                            onDeletePhoto: {
                                withAnimation(.spring()) {
                                    combinedPreviewPhoto = nil
                                }
                            },
                            onDeleteAudio: {
                                withAnimation(.spring()) {
                                    combinedPreviewAudioDuration = nil
                                    recordedAudioURL = nil
                                    stopAudioPreview()
                                }
                            },
                            onPlayAudio: {
                                playAudioPreview()
                            },
                            onPauseAudio: {
                                pauseAudioPreview()
                            }
                        )
                        .padding(.horizontal)
                        
                        Text("Сообщение будет отправлено с текстом")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, 10)
                    .background(Color.gray.opacity(0.05))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                // превью
                else if let previewImage = selectedPhotoForPreview {
                    VStack(alignment: .trailing, spacing: 8) {
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .clipped()
                            
                            Button(action: {
                                withAnimation(.spring()) {
                                    selectedPhotoForPreview = nil
                                }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .background(Color.black.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            .padding(8)
                        }
                        
                        Text("Фото будет отправлено с текстом")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, 10)
                    .background(Color.gray.opacity(0.05))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                // превью
                else if let duration = combinedPreviewAudioDuration {
                    VStack(alignment: .trailing, spacing: 8) {
                        AudioPreviewView(
                            duration: duration,
                            isPlaying: $isAudioPreviewPlaying,
                            onPlay: {
                                playAudioPreview()
                            },
                            onPause: {
                                pauseAudioPreview()
                            },
                            onDelete: {
                                withAnimation(.spring()) {
                                    combinedPreviewAudioDuration = nil
                                    recordedAudioURL = nil
                                    stopAudioPreview()
                                }
                            }
                        )
                        .padding(.horizontal)
                        
                        Text("Аудио будет отправлено с текстом")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, 10)
                    .background(Color.gray.opacity(0.05))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // поле ввода      viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop.opacity(0.1)
                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop.opacity(0.1)) /// - основной цвет фона панели нижней
                        .frame(height: max(40, calculateTextHeight() + 20))
                    
                    HStack(spacing: 10) {
                        
                        Button(action: {
                            if isRecordingAudio {
                                stopAudioRecording()
                            } else {
                                startAudioRecording()
                            }
                        }) {
                            Image(systemName: isRecordingAudio ? "stop.circle.fill" : "mic.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(
                                    isRecordingAudio ? .red :
                                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop
                                )
                                .scaleEffect(isRecordingAudio ? 1.1 : 1.0)
                                .animation(
                                    isRecordingAudio ?
                                    Animation.spring(response: 0.3, dampingFraction: 0.5).repeatForever(autoreverses: true) :
                                            .default,
                                    value: isRecordingAudio
                                )
                        }
                        .padding(.leading, 10)
                        .disabled(selectedPhotoForPreview != nil)
                        
                        Button(action: {
                            checkPhotoLibraryPermission()
                        }) {
                            Image(systemName: selectedPhotoForPreview == nil ? "plus.circle.fill" : "photo.fill")
                                .font(.system(size: 28))
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                        }
                        .disabled(isRecordingAudio || combinedPreviewAudioDuration != nil)
                        
                        
                        
                        // ✅  КНОПКА ВИДЕО
                        Button(action: {
                            requestCameraPermissionForOverlay()
                        }) {
                            Image(systemName: "video.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                        }
                        .disabled(isRecordingAudio || selectedPhotoForPreview != nil)
                        
                        
                        // text fieald
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 11)
                                .fill(textFieldFocused ? Color.white : Color.gray.opacity(0.2))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(textFieldFocused ?
                                                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop :
                                                    Color.clear,
                                                lineWidth: 2)
                                )
                            
                            TextEditor(text: $textField)
                                .padding(.horizontal, 8)
                                .padding(.top, 8)
                                .padding(.bottom, 8)
                                .foregroundColor(.black)
                                .focused($textFieldFocused)
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .frame(minHeight: 30)
                            
                            if textField.isEmpty {
                                Text("Введите сообщение")
                                    .foregroundColor(.gray)
                                    .padding(.leading, 12)
                                    .padding(.top, 10)
                                    .allowsHitTesting(false)
                                    .font(.system(size: 14))
                                
                            }
                        }
                        //      .background(Color.orange)
                        .frame(height: max(30, min(calculateTextHeight(), 250)))
                        
                        Button(action: {
                            sendMessageWithAllMedia()
                        }) {
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 22))
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                        }
                        .padding(.trailing, 15)
                        .disabled(
                            textField.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                            selectedPhotoForPreview == nil &&
                            recordedAudioURL == nil
                        )
                    }
                    .padding(.vertical, 0)
                    .background(Color.clear)
                }
                .background(Color.clear )
                .frame(width: UIScreen.main.bounds.width)
                
                
                .animation(.easeInOut(duration: 0.2), value: textFieldFocused)
            }
        }
        .ignoresSafeArea(.all, edges: .bottom)
        .animation(.easeInOut(duration: 0.3), value: textFieldFocused)
        .padding(.bottom, textFieldFocused ? 15 : 0)
        
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isRecordingAudio)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: selectedPhotoForPreview)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: combinedPreviewPhoto)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: combinedPreviewAudioDuration)
        
        .contentShape(Rectangle())
        .onTapGesture {
            if activeReactionPickerMessageId != nil {
                activeReactionPickerMessageId = nil
            }
        }
        
        
        
        
        
        .alert("Доступ к фото", isPresented: $showPhotoLibraryPermissionAlert) {
            Button("Отмена", role: .cancel) { }
            Button("Настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Для выбора фото разрешите доступ к фото в настройках")
        }
        
        
        
        // Добавляем в body alerts:
        .alert("Доступ к камере", isPresented: $showCameraPermissionAlert) {
            Button("Отмена", role: .cancel) { }
            Button("Настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Для записи видео разрешите доступ к камере в настройках")
        }
        
        .alert("Доступ к микрофону", isPresented: $showMicrophonePermissionAlert) {
            Button("Отмена", role: .cancel) { }
            Button("Настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Для записи видео с звуком разрешите доступ к микрофону в настройках")
        }
        
        
        
        
        .sheet(isPresented: $showImagePicker) {
            PhotoPickerView(selectedImage: $selectedPhotoForPreview)
                .onDisappear {
                    stopAudioPreview()
                    showImagePicker = false
                }
        }
        
        // видео
        .sheet(isPresented: $showVideoRecorder) {
            VideoRecorderView(
                isPresented: $showVideoRecorder,
                recordedVideoURL: $recordedVideoURL,
                videoThumbnail: $videoPreviewThumbnail,
                onVideoSent: { videoURL, thumbnail, duration in
                    handleVideoRecorded(videoURL: videoURL, thumbnail: thumbnail, duration: duration)
                }
            )
            .edgesIgnoringSafeArea(.all)
        }
        
        
        .addSwipeBackGesture {
            router.navigateBack()
        }
        
        
        
        
        .navigationBarHidden(true)
        
        
        
        .onAppear {
            print("=== 🔍 DEBUG: Chats.onAppear началось ===")
            print("⛑️⛑️⛑️⛑️ открыл экран chat ⛑️⛑️⛑️⛑️⛑️⛑️⛑️⛑️⛑️⛑️ состав  viewModel.preloadedMessages =  \( viewModel.preloadedMessages)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.preloadAudioForVisibleMessages()
            }
            
            if let userInfo = viewModel.chatUsersInfo[viewModel.idUserhats] {
                countryUser = userInfo.country
                languageUser = userInfo.language
                professionUser = userInfo.profession2
                nameUser = userInfo.name
                avatarURLUser = userInfo.avatarURL
                rating = userInfo.rating
                nickName = userInfo.nickName
                ratingAllInfo = userInfo.ratingAllInfo
                userID = viewModel.idUserhats
                print("✅ Данные пользователя загружены: \(nameUser)")
            }
            
            isFirstLoad = true
            
            
            
            let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
            let chatId = participants.joined(separator: "_")
            
            if let cachedMessages = viewModel.preloadedMessages[chatId] {
                print("✅ Используем кэш: \(cachedMessages.count) сообщений")
                
                let sortedMessages = cachedMessages.sorted { $0.timestamp < $1.timestamp }
                self.messages = sortedMessages
                
                self.hasMoreMessages = true
                print("📊 Показано: \(sortedMessages.count) сообщений, есть еще: \(self.hasMoreMessages)")
                
            } else {
                print("⚠️ Кэш пуст, загружаем 30 сообщений...")
                loadInitialMessages(limit: 30)
            }
            
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isFirstLoad = false
                print("🔓 Первая загрузка завершена, isFirstLoad = false")
            }
        }
        
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("NewMessageFromPush"))) { notification in
            print("😇 Push получен - просто обновляем!")
            print("   - userInfo: \(notification.userInfo ?? [:])")
            
            let now = Date()
            if now.timeIntervalSince(lastMessageLoadTime) < 1.0 {
                print("⚠️ Пропускаем - предыдущая загрузка была менее 2 секунд назад")
                return
            }
            
            lastMessageLoadTime = now
            
            DispatchQueue.main.async {
                self.loadMessages(useCache: false, count: 30)
            }
        }
        
        
        
        .onDisappear {
            isFirstLoad = true
            
            Task {
                await self.markMessagesAsRead()
            }
            
            if let token = notificationToken {
                NotificationCenter.default.removeObserver(token)
            }
            
            NotificationCenter.default.removeObserver(
                self,
                name: Notification.Name("LoadNewMessagesForCurrentChat"),
                object: nil
            )
            
            viewModel.stopFallbackPolling()
            
            let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
            let chatId = participants.joined(separator: "_")
            
            if !messages.isEmpty {
                viewModel.preloadedMessages[chatId] = messages
            }
            
            print("🕔 ЗАКРЫЛ экран chat")
        }
        
    } // zstack
 
    
}//body
    
    
    
    
    
    
    private func sendMessageWithPhotoPreview() {
        let messageText = textField.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let image = selectedPhotoForPreview {
            let tempId = generateTempId()
            
            DispatchQueue.main.async {
                let tempMessage = Message(
                    id: tempId,
                    text: messageText.isEmpty ? "📷 Фото" : messageText,
                    senderId: viewModel.myidProffile,
                    timestamp: Date(),
                    isRead: false,
                    reactions: nil,
                    photoURL: nil
                )
                
                var updatedMessages = self.messages + [tempMessage]
                updatedMessages.sort { $0.timestamp < $1.timestamp }
                
                self.messages = updatedMessages
                self.pendingMessages[tempId] = tempMessage
                self.textField = ""
                
                withAnimation(.spring()) {
                    self.selectedPhotoForPreview = nil
                }
                
                self.scrollToBottomID = UUID()
            }
            
            let storage = ObjectStorageYandex()
            storage.uploadImage(image, userId: viewModel.myidProffile) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let url):
                        print("✅ Фото загружено в ObjectStorage")
                        
                        self.sendMessageWithPhotoAndWait(
                            text: messageText.isEmpty ? "📷 Фото" : messageText,
                            photoURL: url.absoluteString,
                            tempId: tempId
                        )
                        
                    case .failure(let error):
                        print("❌ Ошибка загрузки фото: \(error)")
                        self.markMessageAsFailed(tempId)
                    }
                }
            }
        } else {
            sendMessage(text: messageText)
        }
    }
    
    private func uploadPhotoAndSendMessage(
        image: UIImage,
        text: String,
        audioURL: URL?
    ) {
        let storage = ObjectStorageYandex()
        
        print("📤 Загружаем фото...")
        storage.uploadImage(image, userId: viewModel.myidProffile) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let photoURL):
                    print("✅ Фото загружено: \(photoURL.absoluteString)")
                    
                    if let audioURL = audioURL {
                        self.sendMessage(
                            text: text.isEmpty ? "📷 Фото" : text,
                            photoURL: photoURL.absoluteString
                        )
                    } else {
                        self.sendMessage(
                            text: text.isEmpty ? "📷 Фото" : text,
                            photoURL: photoURL.absoluteString
                        )
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки фото: \(error)")
                }
            }
        }
    }
    
    private func startAudioRecording() {
        print("🎙️ Начинаем запись аудио...")
        
        resetAudioRecording()
        
        let storage = ObjectStorageYandex()
        
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    self.audioRecorder = storage.recordAndUploadAudio(
                        userId: self.viewModel.myidProffile,
                        maxDuration: 300,
                        bitRate: 64000
                    ) { result in
                        DispatchQueue.main.async {
                            switch result {
                            case .success((let url, let duration)):
                                print("✅ Аудио записано и загружено")
                                print("   - URL: \(url.absoluteString)")
                                print("   - Длительность: \(duration) секунд")
                                
                                self.recordedAudioURL = url
                                self.recordedAudioDuration = duration
                                self.combinedPreviewAudioDuration = duration
                                
                                if self.selectedPhotoForPreview != nil {
                                    self.combinedPreviewPhoto = self.selectedPhotoForPreview
                                }
                                
                            case .failure(let error):
                                print("❌ Ошибка записи/загрузки аудио: \(error)")
                                self.resetAudioRecording()
                            }
                        }
                    }
                    
                    self.startRecordingTimers()
                    self.isRecordingAudio = true
                    
                } else {
                    print("❌ Нет разрешения на запись аудио")
                }
            }
        }
    }
    
    private func getFileSize(url: URL) -> Int64? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.size] as? Int64
        } catch {
            print("❌ Ошибка получения размера файла: \(error)")
            return nil
        }
    }
    
    private func getAudioDuration(from url: URL) -> TimeInterval? {
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            let duration = player.duration
            return duration > 0 ? duration : nil
        } catch {
            print("⚠️ Не удалось получить длительность: \(error)")
            return nil
        }
    }
    
    private func playAudioAlternative(url: URL) {
        let asset = AVAsset(url: url)
        let playerItem = AVPlayerItem(asset: asset)
        let player = AVPlayer(playerItem: playerItem)
        
        player.play()
        isAudioPreviewPlaying = true
        print("🎵 Воспроизведение через AVPlayer")
    }
    
    private func stopAudioRecording() {
        print("🛑 Останавливаем запись аудио...")
        
        stopRecordingTimers()
        
        guard let recorder = audioRecorder else {
            isRecordingAudio = false
            return
        }
        
        recorder.stop()
        
        print("⏳ Жду завершения записи...")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let localAudioURL = recorder.url
            print("💾 Локальный аудио файл: \(localAudioURL.path)")
            
            guard let fileSize = self.getFileSize(url: localAudioURL), fileSize > 1000 else {
                print("❌ Файл слишком маленький или поврежден")
                self.isRecordingAudio = false
                return
            }
            
            print("📊 Размер файла: \(fileSize) байт")
            
            let previewId = "record_\(UUID().uuidString)"
            
            let cacheManager = MediaCacheManager.shared
            if let cachedURL = cacheManager.saveAudioPreview(localAudioURL, previewId: previewId, duration: 0) {
                print("✅ Аудио превью сохранено в кэш")
                print("   - Preview ID: \(previewId)")
                print("   - Путь: \(cachedURL.path)")
                
                self.currentAudioPreviewId = previewId
                
                if let duration = self.getAudioDuration(from: cachedURL) {
                    print("⏱️ Длительность из кэша: \(duration)")
                    self.recordedAudioDuration = duration
                    self.combinedPreviewAudioDuration = duration
                } else {
                    print("⚠️ Не удалось получить длительность, ждем от ObjectStorage")
                }
                
            } else {
                print("❌ Не удалось сохранить аудио превью")
            }
            
            let storage = ObjectStorageYandex()
            storage.stopRecordingAndUpload(
                recorder: recorder,
                userId: self.viewModel.myidProffile,
                audioUUID: UUID().uuidString,
                completion: { result in
                    DispatchQueue.main.async {
                        self.isRecordingAudio = false
                        
                        switch result {
                        case .success((let remoteURL, let duration)):
                            print("✅ Аудио загружено в облако")
                            self.recordedAudioURL = remoteURL
                            
                            if self.recordedAudioDuration == 0 {
                                self.recordedAudioDuration = duration
                                self.combinedPreviewAudioDuration = duration
                            }
                            
                            if self.selectedPhotoForPreview != nil {
                                self.combinedPreviewPhoto = self.selectedPhotoForPreview
                            }
                            
                        case .failure(let error):
                            print("❌ Ошибка загрузки: \(error)")
                        }
                    }
                }
            )
        }
    }
    
    private func startRecordingTimers() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            self.recordingTime += 0.1
            
            if self.recordingTime >= 300 {
                print("⏰ Достигнут лимит времени записи (5 минут)")
                self.stopAudioRecording()
            }
        }
        
        audioLevelTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            guard let recorder = self.audioRecorder else { return }
            
            recorder.updateMeters()
            let level = recorder.averagePower(forChannel: 0)
            
            let linearLevel = pow(10, level / 20)
            self.currentAudioLevel = max(0, min(1, linearLevel))
        }
    }
    
    private func stopRecordingTimers() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        audioLevelTimer?.invalidate()
        audioLevelTimer = nil
        
        recordingTime = 0
        currentAudioLevel = 0
    }
    
    private func resetAudioRecording() {
        stopRecordingTimers()
        isRecordingAudio = false
        audioRecorder = nil
        recordedAudioURL = nil
        recordedAudioDuration = 0
        combinedPreviewAudioDuration = nil
        warningColor = .red
    }
    
    private func playAudioPreview() {
        print("▶️ Пытаюсь воспроизвести аудио превью...")
        
        if let previewId = currentAudioPreviewId {
            let cacheManager = MediaCacheManager.shared
            if let cachedURL = cacheManager.getAudioPreview(previewId: previewId) {
                print("📁 Воспроизвожу из MediaCacheManager: \(previewId)")
                playAudioFile(at: cachedURL)
                return
            }
        }
        
        print("❌ Не найден аудио файл для воспроизведения")
        isAudioPreviewPlaying = false
    }
    
    private func playAudioFile(at url: URL) {
        print("🎵 Воспроизвожу файл: \(url.lastPathComponent)")
        print("📍 Путь: \(url.path)")
        
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("❌ Файл не существует")
            isAudioPreviewPlaying = false
            return
        }
        
        guard let fileSize = getFileSize(url: url), fileSize > 1000 else {
            let actualSize = getFileSize(url: url) ?? 0
            print("❌ Файл пустой или поврежден: \(actualSize) байт")
            isAudioPreviewPlaying = false
            return
        }
        
        print("📊 Размер файла: \(fileSize) байт")
        
        do {
            let audioData = try Data(contentsOf: url)
            print("📦 Файл прочитан как Data: \(audioData.count) байт")
            
            if audioData.count < 1000 {
                print("❌ Данные слишком маленькие")
                isAudioPreviewPlaying = false
                return
            }
            
            audioPreviewPlayer?.stop()
            
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            audioPreviewPlayer = try AVAudioPlayer(data: audioData)
            audioPreviewPlayer?.prepareToPlay()
            audioPreviewPlayer?.play()
            
            isAudioPreviewPlaying = true
            
            print("✅ Воспроизведение начато!")
            print("   - Длительность: \(audioPreviewPlayer?.duration ?? 0) сек")
            
        } catch {
            print("❌ Ошибка воспроизведения: \(error.localizedDescription)")
            print("   - Код ошибки: \((error as NSError).code)")
            
            print("🔄 Пробую альтернативный способ воспроизведения...")
            playAudioAlternative(url: url)
        }
    }
    
    private func pauseAudioPreview() {
        print("⏸️ Пауза аудио превью")
        audioPreviewPlayer?.pause()
        isAudioPreviewPlaying = false
    }
    
    private func stopAudioPreview() {
        print("⏹️ Полная остановка аудио превью")
        audioPreviewPlayer?.stop()
        audioPreviewPlayer = nil
        isAudioPreviewPlaying = false
    }
    
//    private func sendMessageWithAllMedia() {
//        let messageText = textField.trimmingCharacters(in: .whitespacesAndNewlines)
//
//        let hasPhoto = selectedPhotoForPreview != nil || combinedPreviewPhoto != nil
//        let hasAudio = recordedAudioURL != nil
//        let hasText = !messageText.isEmpty
//
//        print("📨 Отправка сообщения:")
//        print("   - Текст: \(hasText ? "да (\(messageText))" : "нет")")
//        print("   - Фото: \(hasPhoto ? "да" : "нет")")
//        print("   - Аудио: \(hasAudio ? "да" : "нет")")
//
//        if let photo = selectedPhotoForPreview ?? combinedPreviewPhoto {
//            uploadPhotoAndSendMessage(
//                image: photo,
//                text: messageText,
//                audioURL: recordedAudioURL
//            )
//        }
//        else if let audioURL = recordedAudioURL {
//            sendMessage(
//                text: messageText.isEmpty ? "🎤 Аудио" : messageText,
//                voiceURL: audioURL.absoluteString
//            )
//        }
//        else if hasText {
//            sendMessage(text: messageText)
//        }
//
//        DispatchQueue.main.async {
//            self.textField = ""
//            withAnimation(.spring()) {
//                self.selectedPhotoForPreview = nil
//                self.combinedPreviewPhoto = nil
//                self.combinedPreviewAudioDuration = nil
//                self.isAudioPreviewPlaying = false
//            }
//            self.resetAudioRecording()
//        }
//    }
    
    private func sendMessageWithAudioOnly(
        text: String,
        audioURL: String,
        audioDuration: TimeInterval,
        tempId: String
    ) {
        sendMessage(
            text: text.isEmpty ? "🎤 Аудио" : text,
            voiceURL: audioURL
        )
    }
    
    private func sendMessageWithPhotoAndAudio(
        text: String,
        photoURL: String,
        audioURL: String,
        audioDuration: TimeInterval,
        tempId: String
    ) {
        print("📨 Отправляем сообщение с фото и аудио")
        print("   - Фото: \(photoURL)")
        print("   - Аудио: \(audioURL)")
        print("   - Текст: \(text)")
        
        sendMessage(
            text: text.isEmpty ? "📷 Фото + 🎤 Аудио" : text,
            photoURL: photoURL
        )
    }
    
    private var currentTriggerOffset: Int {
        return calculateTriggerOffset(totalMessages: messages.count)
    }
    
    func loadMessages(useCache: Bool = true, count: Int) {
        print("🌕🌕🌕🔄 Загрузка сообщений...")
        let currentUserId = viewModel.myidProffile
        guard !currentUserId.isEmpty && !viewModel.idUserhats.isEmpty else {
            print("❌ ID не определены!")
            return
        }
        
        let participants = [currentUserId, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        print("🔍 Chat ID: \(chatId)")
        
        if useCache, let cachedMessages = viewModel.preloadedMessages[chatId] {
            print("✅ Используем кэшированные сообщения: \(cachedMessages.count) шт.")
            
            let sortedMessages = cachedMessages.sorted { $0.timestamp < $1.timestamp }
            let allMessages = self.mergeMessages(
                serverMessages: sortedMessages,
                pendingMessages: Array(self.pendingMessages.values)
            )
            
            self.messages = allMessages
            print("✅ Всего сообщений: \(allMessages.count)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.loadMessagesFromServer(chatId: chatId, currentUserId: currentUserId, count: count)
            }
            
        } else {
            loadMessagesFromServer(chatId: chatId, currentUserId: currentUserId, count: count)
        }
    }
    
    private func loadMessagesFromServer(chatId: String, currentUserId: String, count: Int) {
        YandexDBManager.shared.getEncryptedMessages(
            chatId: chatId,
            user1: currentUserId,
            user2: viewModel.idUserhats,
            limit: 30
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let serverMessages):
                    print("✅ Получены новые сообщения: \(serverMessages.count) шт.")
                    
                    let sortedMessages = serverMessages.sorted { $0.timestamp < $1.timestamp }
                    self.messages = sortedMessages
                    
                    viewModel.preloadedMessages[chatId] = serverMessages.sorted { $0.timestamp < $1.timestamp }
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки: \(error)")
                }
            }
        }
    }
    
    func loadMessages(useCache: Bool = true) {
        print("🌕🌕🌕🔄 Загрузка сообщений...")
        let currentUserId = viewModel.myidProffile
        guard !currentUserId.isEmpty && !viewModel.idUserhats.isEmpty else {
            print("❌ ID не определены!")
            return
        }
        
        let participants = [currentUserId, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        print("🔍 Chat ID: \(chatId)")
        
        if useCache, let cachedMessages = viewModel.preloadedMessages[chatId] {
            print("✅ Используем кэшированные сообщения: \(cachedMessages.count) шт.")
            
            let sortedMessages = cachedMessages.sorted { $0.timestamp < $1.timestamp }
            let allMessages = self.mergeMessages(
                serverMessages: sortedMessages,
                pendingMessages: Array(self.pendingMessages.values)
            )
            
            self.messages = allMessages.sorted { $0.timestamp < $1.timestamp }
            print("✅ Всего сообщений: \(self.messages.count)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.loadMessagesFromServer(chatId: chatId, currentUserId: currentUserId, count: 30)
            }
            
        } else {
            loadMessagesFromServer(chatId: chatId, currentUserId: currentUserId, count: 30)
        }
    }
    
    private func mergeMessages(serverMessages: [Message], pendingMessages: [Message]) -> [Message] {
        var allMessages = serverMessages + pendingMessages
        return allMessages.sorted { $0.timestamp < $1.timestamp }
    }
    
    private func generateTempId() -> String {
        return "temp_\(UUID().uuidString)"
    }
    
    func sendMessage(text: String, photoURL: String? = nil, voiceURL: String? = nil) {
        let currentUserId = viewModel.myidProffile
        guard !currentUserId.isEmpty else {
            print("❌ Пользователь не авторизован")
            return
        }
        
        guard !viewModel.idUserhats.isEmpty else { return }
        
        let tempId = generateTempId()
        let tempMessage = Message(
            id: tempId,
            text: text,
            senderId: currentUserId,
            timestamp: Date(),
            isRead: false,
            reactions: nil,
            photoURL: photoURL,
            videoURL: nil,
            voiceURL: voiceURL,
            stickerURL: nil
        )
        
        DispatchQueue.main.async {
            var updatedMessages = self.messages + [tempMessage]
            updatedMessages.sort { $0.timestamp < $1.timestamp }
            
            self.messages = updatedMessages
            self.pendingMessages[tempId] = tempMessage
            self.textField = ""
        }
        
        let participants = [currentUserId, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        print("📨 Отправка сообщения:")
        print("   - Текст: \(text)")
        print("   - Фото: \(photoURL ?? "нет")")
        print("   - Аудио: \(voiceURL ?? "нет")")
        
        YandexDBManager.shared.sendEncryptedMessageToChat(
            receiverId: viewModel.idUserhats,
            text: text,
            photoURL: photoURL,
            voiceURL: voiceURL
        ) { success in
            DispatchQueue.main.async {
                if success {
                    print("✅ Сообщение успешно отправлено")
                    
                    YandexDBManager.shared.getEncryptedMessages(
                        chatId: chatId,
                        user1: currentUserId,
                        user2: viewModel.idUserhats,
                        limit: 30
                    ) { result in
                        DispatchQueue.main.async {
                            switch result {
                            case .success(let updatedMessages):
                                self.viewModel.preloadedMessages[chatId] = updatedMessages
                                self.messages = updatedMessages.sorted { $0.timestamp < $1.timestamp }
                                
                                self.scrollToBottomID = UUID()
                            case .failure(let error):
                                print("⚠️ Не удалось обновить сообщения: \(error)")
                            }
                        }
                    }
                    
                    self.viewModel.loadChats()
                    self.pendingMessages.removeValue(forKey: tempId)
                    
                } else {
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }
    
    func calculateApproximateContentHeight(messages: [Message]) -> CGFloat {
        guard !messages.isEmpty else { return 0 }
        
        let screenWidth = UIScreen.main.bounds.width
        
        let messageHorizontalPadding: CGFloat = 32
        let messageVerticalPadding: CGFloat = 40
        let spacingBetweenMessages: CGFloat = 8
        let bubbleMaxWidth = screenWidth * 0.65
        
        var totalHeight: CGFloat = 0
        
        for message in messages {
            let text = message.text
            
            let font = UIFont.systemFont(ofSize: 17)
            let averageLineHeight = font.lineHeight
            
            let textAvailableWidth = bubbleMaxWidth - 20
            
            let averageCharWidth: CGFloat = 9
            let charsPerLine = Int(textAvailableWidth / averageCharWidth)
            
            let lines = max(1, text.count / max(1, charsPerLine))
            let textHeight = CGFloat(lines) * averageLineHeight
            
            let messageHeight = textHeight + messageVerticalPadding
            
            totalHeight += messageHeight + spacingBetweenMessages
        }
        
        let extraPadding: CGFloat = 150
        let rez = totalHeight + extraPadding
        
        return rez * 0.9
    }
    
    private func markMessageAsFailed(_ tempId: String) {
        if let index = messages.firstIndex(where: { $0.id == tempId }) {
            print("⚠️ Сообщение не доставлено: \(tempId)")
        }
    }
    
    private func checkIfHasMoreMessages() {
        let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        hasMoreMessages = messages.count >= 10
        print("📊 В чате \(messages.count) сообщений, есть еще: \(hasMoreMessages)")
    }
    
    private func calculateAnchorMessageIndex(for scrollPosition: CGFloat) -> Int {
        let screenHeight = UIScreen.main.bounds.height
        let estimatedHeight = calculateApproximateContentHeight(messages: messages)
        
        let scrollPercent = scrollPosition / estimatedHeight
        
        let targetIndex = Int(CGFloat(messages.count) * scrollPercent)
        
        return max(0, min(targetIndex, messages.count - 1))
    }
    
    private func loadMoreMessagesForiOS17() {
        guard !isLoadingMore && hasMoreMessages else {
            print("⚠️ Загрузка заблокирована")
            return
        }
        
        print("=== 🔥 ЗАПРОС ПОДГРУЗКИ (iOS 17) ===")
        
        let anchorIndex = min(3, messages.count - 1)
        let anchorIdBeforeLoad = messages.count > 0 ? messages[anchorIndex].id : nil
        print("🎯 Сохраняем якорь: \(anchorIdBeforeLoad ?? "нет") на позиции \(anchorIndex)")
        
        isLoadingMore = true
        
        let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        let currentCount = messages.count
        let limit = 50
        
        YandexDBManager.shared.getEncryptedMessagesWithPagination(
            chatId: chatId,
            user1: participants[0],
            user2: participants[1],
            limit: limit,
            offset: currentCount
        ) { result in
            DispatchQueue.main.async {
                self.isLoadingMore = false
                
                switch result {
                case .success(let newMessages):
                    print("✅ Загружено еще \(newMessages.count) сообщений")
                    
                    if newMessages.isEmpty {
                        self.hasMoreMessages = false
                        print("📭 Больше нет сообщений для загрузки")
                    } else {
                        let sortedNewMessages = newMessages.sorted { $0.timestamp < $1.timestamp }
                        
                        UIView.performWithoutAnimation {
                            self.messages.insert(contentsOf: sortedNewMessages, at: 0)
                        }
                        
                        self.hasMoreMessages = newMessages.count == limit
                        print("📊 Теперь всего: \(self.messages.count) сообщений")
                        
                        self.viewModel.preloadedMessages[chatId] = self.messages
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки: \(error)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                        self.hasMoreMessages = true
                    }
                }
            }
        }
    }
    
    private func setupAudioPlayerObservation() {
        audioPlayerObservation?.invalidate()
        
        audioPlayerObservation = audioPreviewPlayer?.observe(\.isPlaying, options: [.new]) { player, change in
            DispatchQueue.main.async {
                self.isAudioPreviewPlaying = player.isPlaying
            }
        }
    }
    
    private func addTextReaction(to messageId: String, text: String) {
        let currentUserId = viewModel.myidProffile
        guard !currentUserId.isEmpty else {
            print("❌ Пользователь не авторизован")
            return
        }
        
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            var updatedMessage = messages[index]
            var updatedReactions = updatedMessage.reactions ?? [:]
            
            updatedReactions[currentUserId] = text
            
            updatedMessage.reactions = updatedReactions
            messages[index] = updatedMessage
        }
        
        activeReactionPickerMessageId = nil
        
        let participants = [currentUserId, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        YandexDBManager.shared.addReactionToEncryptedMessage(
            chatId: chatId,
            messageId: messageId,
            reaction: text
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    print("✅ Текстовая реакция успешно добавлена!")
                    if var cachedMessages = self.viewModel.preloadedMessages[chatId],
                       let cachedIndex = cachedMessages.firstIndex(where: { $0.id == messageId }) {
                        cachedMessages[cachedIndex] = self.messages.first(where: { $0.id == messageId }) ?? cachedMessages[cachedIndex]
                        self.viewModel.preloadedMessages[chatId] = cachedMessages
                    }
                case .failure(let error):
                    print("❌ Ошибка добавления текстовой реакции: \(error.localizedDescription)")
                    if let index = self.messages.firstIndex(where: { $0.id == messageId }) {
                        var updatedMessage = self.messages[index]
                        updatedMessage.reactions?.removeValue(forKey: currentUserId)
                        self.messages[index] = updatedMessage
                    }
                }
            }
        }
    }
    
    private func preloadAudioForVisibleMessages() {
        let messagesToPreload = Array(messages.suffix(10))
        
        for message in messagesToPreload {
            if let voiceURL = message.voiceURL, !voiceURL.isEmpty {
                MediaCacheManager.shared.downloadAudioIfNeeded(
                    messageId: message.id,
                    urlString: voiceURL
                ) { result in
                    switch result {
                    case .success:
                        print("✅ Аудио предзагружено: \(message.id)")
                    case .failure(let error):
                        print("❌ Ошибка предзагрузки аудио: \(error)")
                    }
                }
            }
        }
    }
    
    private func calculateTriggerOffset(totalMessages: Int) -> Int {
        switch totalMessages {
        case ..<10:   return 6
        case 10..<20: return 10
        case 20..<30: return 15
        case 30..<50: return 25
        case 50..<100: return 35
        default:       return 15
        }
    }
    
    private func refreshMessages() async {
        isRefreshing = true
        loadMessages(useCache: false, count: 30)
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        isRefreshing = false
    }
    
    private func loadAdditionalMessagesSilently(chatId: String, limit: Int = 20) {
        let participants = chatId.split(separator: "_").map(String.init)
        guard participants.count == 2 else { return }
        
        let currentCount = messages.count
        let offset = currentCount
        
        print("📱 Загружаем еще \(limit) сообщений (offset: \(offset))")
        
        YandexDBManager.shared.getEncryptedMessagesWithPagination(
            chatId: chatId,
            user1: participants[0],
            user2: participants[1],
            limit: limit,
            offset: offset
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let newMessages):
                    print("✅ Тихая загрузка: \(newMessages.count) сообщений")
                    
                    if newMessages.isEmpty {
                        print("📭 Больше нет сообщений")
                        self.hasMoreMessages = false
                        return
                    }
                    
                    let sortedNewMessages = newMessages.sorted { $0.timestamp < $1.timestamp }
                    
                    UIView.performWithoutAnimation {
                        self.messages = sortedNewMessages + self.messages
                    }
                    
                    if var cachedMessages = viewModel.preloadedMessages[chatId] {
                        cachedMessages = sortedNewMessages + cachedMessages
                        viewModel.preloadedMessages[chatId] = cachedMessages
                        print("📦 Кэш обновлен: \(cachedMessages.count) сообщений")
                    }
                    
                    self.hasMoreMessages = newMessages.count == limit
                    print("📊 Теперь всего: \(self.messages.count) сообщений, есть еще: \(self.hasMoreMessages)")
                    
                case .failure(let error):
                    print("❌ Ошибка тихой загрузки: \(error)")
                }
            }
        }
    }
    
    private func loadInitialMessages(limit: Int = 35) {
        let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        print("🔍 DEBUG: loadInitialMessages вызывается")
        
        YandexDBManager.shared.getEncryptedMessages(
            chatId: chatId,
            user1: participants[0],
            user2: participants[1],
            limit: limit
        ) { result in
            DispatchQueue.main.async {
                print("🔍 DEBUG: Ответ от YandexDBManager получен")
                
                switch result {
                case .success(let serverMessages):
                    print("✅ Начальная загрузка: \(serverMessages.count) сообщений")
                    
                    if serverMessages.isEmpty {
                        print("⚠️ Нет сообщений в ответе от сервера")
                        return
                    }
                    
                    let sortedMessages = serverMessages.sorted { $0.timestamp < $1.timestamp }
                    self.messages = sortedMessages
                    
                    viewModel.preloadedMessages[chatId] = serverMessages
                    self.hasMoreMessages = serverMessages.count >= limit
                    
                    print("📊 Загружено: \(serverMessages.count), есть еще: \(self.hasMoreMessages)")
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        self.scrollToBottomID = UUID()
                        print("🔧 Устанавливаем новый scrollToBottomID после загрузки")
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка начальной загрузки: \(error)")
                }
            }
        }
    }
    
    private func checkPhotoLibraryPermission() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        
        switch status {
        case .authorized, .limited:
            configureImagePicker()
            showImagePicker = true
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        self.configureImagePicker()
                        self.showImagePicker = true
                    } else {
                        self.showPhotoLibraryPermissionAlert = true
                    }
                }
            }
        default:
            showPhotoLibraryPermissionAlert = true
        }
    }
    
    private func configureImagePicker() {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .images
        config.selectionLimit = 1
        config.preferredAssetRepresentationMode = .current
        imagePickerConfiguration = config
    }
    
    private func sendMessageWithPhotoAndWait(text: String, photoURL: String, tempId: String) {
        print("📨 Отправляем сообщение с фото на сервер...")
        
        YandexDBManager.shared.sendEncryptedMessageToChat(
            receiverId: viewModel.idUserhats,
            text: text,
            photoURL: photoURL
        ) { success in
            DispatchQueue.main.async {
                if success {
                    print("✅ Сообщение отправлено на сервер")
                    
                    self.updateTempMessageWithPhoto(tempId: tempId, photoURL: photoURL)
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.loadMessagesFromServerAfterPhotoUpload(tempId: tempId)
                    }
                    
                } else {
                    print("❌ Ошибка отправки сообщения")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }
    
    private func loadMessagesFromServerAfterPhotoUpload(tempId: String) {
        print("🔄 Загружаем обновленные сообщения с сервера...")
        
        let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        YandexDBManager.shared.getEncryptedMessages(
            chatId: chatId,
            user1: viewModel.myidProffile,
            user2: viewModel.idUserhats,
            limit: 30
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let serverMessages):
                    print("✅ Получены обновленные сообщения: \(serverMessages.count) шт.")
                    
                    self.messages = serverMessages.sorted { $0.timestamp < $1.timestamp }
                    self.viewModel.preloadedMessages[chatId] = serverMessages
                    
                    self.pendingMessages.removeValue(forKey: tempId)
                    
                    print("✅ Чат обновлен, временное сообщение удалено")
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки: \(error)")
                }
            }
        }
    }
    
    private func uploadAndSendImage(_ image: UIImage) {
        let messageText = textField.trimmingCharacters(in: .whitespacesAndNewlines)
        let tempId = generateTempId()
        
        print("📤 Начинаю загрузку фото:")
        print("   - Мой ID: \(viewModel.myidProffile)")
        print("   - Текст: \(messageText)")
        
        DispatchQueue.main.async {
            let tempMessage = Message(
                id: tempId,
                text: messageText.isEmpty ? "📷 Фото" : messageText,
                senderId: viewModel.myidProffile,
                timestamp: Date(),
                isRead: false,
                reactions: nil,
                photoURL: nil
            )
            
            var updatedMessages = self.messages + [tempMessage]
            updatedMessages.sort { $0.timestamp < $1.timestamp }
            
            self.messages = updatedMessages
            self.pendingMessages[tempId] = tempMessage
            self.textField = ""
            self.scrollToBottomID = UUID()
        }
        
        let storage = ObjectStorageYandex()
        print("🔄 Загружаю фото в ObjectStorage под моим ID: \(viewModel.myidProffile)")
        storage.uploadImage(image, userId: viewModel.myidProffile) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let url):
                    print("✅ Фото загружено в ObjectStorage")
                    print("   - URL: \(url.absoluteString)")
                    print("   - Под пользователем: \(self.viewModel.myidProffile)")
                    
                    self.sendMessageWithPhotoAndWait(
                        text: messageText.isEmpty ? "📷 Фото" : messageText,
                        photoURL: url.absoluteString,
                        tempId: tempId
                    )
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки фото: \(error)")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }
    
    private func sendMessageWithPhoto(text: String, photoURL: String, tempId: String) {
        YandexDBManager.shared.sendEncryptedMessageToChat(
            receiverId: viewModel.idUserhats,
            text: text,
            photoURL: photoURL
        ) { success in
            DispatchQueue.main.async {
                if success {
                    print("✅ Сообщение с фото успешно отправлено")
                    
                    self.updateTempMessageWithPhoto(tempId: tempId, photoURL: photoURL)
                    
                    self.viewModel.loadChats()
                    
                } else {
                    print("❌ Ошибка отправки сообщения с фото")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }
    
    private func updateTempMessageWithPhoto(tempId: String, photoURL: String) {
        if let index = messages.firstIndex(where: { $0.id == tempId }) {
            let currentMessage = messages[index]
            let updatedMessage = Message(
                id: currentMessage.id,
                text: currentMessage.text,
                senderId: currentMessage.senderId,
                timestamp: currentMessage.timestamp,
                isRead: currentMessage.isRead,
                reactions: currentMessage.reactions,
                photoURL: photoURL
            )
            
            messages[index] = updatedMessage
            print("✅ Временное сообщение обновлено с photoURL")
        }
    }
    
    private func calculateTextHeight() -> CGFloat {
        let font = UIFont.systemFont(ofSize: 17)
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let size = (textField as NSString).boundingRect(
            with: CGSize(width: UIScreen.main.bounds.width - 90, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: attributes,
            context: nil
        ).size
        return size.height + 25
    }
    
    func markMessagesAsRead() async {
        let currentUserId = viewModel.myidProffile
        guard !currentUserId.isEmpty else { return }
        guard !viewModel.idUserhats.isEmpty else { return }
        
        let participants = [currentUserId, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        YandexDBManager.shared.markMessagesAsRead(
            chatId: chatId,
            userId: currentUserId
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    print("✅ Сообщения помечены как прочитанные")
                    
                    if var cachedMessages = self.viewModel.preloadedMessages[chatId] {
                        for i in 0..<cachedMessages.count {
                            if cachedMessages[i].senderId != currentUserId {
                                let updatedMessage = Chats.Message(
                                    id: cachedMessages[i].id,
                                    text: cachedMessages[i].text,
                                    senderId: cachedMessages[i].senderId,
                                    timestamp: cachedMessages[i].timestamp,
                                    isRead: true,
                                    reactions: cachedMessages[i].reactions,
                                    photoURL: cachedMessages[i].photoURL,
                                    videoURL: cachedMessages[i].videoURL,
                                    voiceURL: cachedMessages[i].voiceURL,
                                    stickerURL: cachedMessages[i].stickerURL
                                )
                                cachedMessages[i] = updatedMessage
                            }
                        }
                        self.viewModel.preloadedMessages[chatId] = cachedMessages
                        print("📦 Локальный кэш обновлен для чата \(chatId)")
                    }
                    
                    for i in 0..<self.messages.count {
                        if self.messages[i].senderId != currentUserId {
                            let updatedMessage = Chats.Message(
                                id: self.messages[i].id,
                                text: self.messages[i].text,
                                senderId: self.messages[i].senderId,
                                timestamp: self.messages[i].timestamp,
                                isRead: true,
                                reactions: self.messages[i].reactions,
                                photoURL: self.messages[i].photoURL,
                                videoURL: self.messages[i].videoURL,
                                voiceURL: self.messages[i].voiceURL,
                                stickerURL: self.messages[i].stickerURL
                            )
                            self.messages[i] = updatedMessage
                        }
                    }
                    
                    print("🔄 Проверяем остались ли непрочитанные в других чатах...")
                    self.viewModel.checkForNewMessagesAfterMarkingAsRead(chatId: chatId)
                    
                case .failure(let error):
                    print("❌ Ошибка пометки сообщений: \(error)")
                }
            }
        }
    }
    
    func addReaction(to messageId: String, reaction: String) {
        let currentUserId = viewModel.myidProffile
        guard !currentUserId.isEmpty else {
            print("❌ Пользователь не авторизован")
            return
        }
        
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            var updatedMessage = messages[index]
            var updatedReactions = updatedMessage.reactions ?? [:]
            
            if updatedReactions[currentUserId] == reaction {
                updatedReactions.removeValue(forKey: currentUserId)
            } else {
                updatedReactions[currentUserId] = reaction
            }
            
            updatedMessage.reactions = updatedReactions
            messages[index] = updatedMessage
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            }
        }
        
        activeReactionPickerMessageId = nil
        
        let participants = [currentUserId, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        YandexDBManager.shared.addReactionToEncryptedMessage(
            chatId: chatId,
            messageId: messageId,
            reaction: reaction
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    print("✅😸😸😸😸😸 Реакция успешно добавлена!")
                    if var cachedMessages = self.viewModel.preloadedMessages[chatId],
                       let cachedIndex = cachedMessages.firstIndex(where: { $0.id == messageId }) {
                        cachedMessages[cachedIndex] = self.messages.first(where: { $0.id == messageId }) ?? cachedMessages[cachedIndex]
                        self.viewModel.preloadedMessages[chatId] = cachedMessages
                    }
                case .failure(let error):
                    print("❌👺👺👺 Ошибка добавления реакции: \(error.localizedDescription)")
                    if let index = self.messages.firstIndex(where: { $0.id == messageId }) {
                        var updatedMessage = self.messages[index]
                        updatedMessage.reactions?.removeValue(forKey: currentUserId)
                        self.messages[index] = updatedMessage
                    }
                }
            }
        }
    }
    
    private func rollbackReaction(messageId: String, userId: String) {
        if let index = messages.firstIndex(where: { $0.id == messageId }) {
            var updatedMessage = messages[index]
            updatedMessage.reactions?.removeValue(forKey: userId)
            messages[index] = updatedMessage
        }
        pendingReactions[messageId]?.removeValue(forKey: userId)
    }
    
    
    //MARK: видео
    // Добавляем метод запроса разрешения на камеру:
    private func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    requestMicrophonePermission()
                } else {
                    showCameraPermissionAlert = true
                }
            }
        }
    }

    private func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    showVideoRecorder = true
                } else {
                    showMicrophonePermissionAlert = true
                }
            }
        }
    }
    
    // для обработки записанного видео:
    private func handleVideoRecorded(videoURL: URL, thumbnail: UIImage?, duration: TimeInterval) {
        let messageText = "📹 Видео"
        let tempId = generateTempId()
        
        print("🎬 Начинаю процесс отправки видео...")
        print("   - Длительность: \(duration) секунд")
        print("   - Временный файл: \(videoURL.path)")
        
        // 1. Создаем временное сообщение СРАЗУ
        DispatchQueue.main.async {
            let tempMessage = Message(
                id: tempId,
                text: messageText,
                senderId: self.viewModel.myidProffile,
                timestamp: Date(),
                isRead: false,
                reactions: nil,
                photoURL: nil,
                videoURL: nil, // Будет установлено позже
                voiceURL: nil,
                stickerURL: nil
            )
            
            // Добавляем в UI
            var updatedMessages = self.messages + [tempMessage]
            updatedMessages.sort { $0.timestamp < $1.timestamp }
            
            self.messages = updatedMessages
            self.pendingMessages[tempId] = tempMessage
            
            self.scrollToBottomID = UUID()
            print("✅ Временное сообщение создано: \(tempId)")
        }
        
        // 2. ПАРАЛЛЕЛЬНО начинаем загрузку
        let storage = ObjectStorageYandex()
        
        // Пропускаем генерацию превью! Сразу сжимаем
        print("🎬 Сжимаю видео...")
        storage.compressVideoTo480p(videoURL) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let compressedURL):
                    print("✅ Видео сжато, загружаю в облако...")
                    
                    storage.uploadVideo(compressedURL, userId: self.viewModel.myidProffile) { uploadResult in
                        DispatchQueue.main.async {
                            switch uploadResult {
                            case .success(let remoteURL):
                                print("✅ Видео загружено: \(remoteURL.absoluteString)")
                                
                                // 3. Отправляем сообщение с полученной ссылкой
                                self.sendVideoMessage(
                                    text: messageText,
                                    videoURL: remoteURL.absoluteString,
                                    tempId: tempId
                                )
                                
                                // Очищаем временные файлы
                                try? FileManager.default.removeItem(at: compressedURL)
                                try? FileManager.default.removeItem(at: videoURL)
                                
                            case .failure(let error):
                                print("❌ Ошибка загрузки видео: \(error)")
                                self.markMessageAsFailed(tempId)
                            }
                        }
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка сжатия видео: \(error)")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }

    // Обновляем метод sendMessageWithAllMedia для поддержки видео:
    private func sendMessageWithAllMedia() {
        let messageText = textField.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let hasPhoto = selectedPhotoForPreview != nil || combinedPreviewPhoto != nil
        let hasAudio = recordedAudioURL != nil
        let hasVideo = recordedVideoURL != nil
        let hasText = !messageText.isEmpty
        
        print("📨 Отправка сообщения:")
        print("   - Текст: \(hasText ? "да (\(messageText))" : "нет")")
        print("   - Фото: \(hasPhoto ? "да" : "нет")")
        print("   - Аудио: \(hasAudio ? "да" : "нет")")
        print("   - Видео: \(hasVideo ? "да" : "нет")")
        
        if let videoURL = recordedVideoURL {
            uploadVideoAndSendMessage(
                videoURL: videoURL,
                thumbnail: videoPreviewThumbnail,
                duration: recordedVideoDuration,
                text: messageText
            )
        }
        else if let photo = selectedPhotoForPreview ?? combinedPreviewPhoto {
            uploadPhotoAndSendMessage(
                image: photo,
                text: messageText,
                audioURL: recordedAudioURL
            )
        }
        else if let audioURL = recordedAudioURL {
            sendMessage(
                text: messageText.isEmpty ? "🎤 Аудио" : messageText,
                voiceURL: audioURL.absoluteString
            )
        }
        else if hasText {
            sendMessage(text: messageText)
        }
        
        // Очистка после отправки
        DispatchQueue.main.async {
            self.textField = ""
            withAnimation(.spring()) {
                self.selectedPhotoForPreview = nil
                self.combinedPreviewPhoto = nil
                self.combinedPreviewAudioDuration = nil
                self.recordedVideoURL = nil
                self.videoPreviewThumbnail = nil
                self.isAudioPreviewPlaying = false
            }
            self.resetAudioRecording()
        }
    }

// отправка смс с видео
    private func sendVideoMessage(text: String, videoURL: String, tempId: String) {
        YandexDBManager.shared.sendEncryptedMessageToChat(
            receiverId: viewModel.idUserhats,
            text: text,
            videoURL: videoURL
        ) { success in
            DispatchQueue.main.async {
                if success {
                    print("✅ Сообщение с видео отправлено!")
                    
                    // Обновляем временное сообщение
                    self.updateTempMessageWithVideo(tempId: tempId, videoURL: videoURL)
                    
                    // Загружаем свежие сообщения
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        self.loadMessagesFromServerAfterVideoUpload(tempId: tempId)
                    }
                    
                } else {
                    print("❌ Ошибка отправки сообщения")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }
    
    private func uploadVideoAndSendMessage(videoURL: URL, thumbnail: UIImage?, duration: TimeInterval, text: String) {
        let tempId = generateTempId()
        let messageText = text.isEmpty ? "📹 Видео" : text
        
        // Создаем временное сообщение
        DispatchQueue.main.async {
            let tempMessage = Message(
                id: tempId,
                text: messageText,
                senderId: viewModel.myidProffile,
                timestamp: Date(),
                isRead: false,
                reactions: nil,
                videoURL: nil // Будет установлено после загрузки
            )
            
            var updatedMessages = self.messages + [tempMessage]
            updatedMessages.sort { $0.timestamp < $1.timestamp }
            
            self.messages = updatedMessages
            self.pendingMessages[tempId] = tempMessage
            self.textField = ""
            
            withAnimation(.spring()) {
                self.recordedVideoURL = nil
                self.videoPreviewThumbnail = nil
            }
            
            self.scrollToBottomID = UUID()
        }
        
        // Сжимаем и загружаем видео
        let storage = ObjectStorageYandex()
        
        print("🎬 Начинаю сжатие и загрузку видео...")
        
        // 🔥 ИСПРАВЛЕНО: Используем правильное имя метода
        storage.compressVideoTo480p(videoURL) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let compressedURL):
                    print("✅ Видео сжато, начинаю загрузку в облако...")
                    
                    // 🔥 ИСПРАВЛЕНО: Используем правильный метод загрузки
                    storage.uploadVideo(compressedURL, userId: self.viewModel.myidProffile) { uploadResult in
                        DispatchQueue.main.async {
                            switch uploadResult {
                            case .success(let remoteURL):
                                print("✅ Видео загружено в ObjectStorage: \(remoteURL.absoluteString)")
                                
                                // Отправляем сообщение с ссылкой на видео
                                self.sendMessageWithVideoAndWait(
                                    text: messageText,
                                    videoURL: remoteURL.absoluteString,
                                    tempId: tempId
                                )
                                
                                // Очищаем временный файл
                                try? FileManager.default.removeItem(at: compressedURL)
                                
                            case .failure(let error):
                                print("❌ Ошибка загрузки видео: \(error)")
                                self.markMessageAsFailed(tempId)
                            }
                        }
                    }
                    
                case .failure(let error):
                    print("❌ Ошибка сжатия видео: \(error)")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }
    
    private func sendMessageWithVideoAndWait(text: String, videoURL: String, tempId: String) {
        print("📨 Отправляем сообщение с видео на сервер...")
        
        YandexDBManager.shared.sendEncryptedMessageToChat(
            receiverId: viewModel.idUserhats,
            text: text,
            videoURL: videoURL
        ) { success in
            DispatchQueue.main.async {
                if success {
                    print("✅ Сообщение с видео отправлено на сервер")
                    
                    self.updateTempMessageWithVideo(tempId: tempId, videoURL: videoURL)
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.loadMessagesFromServerAfterVideoUpload(tempId: tempId)
                    }
                    
                } else {
                    print("❌ Ошибка отправки сообщения с видео")
                    self.markMessageAsFailed(tempId)
                }
            }
        }
    }

    private func updateTempMessageWithVideo(tempId: String, videoURL: String) {
        if let index = messages.firstIndex(where: { $0.id == tempId }) {
            let currentMessage = messages[index]
            let updatedMessage = Message(
                id: currentMessage.id,
                text: currentMessage.text,
                senderId: currentMessage.senderId,
                timestamp: currentMessage.timestamp,
                isRead: currentMessage.isRead,
                reactions: currentMessage.reactions,
                photoURL: currentMessage.photoURL,
                videoURL: videoURL, // <-- Устанавливаем videoURL
                voiceURL: currentMessage.voiceURL,
                stickerURL: currentMessage.stickerURL
            )
            
            messages[index] = updatedMessage
            print("✅ Временное сообщение обновлено с videoURL")
        }
    }

    private func loadMessagesFromServerAfterVideoUpload(tempId: String) {
        print("🔄 Загружаем обновленные сообщения с сервера...")
        
        let participants = [viewModel.myidProffile, viewModel.idUserhats].sorted()
        let chatId = participants.joined(separator: "_")
        
        YandexDBManager.shared.getEncryptedMessages(
            chatId: chatId,
            user1: viewModel.myidProffile,
            user2: viewModel.idUserhats,
            limit: 30
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let serverMessages):
                    print("✅ Получены обновленные сообщения: \(serverMessages.count) шт.")
                    
                    // Обновляем сообщения
                    self.messages = serverMessages.sorted { $0.timestamp < $1.timestamp }
                    self.viewModel.preloadedMessages[chatId] = serverMessages
                    
                    // Удаляем временное сообщение
                    self.pendingMessages.removeValue(forKey: tempId)
                    
                    print("✅ Чат обновлен, временное сообщение удалено")
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки: \(error)")
                }
            }
        }
    }
    
    private func requestCameraPermissionForOverlay() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted {
                    AVAudioSession.sharedInstance().requestRecordPermission { audioGranted in
                        DispatchQueue.main.async {
                            if audioGranted {
                                showVideoRecorderOverlay = true
                            } else {
                                showMicrophonePermissionAlert = true
                            }
                        }
                    }
                } else {
                    showCameraPermissionAlert = true
                }
            }
        }
    }
    
    
}  /// конец chat





struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .images
        config.selectionLimit = 1
        config.preferredAssetRepresentationMode = .current
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            
            guard let provider = results.first?.itemProvider,
                  provider.canLoadObject(ofClass: UIImage.self) else { return }
            
            provider.loadObject(ofClass: UIImage.self) { image, error in
                DispatchQueue.main.async {
                    self.parent.image = image as? UIImage
                }
            }
        }
    }
}

extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct PhotoPickerView: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .images
        config.selectionLimit = 1
        config.preferredAssetRepresentationMode = .current
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPickerView
        
        init(_ parent: PhotoPickerView) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            
            guard let provider = results.first?.itemProvider,
                  provider.canLoadObject(ofClass: UIImage.self) else {
                parent.dismiss()
                return
            }
            
            provider.loadObject(ofClass: UIImage.self) { image, error in
                DispatchQueue.main.async {
                    self.parent.selectedImage = image as? UIImage
                    self.parent.dismiss()
                }
            }
        }
    }
}

import Photos
// для сох видео в галю
extension Chats {
    private func saveVideoToGallery(url: URL, completion: @escaping (Bool, String?) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            switch status {
            case .authorized, .limited:
                // Проверяем, существует ли файл
                guard FileManager.default.fileExists(atPath: url.path) else {
                    DispatchQueue.main.async {
                        completion(false, "Файл не найден")
                    }
                    return
                }
                
                // Сохраняем видео в галерею
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
                }) { success, error in
                    DispatchQueue.main.async {
                        if success {
                            completion(true, nil)
                        } else {
                            completion(false, error?.localizedDescription ?? "Неизвестная ошибка")
                        }
                    }
                }
                
            case .denied, .restricted:
                DispatchQueue.main.async {
                    completion(false, "Доступ к фото запрещен")
                }
                
            case .notDetermined:
                DispatchQueue.main.async {
                    completion(false, "Необходимо разрешение для сохранения в галерею")
                }
                
            @unknown default:
                DispatchQueue.main.async {
                    completion(false, "Неизвестная ошибка доступа")
                }
            }
        }
    }
}
extension Chats {
    private func saveVideoFromMessage(message: Message) {
        // Получаем URL видео из сообщения
        guard let videoURLString = message.videoURL,
              !videoURLString.isEmpty else {
            // Показываем алерт об ошибке
            return
        }
        
        // Загружаем видео если его нет в кэше
        if let cachedVideoURL = MediaCacheManager.shared.getVideo(for: message.id, mediaURL: videoURLString) {
            // Видео уже в кэше - сохраняем
            saveVideoToGallery(url: cachedVideoURL) { success, errorMessage in
                DispatchQueue.main.async {
                    if success {
                        // Показать уведомление об успехе
                        print("✅ Видео сохранено в галерею")
                    } else {
                        // Показать ошибку
                        print("❌ Ошибка сохранения: \(errorMessage ?? "неизвестно")")
                    }
                }
            }
        } else {
            // Сначала загружаем видео, потом сохраняем
            guard let userId = extractUserId(from: videoURLString),
                  let videoUUID = extractVideoUUID(from: videoURLString) else {
                return
            }
            
            let storage = ObjectStorageYandex()
            
            storage.downloadVideo(videoUUID: videoUUID, userId: userId) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let url):
                        // Сохраняем в кэш для будущего использования
                        let asset = AVAsset(url: url)
                        let duration = CMTimeGetSeconds(asset.duration)
                        let thumbnail = self.generateVideoThumbnail(from: url)
                        
                        MediaCacheManager.shared.saveVideo(
                            url,
                            messageId: message.id,
                            mediaURL: videoURLString,
                            duration: duration,
                            thumbnail: thumbnail
                        )
                        
                        // Теперь сохраняем в галерею
                        self.saveVideoToGallery(url: url) { success, errorMessage in
                            DispatchQueue.main.async {
                                if success {
                                    print("✅ Видео сохранено в галерею")
                                } else {
                                    print("❌ Ошибка сохранения: \(errorMessage ?? "неизвестно")")
                                }
                            }
                        }
                        
                    case .failure(let error):
                        print("❌ Ошибка загрузки видео: \(error)")
                    }
                }
            }
        }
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
    
    private func generateVideoThumbnail(from url: URL) -> UIImage? {
        let asset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        
        let time = CMTime(seconds: 0.5, preferredTimescale: 600)
        
        do {
            let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
            return UIImage(cgImage: cgImage)
        } catch {
            print("❌ Ошибка генерации превью видео: \(error)")
            return nil
        }
    }
}
