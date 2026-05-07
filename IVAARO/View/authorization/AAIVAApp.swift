//
//  AAIVAApp.swift
//  AAIVA
//
//  Created by Евгений Черников on 17.03.2025.
//


import AWSS3
import SwiftUI
import UIKit
import FirebaseMessaging
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import UserNotifications
import YandexLoginSDK
import AVFAudio


import TrustKit
import CommonCrypto

class AppDelegate: NSObject, UIApplicationDelegate, MessagingDelegate, UNUserNotificationCenterDelegate {
    
    let g001: [UInt8] = [153, 202, 238, 252, 209, 229, 249, 197, 225, 193, 250, 202, 204, 255, 254, 218, 210, 194, 237, 198, 242, 206, 233, 248, 154, 234, 237, 128, 146, 219, 197, 217, 250, 221, 223, 155, 229, 152, 207, 157, 238, 249, 159, 150]
    
    let g000: [UInt8] = [232, 158, 128, 199, 219, 241, 156, 197, 200, 253, 193, 230, 147, 242, 154, 238, 157, 201, 128, 207, 237, 255, 255, 153, 195, 210, 195, 232, 204, 220, 228, 211, 249, 199, 229, 146, 157, 253, 232, 194, 225, 198, 250, 150]
    
    let g002: [UInt8] = [232, 193, 232, 192, 232, 209, 199, 201, 207, 197, 201, 207, 200, 202, 204, 154, 209, 216, 216, 248, 237, 156, 219, 241, 159, 237, 225, 195, 209, 210, 219, 154, 211, 252, 228, 153, 252, 228, 222, 226, 220, 241, 204, 150]
    
    let g003: [UInt8] = [242, 158, 248, 231, 228, 239, 205, 204, 242, 226, 132, 223, 128, 241, 158, 128, 205, 239, 231, 204, 146, 195, 255, 252, 211, 159, 237, 202, 196, 220, 217, 236, 198, 199, 153, 147, 152, 239, 207, 255, 225, 236, 220, 150]
    
    let u01: [UInt8] = [202, 219, 194, 133, 210, 202, 197, 207, 206, 211, 133, 217, 222] // api.yandex.ru
    let u02: [UInt8] = [216, 223, 196, 217, 202, 204, 206, 133, 210, 202, 197, 207, 206, 211, 200, 199, 196, 222, 207, 133, 197, 206, 223] // storage.yandexcloud.net
    let u03: [UInt8] = [205, 222, 197, 200, 223, 194, 196, 197, 216, 133, 210, 202, 197, 207, 206, 211, 200, 199, 196, 222, 207, 133, 197, 206, 223] // просто для учебы - functions.yandexcloud.net
    
    func drt(_ bytes: [UInt8], key: UInt8 = 0xAB) -> String {
        let decoded = bytes.map { $0 ^ key }
        return String(decoding: decoded, as: UTF8.self)
    }
    
    // MARK: - Инициализация
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        print("🚀 AppDelegate: Начало настройки приложения")
        
#if DEBUG
        print("✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅ Сборка в DEBUG режиме")
#else
        print("⚠️⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ ⚠️ Сборка в RELEASE/AdHoc режиме")
        print("⚠️ Канал уведомлений настроен для Development!")
        print("⚠️ Push не будут приходить в этой конфигурации")
#endif
        
        print("🎯🎯🎯🎯🎯🎯🎯🎯🎯🎯🎯🎯🎯 ТЕКУЩИЙ BUNDLE ID: \(Bundle.main.bundleIdentifier ?? "НЕ НАЙДЕН")")
        
        
        // ---------------------
        
        //  ❌ ВНИМАНИЕ ❌❌❌❌❌❌❌❌❌❌
        
        
        
        // ДЕТЕКЦИЯ ДЖЕЙЛ-БРЕЙКА ⚠️ ⚠️ ⚠️ вызов функции проверки НА ВЗЛОМ -! полностью рабочая - закомментировал - так как на данный момент - тестирую другие методы защиты в приложении (чтобы не приходилось каждый раз ее хукать)
        
        
        if JailbreakDetector.isJailbroken() {
            // Показываем алерт СИНХРОННО (без DispatchQueue)
            let alert = UIAlertController(
                title: "⚠️ Внимание, епта!",
                message: "Обнаружен джейлбрейк. Приложение не может быть запущено.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .destructive) { _ in
                exit(0)
            })
            
