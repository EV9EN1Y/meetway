//
//  listAllMyChats.swift
//  IVAARO
//
//  Created by Евгений Черников on 23.05.2025.
//

import SwiftUI
import FirebaseFirestore
import LocalAuthentication

struct listAllMyChats: View {
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
   
    
    var body: some View {
        ZStack(alignment: .top) {  // Выравнивание по верхнему краю
            VStack {
                /// Основной контент
                Text("Мои чаты")
                    .font(.title)
                    .padding(.top, 50)  // Отступ для кнопки назад
                
//                if viewModel.isLoadingChats {
//                    ProgressView()
//                        .padding()
//                    Spacer()
//                } else if viewModel.chats.isEmpty {
//                    Text("У вас пока нет чатов")
//                        .foregroundColor(.gray)
//                        .padding()
//                    Spacer()
//                } else {
                
                if viewModel.chats.isEmpty {
                                    Text("У вас пока нет чатов")
                                        .foregroundColor(.gray)
                                        .padding()
                                    Spacer()
                } else {
                
                    List {
                        ForEach(viewModel.chats) { chat in
                            let participants = [viewModel.myidProffile, chat.otherUserId].sorted()
                            let chatId = participants.joined(separator: "_")
                            
                            ChatRow(chat: chat, userInfo: viewModel.chatUsersInfo[chat.otherUserId])
                                .overlay(
                                    // 🔥 Индикатор загрузки сообщений
                                    Group {
                                        if viewModel.isLoadingMessages[chatId] == true {
                                            ProgressView()
                                                .scaleEffect(0.7)
                                        }
                                    }
                                )
                                .onTapGesture {
                                    viewModel.idUserhats = chat.otherUserId
                                    
                                    // 🔥 ПРОВЕРЯЕМ ЕСТЬ ЛИ УЖЕ СООБЩЕНИЯ
                                    if let messages = viewModel.preloadedMessages[chatId], !messages.isEmpty {
                                        print("✅ Переход с предзагруженными сообщениями")
                                    } else {
                                        print("⚠️ Сообщения еще не загружены, будет задержка")
                                    }
                                    
                                    router.navigateTo(.Chats)
                                }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
                
                Spacer()
            }
            .navigationBarHidden(true)
            
            
            // Кнопка "Назад" в верхнем левом углу
            HStack {
                Button(action: {
                    router.navigateBack()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                        Text("Назад")
                            .font(.system(size: 17))
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen)
                }
                .padding(.leading, 16)
                .padding(.top, UIApplication.shared.windows.first?.safeAreaInsets.top ?? 0 + 8)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        
        
        .addSwipeBackGesture {  // свайп
            router.navigateBack()
            // dismiss() //закр экран
        }
        .edgesIgnoringSafeArea(.top)  // Игнорируем safe area сверху
        .onAppear {
            
            
            
            // ВНИМАНИЕ ❌
            
            //  закомментировал authenticateUser в учебных целях - нужно расскоментить чтобы работало
            
            // ⚠️ ⚠️ ⚠️  это функция - требует дополнительно Face ID / Touch ID
            authenticateUser { isAuthenticated in
                if isAuthenticated {
                    print("✅ Доступ разрешен")
                    
                } else {
                    print("❌ Доступ запрещен - выкидываю обратно на главный экран")
                    router.navigateTo(.FirstScrin)
                }
            }
            
            
            
         //   router.navigateTo(.FirstScrin)
            
            
            
            
                  // 🔥
                  if !viewModel.myidProffile.isEmpty {
          //            viewModel.loadChats() //loadUserChats() // эту функцию я же удалил из viewModel
                //      viewModel.startChatPolling() // Запускаем polling
                  }
            
            
            
            // 🔥 ПРОВЕРЯЕМ ЕСТЬ ЛИ НЕПРОЧИТАННЫЕ
               var hasUnread = false
               for (_, messages) in viewModel.preloadedMessages {
                   if messages.contains(where: { !$0.isRead && $0.senderId != viewModel.myidProffile }) {
                       hasUnread = true
                       break
                   }
               }
               
               // 🔥 ЕСЛИ ВСЕ ПРОЧИТАНЫ - СБРАСЫВАЕМ БЕЙДЖ в 0
               if !hasUnread {
                   DispatchQueue.main.async {
                       UIApplication.shared.applicationIconBadgeNumber = 0
                       print("🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️ Все прочитано, бейдж = 0")
                   }
               }
            
            
            
              }
              .onDisappear {
                  // 🔥
               //   viewModel.stopChatPolling() // Останавливаем polling
              }
    }
    
    // функция которая требует Face ID / Touch ID
    
    func authenticateUser(completion: @escaping (Bool) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Пожалуйста, авторизуйтесь для доступа к приложению"
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
                DispatchQueue.main.async {
                    if success {
                        print("✅ Аутентификация успешна!")
                        completion(true)
                    } else {
                        print("❌ Ошибка: \(authError?.localizedDescription ?? "Unknown error")")
                        // показать аллеертик
                        completion(false)
                    }
                }
            }
        } else {
            print("❌ Биометрия не настроена")
            // показать аллеертик
            completion(false)
        }
    }

}



struct Chat: Identifiable {
    let id: String
    let participants: [String]
    var lastMessage: String
    let timestamp: Date
    let otherUserId: String
    
    init?(document: QueryDocumentSnapshot, myUserId: String) {
        let data = document.data()
        
        guard let participants = data["participants"] as? [String],
              participants.count >= 1,
              let lastMessage = data["lastMessage"] as? String,
              let timestamp = data["timestamp"] as? Timestamp else {
            return nil
        }
        
        self.id = document.documentID
        self.participants = participants
        self.lastMessage = lastMessage
        self.timestamp = timestamp.dateValue()
        
        if participants.count == 1 {
            self.otherUserId = participants[0]
        } else {
            self.otherUserId = participants.first { $0 != myUserId } ?? participants[0]
        }
    }
    
    // 🔥 ИСПРАВЛЕННЫЙ инициализатор для Yandex данных
    init?(fromYandexData data: [String: Any], myUserId: String) {
        guard let id = data["id"] as? String,
              let participants = data["participants"] as? [String],
              let lastMessage = data["lastMessage"] as? String,
              let timestampString = data["timestamp"] as? String else {
            print("❌ Не удалось распарсить данные чата")
            return nil
        }
        
        // 🔥 ИСПРАВЛЕНИЕ: Объявляем timestamp и парсим дату
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        var timestamp: Date
        
        if let parsedDate = dateFormatter.date(from: timestampString) {
            timestamp = parsedDate
        } else {
            // 🔥 Альтернативный парсинг если основной не сработал
            let fallbackFormatter = ISO8601DateFormatter()
            if let fallbackDate = fallbackFormatter.date(from: timestampString) {
                timestamp = fallbackDate
            } else {
                print("❌ Не удалось распарсить дату: \(timestampString)")
                // 🔥 ИЛИ используй текущую дату как запасной вариант
                timestamp = Date()
                print("⚠️ Используем текущую дату как запасной вариант")
            }
        }
        
        // нужно раскодировать это сообщение
        
        
        self.id = id
        self.participants = participants
        self.lastMessage = lastMessage
        self.timestamp = timestamp
        
        // Логика для определения otherUserId
        if participants.count == 1 {
            self.otherUserId = participants[0]
        } else {
            self.otherUserId = participants.first { $0 != myUserId } ?? participants[0]
        }
        
        print("✅ Chat создан успешно:")
        print("   - id: \(id)")
        print("   - otherUserId: \(self.otherUserId)")
        print("   - lastMessage: \(lastMessage)")
        print("   - timestamp: \(timestamp)")
    }
    
    
}

struct ChatRow: View {
    var chat: Chat
    let userInfo: (name: String, profession: String, profession2: String, language: String, country: String, avatarURL: String, rating: String, nickName: String, ratingAllInfo: [String : String])?
    
    @EnvironmentObject var viewModel: ViewModel
    let storage = ObjectStorageYandex()
    @State private var avatarImage: UIImage? = nil
    @State private var decryptedMessage: String? = nil
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            
            /// АВАТАРКА
            
            if let avatarImage = avatarImage {
                Image(uiImage: avatarImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 70)
                    .clipShape(Circle())
                
                
            } else {
                
                
                Circle()
                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
                    .frame(width: 70, height: 70)
                    .onAppear {
                        
                        if userInfo?.avatarURL == nil {
                            if !viewModel.myidProffile.isEmpty {
                             //   viewModel.loadChats() //loadUserChats() // эта функция ведь удалена
                            }
                        }

                        let userId = chat.otherUserId
                        
                        storage.downloadImage( photoUUID: userInfo?.avatarURL ?? "", userId: userId ) { result in
                            DispatchQueue.main.async {
                                switch result {
                                case .success(let image):
                                    self.avatarImage = image
                                    viewModel.loadedImagesAvatarChats[userId] = image
                                    print("--------------------------------------------------------------------\(viewModel.loadedImagesAvatarChats.count)=-=-=-=")
                                case .failure(let error):
                                    print("Ошибка загрузки фото аватара: ")
                                    self.avatarImage = nil
                                }
                            }
                        }
                    }
            }
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(userInfo?.name ?? "Пользователь")
                        .foregroundStyle(.black)
                        .font(.headline)
                    
                    Spacer()
                    
                    Text(userInfo?.profession2 ?? "Профессия")
                        .foregroundStyle(.black)
                        .font(.subheadline)
                }
                
                HStack {
                    Text(decryptedMessage ?? chat.lastMessage)
                        .lineLimit(1)
                        .foregroundStyle(.gray)
                        .font(.caption)
                    
                    Spacer()
                    
                    Text(userInfo?.country ?? "")
                        .lineLimit(1)
                        .foregroundStyle(.gray)
                        .font(.caption)
                }
                .onAppear { // расшифровка
                    print("зашифрованное = \(chat.lastMessage)")
                    
                    
                    if let decrypted = MessageCryptoManager.decryptMessage(
                        chat.lastMessage,
                        chatBetween: viewModel.myidProffile,
                        and: chat.otherUserId
                    ) {
                        self.decryptedMessage = decrypted
                        print("РАЗшифрованное = \(decrypted)")
                    } else {
                        print("❌ Не удалось расшифровать сообщение")
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
}