            // Находим rootViewController напрямую
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = UIViewController() // Пустой контроллер
                window.makeKeyAndVisible()
                window.rootViewController?.present(alert, animated: true)
            } else {
                // Если сцена не найдена — просто выходим
                exit(0)
            }
            
            return true
        }
      
        
        
        
        
        
            print("✅✅ Устройство не взломано, продолжаем ✅✅")
        
        //----------------------
        
        // 1. Настройка Firebase
        FirebaseApp.configure()
        print("✅ Firebase сконфигурирован")
        
        
        
        //  ❌ ВНИМАНИЕ ❌❌❌❌❌❌❌❌❌❌
        
        
        // ⚠️ ⚠️ ⚠️ вызов функции проверки SLL Pinning! полностью рабочая - закомментировал - так как на данный момент - тестирую другие методы защиты в приложении (чтобы не приходилось каждый раз ее хукать)
        f0o()
    
        
        
        
        
        
        
        
        // 2. Настройка Yandex Login SDK
        do {
            try YandexLoginSDK.shared.activate(
                with: "547697fe6e9d46ea9a7e538922d1425d",
                authorizationStrategy: .webOnly
            )
            print("✅ Яндекс SDK активирован")
        } catch {
            print("❌ Ошибка YandexLoginSDK: \(error)")
        }
        
        // 3. Настройка делегатов уведомлений
        setupNotifications()
        
        
        // Настраиваем аудио сессию для воспроизведения в фоне
//               do {
//                   try AVAudioSession.sharedInstance().setCategory(
//                       .playback,
//                       mode: .default,
//                       options: [.mixWithOthers, .allowAirPlay, .allowBluetooth, .allowBluetoothA2DP]
//                   )
//                   try AVAudioSession.sharedInstance().setActive(true)
//                   print("✅✅🎶🎺 🎺 🎺 🎺 Аудио сессия настроена для воспроизведения в фоне")
//               } catch {
//                   print("❌❌🎺 🎺 🎺  Ошибка настройки аудио сессии: \(error)")
//               }
        do {
            // Более простая настройка, которая не конфликтует с записью
            try AVAudioSession.sharedInstance().setCategory(
                .playAndRecord,
                mode: .default,
                options: [.mixWithOthers, .defaultToSpeaker, .allowBluetooth]
            )
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ Аудиосессия настроена")
        } catch {
            print("❌ Ошибка настройки аудиосессии: \(error)")
        }
        
        
        
        // 🔥 НОВОЕ: Обработка запуска из push
        if let launchOptions = launchOptions,
           let userInfo = launchOptions[.remoteNotification] as? [AnyHashable: Any] {
            print("📱👽👽👽👽👽👽 Запуск из push-уведомления")
            handleLaunchFromPush(userInfo: userInfo)
        }
        
        return true
    }
    
 
    // здесь короче реализована функция для SSL pinning (да да - тут ей не место - но такова жизнь)
    private func f0o() {
        
        //  TrustKit для обычных HTTPS запросов
        let trustKitConfig: [String: Any] = [
            kTSKSwizzleNetworkDelegates: true,
            kTSKPinnedDomains: [
                self.drt(u01): [
                    kTSKPublicKeyHashes: [
                        self.drt(g001),
                        self.drt(g000)
                    ],
                    kTSKIncludeSubdomains: true,
                    kTSKEnforcePinning: true
                ],
                self.drt(u02): [
                    kTSKPublicKeyHashes: [
                        self.drt(g002),
                        self.drt(g000)
                    ],
                    kTSKIncludeSubdomains: true,
                    kTSKEnforcePinning: true
                ],
                self.drt(u03): [
                    kTSKPublicKeyHashes: [
                        self.drt(g003),
                        self.drt(g000)
                    ],
                    kTSKIncludeSubdomains: true,
                    kTSKEnforcePinning: true
                ],
                "login.yandex.ru": [
                    kTSKPublicKeyHashes: [
                        "kyHvcBfJA5The/fNkQH0q/IVw/uk5bfphH41bQmDATo=",
                        "C5+lpZ7ncVjM8Y1E6b+dFTT2hyhCgwOxRlN96VCiJmQ="
                    ],
                    kTSKIncludeSubdomains: false,
                    kTSKEnforcePinning: true
                ],
                "firestore.googleapis.com": [
                    kTSKPublicKeyHashes: [
                        "+vLEyBQERqRwpgiGwEi7Dx6jujKTEdoJzr4CSmYXCz0="
                    ],
                    kTSKIncludeSubdomains: true,
                    kTSKEnforcePinning: false
                ]
            ]
            
          
        ]
        
        TrustKit.initSharedInstance(withConfiguration: trustKitConfig)
        print("✅ TrustKit сконфигурирован для HTTPS запросов")
        
        // 2. Дополнительно перехватываем gRPC вызовы Yandex SDK
        GRPCInterceptor.injectIntoYandexSDK()
    }




// выше // MARK: - TrustKit + gRPC Pinning
//private func setupTrustKitWithGRPC()
    
    // нужно исправить вызов потом
    func showSSLPinningAlert(host: String) {
        DispatchQueue.main.async {
            // Находим активную сцену и окно
            guard let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
                  let rootVC = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
                print("⚠️ Не удалось показать алерт")
                return
            }
            
            let alert = UIAlertController(
                title: "Угроза безопасности!",
                message: " ⚠️ ОБНАРУЖЕН ПОДДЕЛЬНЫЙ СЕРТИФИКАТ СЕРВЕРА: \(host)",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            rootVC.present(alert, animated: true)
        }
    }
    
    // MARK: - Настройка уведомлений
  
    private func setupNotifications() {
        print("📱 Настраиваю уведомления...")
        
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
        
        // Запрашиваем разрешение
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { granted, error in
            if let error = error {
                print("❌ Ошибка запроса разрешения: \(error)")
                return
            }
            
            DispatchQueue.main.async {
                if granted {
                    print("✅ Разрешение на уведомления получено")
                    
                    // 🔥 ИСПРАВЛЕНИЕ: Используем UIApplication.shared
                    UIApplication.shared.registerForRemoteNotifications()
                    
                    // 🔥 НОВОЕ: Настраиваем категории для действий
                    self.setupNotificationCategories()
                    
                } else {
                    print("⚠️ Пользователь отказался от уведомлений")
                }
            }
        }
    }
    
    // 🔥 НОВОЕ: Категории уведомлений для действий
    private func setupNotificationCategories() {
        print("🔧 Настройка категорий уведомлений...")
        
        // Категория для сообщений чата
        let chatCategory = UNNotificationCategory(
            identifier: "CHAT_MESSAGE",
            actions: [
                UNNotificationAction(
                    identifier: "REPLY_ACTION",
                    title: "Ответить",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "MARK_AS_READ",
                    title: "Прочитано",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([chatCategory])
        print("✅ Категории уведомлений настроены")
    }
    
    // MARK: - Обработка APNS Token для Yandex CNS
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("🎉 Успешная регистрация в APNS")
        
        // 1. Преобразуем Data в hex-строку (для Yandex CNS)
        let tokenParts = deviceToken.map { String(format: "%02.2hhx", $0) }
        let apnsToken = tokenParts.joined()
        print("📱 APNS Device Token (hex): \(apnsToken)")
        print("📏 Длина токена: \(apnsToken.count) символов")
        
        // 2. Сохраняем токен локально (для отладки и повторного использования)
        UserDefaults.standard.set(apnsToken, forKey: "apnsDeviceToken")
        
        // 3. Устанавливаем токен для Firebase (если используете FCM)
        Messaging.messaging().apnsToken = deviceToken
        
        // 4. Отправляем токен в нашу систему (YandexDBManager)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            YandexDBManager.shared.registerAPNSToken(apnsToken) { success, error in
                if success {
                    print("✅⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️⭐️ APNS Token отправлен в Cloud Function")
                } else {
                    print("❌ Ошибка отправки APNS Token: \(error ?? "unknown")")
                }
            }
        }
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("❌ Ошибка регистрации в APNS: \(error.localizedDescription)")
    }
    
    // MARK: - Получение FCM Token (Firebase)
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken = fcmToken else { return }
        print("🔥 FCM Token: \(fcmToken)")
        UserDefaults.standard.set(fcmToken, forKey: "fcmToken")
    }
    
    // MARK: - Обработка ссылок Yandex Login
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        return YandexLoginSDK.shared.tryHandleOpenURL(url)
    }
    
    // MARK: - 🔥🔥🔥 ОБНОВЛЕННАЯ ОБРАБОТКА PUSH
    
    // 🔥 1. Уведомления в активном приложении (приложение открыто)
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        let appState = UIApplication.shared.applicationState
        
        print("📱 Push получен, состояние приложения: \(appState)")
        
        // 🔥 ВАЖНО: Проверяем что это наш чатовый пуш
        if let chatData = userInfo["chatData"] as? [String: Any],
           let chatId = chatData["chatId"] as? String {
            
            print("   - Chat ID: \(chatId)")
            print("   - UserInfo: \(userInfo)")
            
            // 🔥 ВСЕГДА отправляем уведомление для обновления данных
            DispatchQueue.main.async {
                NotificationCenter.default.post(
                    name: Notification.Name("NewMessageFromPush"),
                    object: nil,
                    userInfo: ["chatId": chatId]
                )
            }
            
            // 🔥 Показываем баннер ТОЛЬКО если приложение не активно
            if appState != .active {
                print("   - Приложение в фоне/закрыто, показываем баннер")
                completionHandler([.banner, .sound, .badge])
            } else {
                print("   - Приложение активно, НЕ показываем баннер")
                completionHandler([])
            }
            
        } else {
            // Не чатовое уведомление
            print("   - Не чатовое уведомление")
            completionHandler(appState == .active ? [] : [.banner, .sound, .badge])
        }
    }
    
    
    
    
    
    // 🔥 2. Обработка тапа по уведомлению
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        print("👆 Пользователь взаимодействовал с уведомлением")
        
        // 🔥 ОБРАБОТКА КАСТОМНЫХ ДЕЙСТВИЙ
        switch response.actionIdentifier {
        case "REPLY_ACTION":
            print("   - Действие: Ответить")
            handleReplyAction(userInfo: userInfo)
            
        case "MARK_AS_READ":
            print("   - Действие: Пометить как прочитанное")
            handleMarkAsReadAction(userInfo: userInfo)
            
        case UNNotificationDefaultActionIdentifier:
            // Тап по самому уведомлению
            print("   - Тап по уведомлению")
            handleTapOnNotification(userInfo: userInfo)
            
        default:
            print("   - Неизвестное действие: \(response.actionIdentifier)")
        }
        
        completionHandler()
    }
    
     


//    
    // MARK: - 🔥 ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ
    
    private func handleLaunchFromPush(userInfo: [AnyHashable: Any]) {
        print("🚀 Запуск из push")
        // Откладываем обработку на 1 секунду чтобы успела загрузиться ViewModel
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if let chatData = userInfo["chatData"] as? [String: Any],
               let chatId = chatData["chatId"] as? String {
                UserDefaults.standard.set(chatId, forKey: "pendingChatUpdate")
            }
        }
    }
    
    private func handleSilentPush(chatData: [String: Any]) {
        guard let chatId = chatData["chatId"] as? String else { return }
        
        print("🔄 Silent push: обновление чата \(chatId)")
        
        // 🔥 ОТПРАВЛЯЕМ УВЕДОМЛЕНИЕ ДЛЯ ViewModel
        NotificationCenter.default.post(
               name: Notification.Name("NewMessageFromPush"),
               object: nil,
               userInfo: ["chatId": chatId] // ← достаточно только chatId!
           )
        // 🔥 ОБНОВЛЯЕМ БЕЙДЖ
        updateBadgeCount()
    }
    
    private func handleRegularPush(chatData: [String: Any]) {
        guard let chatId = chatData["chatId"] as? String else { return }
        
        print("🔔 Regular push: новое сообщение в чате \(chatId)")
        // 🔥 2. ЕСЛИ ЭКРАН ЧАТА ОТКРЫТ - НЕМЕДЛЕННО ЗАГРУЖАЕМ СООБЩЕНИЯ

        
        
        // 🔥 2. ОБНОВЛЯЕМ БЕЙДЖ
        updateBadgeCount()
        
        // 🔥 3. ПРОВЕРЯЕМ НОВЫЙ ЛИ ЭТО ЧАТ
        DispatchQueue.main.async {
                NotificationCenter.default.post(
                    name: Notification.Name("NewMessageFromPush"),
                    object: nil,
                    userInfo: ["chatId": chatId]
                )
            }

        // добавлю к бейджу иконки +1 к числу непрочитанных смс (главный экран айфона)
        DispatchQueue.main.async {
                let current = UIApplication.shared.applicationIconBadgeNumber
                UIApplication.shared.applicationIconBadgeNumber = current + 1
                print("🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️🌩️ Бейдж +1 = \(current + 1)")
            }

    }
    
    private func handleTapOnNotification(userInfo: [AnyHashable: Any]) {
        // 🔥 ОБРАБОТКА ТАПА ПО УВЕДОМЛЕНИЮ
        if let chatData = userInfo["chatData"] as? [String: Any],
           let chatId = chatData["chatId"] as? String,
           let senderId = chatData["senderId"] as? String {
            
            print("   - Открываем чат: \(chatId)")
            
            // 🔥 1. СНАЧАЛА ОБНОВЛЯЕМ ДАННЫЕ
            NotificationCenter.default.post(
                name: Notification.Name("UpdateChatFromPush"),
                object: nil,
                userInfo: ["chatId": chatId, "otherUserID": senderId]
            )
            
            // 🔥 2. ЗАТЕМ ОТКРЫВАЕМ ЧАТ (с небольшой задержкой для обновления данных)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                NotificationCenter.default.post(
                    name: Notification.Name("OpenChatNotification"),
                    object: nil,
                    userInfo: ["chatID": chatId, "otherUserID": senderId]
                )
            }
        } else if let chatID = userInfo["chatID"] as? String,
                  let otherUserID = userInfo["otherUserID"] as? String {
            // 🔥 СТАРЫЙ ФОРМАТ (для обратной совместимости)
            print("   - Открываем чат (старый формат): \(chatID)")
            
            DispatchQueue.main.async {
                NotificationCenter.default.post(
                    name: Notification.Name("OpenChatNotification"),
                    object: nil,
                    userInfo: ["chatID": chatID, "otherUserID": otherUserID]
                )
            }
        }
    }
    
    private func handleReplyAction(userInfo: [AnyHashable: Any]) {
        print("📝 Обработка действия 'Ответить'")
        // Здесь можно показать экран быстрого ответа
    }
    
    private func handleMarkAsReadAction(userInfo: [AnyHashable: Any]) {
        guard let chatData = userInfo["chatData"] as? [String: Any],
              let chatId = chatData["chatId"] as? String else { return }
        
        print("✓ Пометить как прочитанное: \(chatId)")
        
        // 🔥 ОТПРАВЛЯЕМ ЗАПРОС НА СЕРВЕР
        let participants = chatId.split(separator: "_").map(String.init)
        if participants.count == 2 {
            let currentUserId = UserDefaults.standard.string(forKey: "myID") ?? ""
            if !currentUserId.isEmpty {
                YandexDBManager.shared.markMessagesAsRead(
                    chatId: chatId,
                    userId: currentUserId
                ) { result in
                    print("Результат пометки как прочитанного: \(result)")
                }
            }
        }
        
        // 🔥 ОБНОВЛЯЕМ БЕЙДЖ
        updateBadgeCount(decrement: true)
    }
    
    private func updateBadgeCount(decrement: Bool = false) {
        DispatchQueue.main.async {
            var currentBadge = UIApplication.shared.applicationIconBadgeNumber
            
            if decrement && currentBadge > 0 {
                currentBadge -= 1
            } else if !decrement {
                currentBadge += 1
            }
            
            UIApplication.shared.applicationIconBadgeNumber = max(0, currentBadge)
            print("📱 Бейдж обновлен: \(currentBadge)")
        }
    }
}




@main ///---------------------------------------------------------------
struct AAIVAApp: App {
    
    init() {
        configureAWS()
        
        // установка значение при первом запуске приложения после установки приложения
        if UserDefaults.standard.array(forKey: "key_1_enter") == nil {
            print("🫠🫠🫠 установил первоначальные значения для  key_1_enter")
           UserDefaults.standard.set([false, false, false, false, false, false], forKey: "key_1_enter")
        }
    }
    
    //  экземпляр NavigationRouter как StateObject
    @StateObject private var router = NavigationRouter()
   
    @StateObject var viewModel = ViewModel() // Создаём одну на всё приложение
    
    // Регистрация AppDelegate для настройки Firebase
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
   
            NavigationStack(path: $router.path) {
                          
                ContentView()  // Корневой экран
                
                    .preferredColorScheme(.light) /// навсегда светлую тему ставлю

                               .navigationDestination(for: Screen.self) { screen in
                                   
                                   switch screen {
                                   case .ContentView: ContentView()
                                   case .Welcome: Welcome()
                                   case .Registration: Registration()
                                   case .RecoverPassword: RecoverPassword()
                                       
                                   case .EnterAccount: EnterAccount(
                                    email: UserDefaults.standard.string(forKey: "EnterEmail") ?? "Email",
                                    password: UserDefaults.standard.string(forKey: "EnterPassword") ?? "")
                                       
                                   case .FirstScrin: FirstScrin(  cellID: "")
                                   case .GoalScrin: GoalScrin( cellID: "")
                                   case .RoadMap: RoadMap()
                                   case .SettingScreen: SettingScreen()
                                   case .AllCountryScreen: AllCountryScreen( cellID: "")
                                   case .Plases: Plases( cellID: "")
                                   case .SearchScreen: SearchScreen()
                                   case .LisAfterSearch: LisAfterSearch()
                                   case .Chats: Chats()
                                   case .FirstScreenUserView: FirstScreenUserView(cellID: "")
                                   case .GoalScreenUserView : GoalScreenUserView(cellID: "")
                                   case .RoadMapsUserView: RoadMapsUserView()
                                   case .listAllMyChats: listAllMyChats()
                                   case .PageList: PageList()
                                   case .AllCountryScreenUserView: AllCountryScreenUserView( cellID: "")
                                   case .PlasesUserView: PlasesUserView(cellID: "")
                                   case .LentaMainView: LentaMainView()
                                   }
                               }
                       }
                       // Делаем router доступным во всем приложении
                       .environmentObject(router)
                       .environmentObject(viewModel) // Делаем доступной для всех экранов
           
            
        }
        
    }
    
    
    
    func configureAWS() {
     
        
        let accessKey = "YCAJESl8Vc6eod-TSiavKAGVh"
        let secretKey = "YCMZYgs2XIJupQenfJbRsqeCNLN5xjaKtGj17ep2"
        
          // 2.  провайдер учетных данных
          let credentialsProvider = AWSStaticCredentialsProvider(
              accessKey: accessKey,
              secretKey: secretKey
          )
          
          // 3. Конфигурация сервиса (основное изменение)
          let configuration = AWSServiceConfiguration(
            region: .EUWest1, // Важно для Yandex Cloud!
              endpoint: AWSEndpoint(urlString: "https://storage.yandexcloud.net"),
              credentialsProvider: credentialsProvider
          )
          
          // 4. Применяю конфигурацию
          AWSServiceManager.default().defaultServiceConfiguration = configuration
          
          // 5. (Опционально) Включаю логирование для отладки
          AWSDDLog.sharedInstance.logLevel = .verbose
          AWSDDLog.add(AWSDDTTYLogger.sharedInstance)
        
        
      }
}



/// первый экран при входе в приложение
struct ContentView: View {
    @State private var isLoaded = false // Состояние для управления загрузкой
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
                if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                   alerts.count > 0,
                   alerts[0] == false { // если метки не убраны - то есть алерт аватарки не убран - то есть не считается за вход - то показываеются при старте баннеры PageList
                   
                    PageList()    // потом Переход на Welcome после загрузки

                } else {
                    // если не первый вход уже то попадаем на экран загрузки лоадингвью
                    
                    LoadingView() // это экран с анимацией загрузки
                        .onAppear() { // .task Выполняется ПОСЛЕ появления
                            enterAccount() // автоматическая авторизация
                        }

                }
        }
        // выполнение до появления экрана
        .onAppear {
            
          print("😇 запуск ContentView")
            print("😇 проверка key_1_enter ContentView")
            if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
               alerts.count > 0,
               alerts[0] == false {
                
                print("😇😇 будет открыт PageList!!!! ")
            } else {
                print("😏😏😏😏😏😏 будет открыт LoadingView и функция enterAccount!")
            }
            
//
            
            /// тесты вызывать по одному строго !!!!!
            
     // 1    //  viewModel.testEncryptionSetup() //MARK: тест шифровки
            
       //  2  //  viewModel.testEncryptionPerformance() //MARK: тест шифровки производительность
            
          // 3 //  viewModel.resetEncryptionAndTest() //MARK: тест шифровки - сброс ключа
            
            UserDefaults.standard.set("8137tr8gf", forKey: "kkr15") 
            
            guard let encrypted =  MessageCryptoManager.encryptMessage("привет всем это петя!", chatBetween: "qwer123", and: "asdf123")
               
             else {
                print("есть ошибка шифровки")
                return
            }
            
            print("зашифрованное = \(encrypted) ") // JGjnVyWM391iFBR2iRirQbBpAV16BG3K6eu9cZ5u/KJPIp5b7OHlU3ApgIcg94XAYKlSWUkM+5bL3G57J+MDEnTJ
            
            guard let decrypted = MessageCryptoManager.decryptMessage(
                    encrypted,
                    chatBetween: "qwer123",
                    and: "asdf123"
                ) else {
                    print("❌ Ошибка дешифрования")
                    return
                }
            
            print("РАЗшифрованное = \(decrypted) ") // привет всем это петя!

            

      
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                   // 🔥 ПРИ ВОЗВРАТЕ ИЗ ФОНА
                   viewModel.appDidBecomeActiveFromBackground()
               }
        
        
        
        .onChange(of: scenePhase) {  newPhase in
                    handleScenePhaseChange(newPhase)
                }
    }
    
    func enterAccount() {
        print("🚀 Начало входа в аккаунт")
        
        // 🔥 ИСПРАВЛЕНИЕ: Не используем [weak self] для struct
        YandexDBManager.shared.loginWithYandex { success, yandexId, error in
            if success, let yandexId = yandexId {
                self.viewModel.myidProffile = yandexId
                UserDefaults.standard.set(yandexId, forKey: "myID")
                print("✅ Успешный вход! Яндекс ID: \(yandexId)")
                
                self.viewModel.seett(yandex_id: yandexId) {
                //    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self.router.navigateTo(.FirstScrin)
        //            }
                }
            } else {
                print("❌ Ошибка входа: \(error ?? "unknown")")
                
                // 🔥 ОЧИСТКА ПРОСРОЧЕННОГО JWT И ПОВТОР
                KeychainHelper.shared.delete(for: "internalJWT")
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    YandexDBManager.shared.loginWithYandex { success2, yandexId2, error2 in
                        if success2, let yandexId2 = yandexId2 {
                            self.viewModel.myidProffile = yandexId2
                            UserDefaults.standard.set(yandexId2, forKey: "myID")
                            print("✅ Повторный вход успешен!")
                            
                            self.viewModel.seett(yandex_id: yandexId2) {
                             //   DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    self.router.navigateTo(.FirstScrin)
                               // }
                            }
                        } else {
                            print("❌ Обе попытки провалились")
                            DispatchQueue.main.async {
                                self.router.navigateTo(.Welcome)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func handleScenePhaseChange(_ newPhase: ScenePhase) {
            switch newPhase {
            case .background:
                print("📱 Приложение в бекграунд")
            //    print("😈😈😈😈😈😈😈😈😈😈😈😈😈😈😈😈проверка  Приложение в бекграунд jwt \(String(describing: KeychainHelper.shared.get(for: "internalJWT")))")
                
                
             //   viewModel.startBackgroundPolling(interval: 15.0)
                
            case .inactive:
                print("📱 Приложение неактивно")
              //  print("✅✅✅✅✅✅✅✅проверка jwt  Приложение неактивно \(String(describing: KeychainHelper.shared.get(for: "internalJWT")))")
                
           //     viewModel.stopBackgroundPolling()
                
            case .active:
                print("📱 Приложение активно")
            //    print("✅✅✅✅✅✅✅✅проверка jwt  Приложение активно \(String(describing: KeychainHelper.shared.get(for: "internalJWT")))")
            //    viewModel.stopBackgroundPolling()
                // Обновляем данные при возвращении
                if !viewModel.myidProffile.isEmpty {
                    viewModel.loadChats() // loadUserChats() // эта функция же вель удалена
                }
                
            @unknown default:
                break
            }
        }
    
       
}






/// АНИМАЦИЯ ЗАГРУЗКИ
struct LoadingView: View {
   // @EnvironmentObject private var router: NavigationRouter
  //  @EnvironmentObject var viewModel: ViewModel
    //let fireMan = FireBaseManager()
    
    @State private var hasCheckedAuth = false

    let imageNames = ["gif1", "gif2", "gif3", "gif4", "gif5", "gif6"]
    let frameDuration: TimeInterval = 0.2 // 200 миллисекунд
    
    @State private var currentFrameIndex = 0
    @State private var timer: Timer?
    
    var body: some View {
        ZStack {
            Color.white
                .edgesIgnoringSafeArea(.all) // Чтобы цвет фона был на весь экран
            
            VStack {
              
                
                Spacer()
                
                ZStack{
                    Image("gif1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                    
                    Image(imageNames[currentFrameIndex])
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                }
                
                Spacer()
                
//                Text("Wellcome")
//                    .font(.title3)
                
                Text("Meet Way")
                    .font(.title)
                
                
                
            }
            
        }
        .onAppear(){
            
            startAnimation()
            
            guard !hasCheckedAuth else { return } // ← Защита от повторного выполнения
                       hasCheckedAuth = true
            
            print("вызывался onAppear  в LoadingView")
            // проверка если был вход до этого - то перейти на интер экран
            
//            if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
//               alerts.count > 0,
//               alerts[0] != false {
             
                //загрузка данных
                
             //    UserDefaults.standard.string(forKey: "EnterEmail") ?? "Email"
           //      UserDefaults.standard.string(forKey: "EnterPassword") ?? ""
                   
                //
                // проверка на зарегистрированность
                //MARK: заблочил эту функцию проверки на зареганность + загрузку данных пользователя
           /*     fireMan.checkUserRegistration(email: viewModel.mailRegistration, password: viewModel.passwRegistration) { isRegistered, message, uid  in
                    
                    if isRegistered { // если тру
                        
                        print("Успех: \(message ?? "")")
                     
                       
                      //  print("первоначальный вход \(uid)")
                        viewModel.myidProffile = uid ?? ""
                        
                        
                        // подгрузка алерта для пользователей
                        fireMan.getPostById { rezaltTextAlert in
                            print("полученный аллерт от разработчика \(rezaltTextAlert )") // ["Пора обновиться, в новой версии устранены баги и обновлен дизайн!", "1.1.0"]
                            
                            switch rezaltTextAlert {
                                
                            case .success(let text):
                                print(" 😍пришел массив \(text)")
                                viewModel.alertShowMessageForAllUsers = text // text: [String]
                            case .failure(_):
                                print("ошибка получения текста для алерта в EnterAccount - подгрузка алерта для пользователей ⚠️")
                            }
                        }
                        
                        
                        ///загрузка данных пользователя во вью модели
                        self.viewModel.seett(uid: uid!) {

                       //   UserDefaults.standard.set(uid, forKey: "myUIDprofile")
                            UserDefaults.standard.set(self.viewModel.passwRegistration, forKey: "EnterPassword")
                            UserDefaults.standard.set(self.viewModel.mailRegistration, forKey: "EnterEmail")
                           
                            viewModel.loadLastMessageTimestamps()
                            
                            if !viewModel.myidProffile.isEmpty {
                                viewModel.loadUserChats() // Загружаем чаты сразу при старте
                                }
                            
                            print("⛱️⛱️⛱️⛱️⛱️⛱️переход на экран входа")
            
                                router.navigateTo(.FirstScrin) // переход на главный первый экран

                          
                              
                        }
                        

                    } else {
                        
                        // переход на интер акк
                        router.navigateTo(.EnterAccount(email: UserDefaults.standard.string(forKey: "EnterEmail") ?? "Email", password: UserDefaults.standard.string(forKey: "EnterPassword") ?? ""))
                                          
                    }
                }
            */
                
              //  router.navigateTo(.FirstScrin) // переход на главный первый экран
                //
                
                
             //   router.navigateTo(.FirstScrin)
                
                
                
                // во время показа этого экрана LoadingView я получаю токен от яндекс id и получаю от облачной функции JWT
                // если jwt получен и получен яндекс_id - то вызываю загрузку данных пользователя getuserdata по полкченному янндекс_id
                // полсле успешной загрузки данных в функции seet я перехожу на экран firstscreen
                
                
                /// если что-то не уудалось - то на welcome переход
                // если данные не получилось загрузить
                // если не получилось авторизоватсья через яндекс
                // если не получилось получить jwt токен
                // тогда переход на экран Welcome снова
 
           // }
        }
        .onDisappear {
                    stopAnimation()
                }
    }
   
    private func startAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: frameDuration, repeats: true) { _ in
            currentFrameIndex = (currentFrameIndex + 1) % imageNames.count
        }
    }
       
       private func stopAnimation() {
           timer?.invalidate()
           timer = nil
       }
    
}




