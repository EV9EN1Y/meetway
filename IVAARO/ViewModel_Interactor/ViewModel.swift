//
//  RoadVM.swift
//  AAIVA
//
//  Created by Евгений Черников on 29.03.2025.
//

import Foundation
import SwiftUI
import FirebaseFirestoreInternal
import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

import UserNotificationsUI

class ViewModel: ObservableObject {
    
    
    @Published public var scrollOffsetReactions: CGFloat = 0
    
  // новые при решении проьлемы скролла и пикера реакци
    // В ваш ViewModel добавьте:
    @Published var cachedMessageImages: [String: UIImage] = [:]
    @Published var cachedAudioURLs: [String: URL] = [:]
    @Published var cachedAudioDurations: [String: TimeInterval] = [:]
    // новые при решении проьлемы скролла и пикера реакци
    
    
    private var backgroundPollingTimer: Timer?
    
    @Published var chatsWithPreview: [String: ChatWithPreview] = [:] // [chatId: ChatWithPreview] // (пагин чатов)
     @Published var isLoadingInitialData = false // (пагин чатов)
    private var notificationTokens: [NSObjectProtocol] = [] // (пагин чатов)
    private var fallbackTimer: Timer? // (пагин чатов)
    
    @Published var isLoadingMessages: [String: Bool] = [:] // [chatId: isLoading] // для предзагрузки
    @Published var preloadedMessages: [String: [Chats.Message]] = [:]         // для предзагрузки

    
    @Published  var mailRegistration: String = ""
    @Published  var passwRegistration: String = ""
    
    @Published  var showAlertRegistr = false
    
    @Published  var alertShowMessageForAllUsers = [""]
    
    @Published  var nameCoutryPlace = ""
    
    @Published  var myAvatarImage: UIImage? = nil
    @Published  var AlienAvatarImage: UIImage? = nil
    
    //для постов целей и достижений
    @Published var arrayPostGoalAndAchievement: [postAchivementsData] = [] // посты целей и достижений
    @Published var arrayActionsPost: [postAchivementsData] = []            // посты событий
                
    private var userInfoRequests: [String: DispatchWorkItem] = [:]
    
    @Published  var ratingUser: [String: String] = [:]
    @Published  var loadedImages: [String: UIImage] = [:]    // фото из постов событий
    @Published  var loadedImagesAvatarChats: [String: UIImage] = [:]  // фото и зпостов целей
//    private var listenerRegistration: ListenerRegistration?
    ///
    @Published var chats: [Chat] = []
    @Published var isLoadingChats = false
    @Published var chatUsersInfo: [String: (name: String, profession: String, profession2: String, language: String, country: String, avatarURL: String, rating: String, nickName: String, ratingAllInfo: [String : String] )] = [:] // Кеш информации о пользователях
    
    @Published var allUsersInfo: UserDataProfile = UserDataProfile() 
///
    @Published var keysSearch = [""]
    
    @Published var newMessageForScroll = false
    @Published var newMessageID = ""
    @Published  var newMessageIcon = "message.fill"
    @EnvironmentObject private var router: NavigationRouter
    
    @Published var forceRefresh = UUID() // Триггер обновления ????
    
    let fireMan = FireBaseManager() //
    let sbwords =  SearchForbiddenWords()
   
  
    
    @Published var userProfile = UserDataProfile()  // хранит данные пользователя после получения из сети
    
    @Published var userUID = String()
   
    @Published var userLocalesInfo = LocatesUser()
    
    @Published var idPlaseForRemove = ""
    
    @Published var idPlase = ""
    
    @Published var cellAllInfo: [[[GoalCell]]] = [] // чистые данные  из сети
    
    @Published var items = [Item]()          // преобраз данные для больших карточек из сети
    
    @Published var idPlace = ""
    
    @Published var arrayCells: [[GoalCell]] = [] // вычисляет данные конкретной карточки для роад-мап по id ячейкi
    
    @State var changeColorforBackTopBar = false
    
    @Published var textTopCell: String = ""
    
    @Published var textCenterCell: String = ""
    
    @Published var valueSlider: Double = 25
    
    @Published var valueSliderCollor: Double = 50
    
    @Published var rezaltWinAll = ""
    @Published var rezaltGoalAll = ""
    
    @Published var arraySearchRezalt = [YandexDBManager.User2]()
    
    @Published var arIDusers = [String]()
    
    @Published var idUserhats: String = ""    // id того юзера - на чью страницу перешел
    @Published var myidProffile: String = ""  // мой айди устанавливается при входе
    
    private var lastMessageTimestamps: [String: Date] = [:] // Хранит последние известные времена сообщений
    
    //MARK: ниже данные для хранения инфы стороннего юзера ⬇︎
    @Published var userProfileAlien = UserDataProfile()
    @Published var cellAllInfoAlien: [[[GoalCell]]] = []
    @Published var userLocalesInfoAlien = LocatesUser()
    
    @Published var AlienidProffile: String = ""  // ай-ди чужой
    @Published var rezaltWinAllAlien = ""
    @Published var rezaltGoalAllAlien = ""
    
    @State var color1: Color = .gray
    @State var color2: Color = .black
    
    @Published var arrayCellsAlien: [[GoalCell]] = [] // вычисляет данные конкретной карточки для роад-мап по id ячейкi
    
    //для пагинации постов
//    @Published var lastDocumentGoal: DocumentSnapshot?
//    @Published var lastDocumentAction: DocumentSnapshot?
    @Published var lastDocumentGoal: String?
    @Published var lastDocumentAction: String?
    
    
    @Published var isLoadingMorePosts = false
    @Published var canLoadMorePosts = true
    
 //   @Published var isLoadedWellcome = false
    
    // для пагинации поисковика
    
    private var chatPollingTimer: Timer?
   
    private var lastDocument: String? = nil // Был DocumentSnapshot?
       private var isFetching = false
       private var hasMoreData = true
    
    
    
    // MARK: - Управление уведомлениями
    private var isCheckingMessages = false
    private let checkingLock = NSLock()
    private let maxStoredNotifications = 100
    private let notificationsKey = "processedNotifications_v2" // новая версия чтобы не конфликтовать
    
    init() {
        
        passwRegistration =  UserDefaults.standard.string(forKey: "EnterPassword") ?? "Password"
        mailRegistration = UserDefaults.standard.string(forKey: "EnterEmail") ?? "Email"
        
        
       
            setupNotificationListeners()
            checkPendingUpdates()
        
        
    }
    
    
    deinit {
        removeNotificationListeners()
    }
    
    // 🔥 НАСТРОЙКА ПРОСЛУШИВАНИЯ PUSH-УВЕДОМЛЕНИЙ
        private func setupNotificationListeners() {
            print("🔔 Настройка слушателей уведомлений в ViewModel")
            
            
            // 2. ОБНОВЛЕНИЕ ЧАТА ИЗ PUSH (перед открытием)
            let token2 = NotificationCenter.default.addObserver(
                forName: Notification.Name("UpdateChatFromPush"),
                object: nil,
                queue: .main
            ) { [weak self] notification in
                print("📱 ViewModel: Получено уведомление UpdateChatFromPush")
                
                guard let self = self,
                      let chatId = notification.userInfo?["chatId"] as? String else {
                    return
                }
                
                print("   - Быстрое обновление перед открытием: \(chatId)")
                
                // 🔥 СРОЧНО ОБНОВЛЯЕМ ДАННЫЕ ПЕРЕД ОТКРЫТИЕМ ЧАТА
                YandexDBManager.shared.refreshChatLightweight(chatId: chatId) { result in
                    DispatchQueue.main.async {
                        switch result {
                        case .success(let messages):
                            // Обновляем кэш
                            self.preloadedMessages[chatId] = messages
                            print("✅ Чат обновлен перед открытием: \(messages.count) сообщений")
                        case .failure(let error):
                            print("❌ Ошибка быстрого обновления: \(error)")
                        }
                    }
                }
            }
            
            // 3. НОВЫЙ ЧАТ ИЗ PUSH
            let token3 = NotificationCenter.default.addObserver(
                forName: Notification.Name("NewChatFromPush"),
                object: nil,
                queue: .main
            ) { [weak self] notification in
                print("🎉 ViewModel: Получен новый чат из push!")
                
                guard let self = self,
                      let chatId = notification.userInfo?["chatId"] as? String else {
                    return
                }
                
                // 🔥 ПЕРЕЗАГРУЖАЕМ СПИСОК ЧАТОВ (новый чат появился)
                self.loadChats() // Value of type 'ViewModel' has no member 'loadUserChats'
                
                // 🔥 ОБНОВЛЯЕМ СООБЩЕНИЯ В НОВОМ ЧАТЕ
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.refreshChatFromPush(chatId: chatId, isNewChat: true)
                }
            }
            
            // 4. SILENT PUSH (фоновое обновление)
            let token4 = NotificationCenter.default.addObserver(
                forName: Notification.Name("SilentPushReceived"),
                object: nil,
                queue: .main
            ) { [weak self] notification in
                print("📱 ViewModel: Получен silent push в фоне")
                
                guard let self = self,
                      let chatId = notification.userInfo?["chatId"] as? String else {
                    return
                }
                
                print("   - Фоновое обновление чата: \(chatId)")
                
                // 🔥 ОБНОВЛЯЕМ КЭШ (в фоне)
                self.refreshChatFromPush(chatId: chatId)
                
                // 🔥 СОХРАНЯЕМ ФЛАГ О НОВЫХ СООБЩЕНИЯХ
                UserDefaults.standard.set(true, forKey: "hasUnreadMessages")
            }
            
            // 5. ЗАПУСК ИЗ PUSH (приложение было закрыто)
            let token5 = NotificationCenter.default.addObserver(
                forName: Notification.Name("AppLaunchedFromPush"),
                object: nil,
                queue: .main
            ) { [weak self] notification in
                print("🚀 ViewModel: Приложение запущено из push")
                
                // 🔥 ПРОВЕРЯЕМ ЕСТЬ ЛИ ОТЛОЖЕННЫЕ ОБНОВЛЕНИЯ
                if let chatId = UserDefaults.standard.string(forKey: "pendingChatUpdate") {
                    print("   - Найдено отложенное обновление: \(chatId)")
                    self?.refreshChatFromPush(chatId: chatId)
                    UserDefaults.standard.removeObject(forKey: "pendingChatUpdate")
                }
                
                // 🔥 ПРОВЕРЯЕМ НЕПРОЧИТАННЫЕ СООБЩЕНИЯ
                self?.checkForNewMessagesAfterMarkingAsRead()
            }
            
            // Сохраняем токены
            notificationTokens = [ token2, token3, token4, token5]
            
            print("✅ Все слушатели уведомлений настроены: \(notificationTokens.count)")
        }
        
        // 🔥 УДАЛЕНИЕ СЛУШАТЕЛЕЙ
        private func removeNotificationListeners() {
            print("🔕 Удаление слушателей уведомлений")
            for token in notificationTokens {
                NotificationCenter.default.removeObserver(token)
            }
            notificationTokens.removeAll()
        }
        
        // 🔥 FALLBACK POLLING (на случай если push не работают)
        func startFallbackPolling(interval: TimeInterval = 120.0) {      /// 2 минуты
            stopFallbackPolling()
            
            print("⏰ Запуск fallback polling каждые \(interval) секунд")
            
            fallbackTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                
                print("🔄 Fallback проверка: \(Date())")
                
                // 🔥 ПРОВЕРЯЕМ ТОЛЬКО ЕСЛИ ПРИЛОЖЕНИЕ АКТИВНО
                if UIApplication.shared.applicationState == .active {
                    // Легкая проверка только для активных чатов
                    self.performLightweightSync()
                }
            }
        }
        
        func stopFallbackPolling() {
            fallbackTimer?.invalidate()
            fallbackTimer = nil
            print("⏹️ Остановлен fallback polling")
        }
        
        private func performLightweightSync() {
            print("🔄 Легкая синхронизация")
            
            // 1. Проверяем только чаты где были недавно сообщения
            let recentChatIds = Array(preloadedMessages.keys.prefix(5)) // 5 последних чатов
            
            if recentChatIds.isEmpty {
                // Если нет чатов - загружаем список
                loadChats() // Cannot find 'loadUserChats' in scope
                return
            }
            
            // 2. Проверяем только последние 5 чатов
            for chatId in recentChatIds {
                YandexDBManager.shared.refreshChatLightweight(chatId: chatId) { [weak self] result in
                    switch result {
                    case .success(let messages):
                        // Обновляем кэш если есть новые сообщения
                        let oldCount = self?.preloadedMessages[chatId]?.count ?? 0
                        if messages.count > oldCount {
                            self?.preloadedMessages[chatId] = messages
                            print("✅ Fallback: обновлен чат \(chatId)")
                            
                            // Проверяем непрочитанные
                            self?.checkForNewMessagesAfterMarkingAsRead()
                        }
                    case .failure(let error):
                        print("❌ Fallback ошибка: \(error)")
                    }
                }
            }
        }
        
    

    
    
    
        // 🔥 ФУНКЦИЯ ОБНОВЛЕНИЯ ЧАТА ИЗ PUSH
        func refreshChatFromPush(chatId: String, isNewChat: Bool = false) {
            print("🔄 Обновление чата из push: \(chatId)")
            
            if isNewChat {
                print("🎉 Это новый чат, загружаем информацию...")
                // Загружаем список чатов (новый появится)
                loadChats() // Cannot find 'loadUserChats' in scope
            }
            
            // Легкое обновление (только 10 последних сообщений)
            YandexDBManager.shared.refreshChatLightweight(chatId: chatId) { [weak self] result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let freshMessages):
                        // 🔥 ОБНОВЛЯЕМ КЭШ
                        self?.preloadedMessages[chatId] = freshMessages
                        
                        // 🔥 ОБНОВЛЯЕМ ИКОНКУ ЕСЛИ ЕСТЬ НЕПРОЧИТАННЫЕ
                        let unreadCount = freshMessages.filter {
                            $0.senderId != self?.myidProffile && !$0.isRead
                        }.count
                        
                        if unreadCount > 0 {
                            self?.newMessageIcon = "message.badge.filled.fill"
                            self?.newMessageID = chatId
                            print("📱 Иконка обновлена: есть \(unreadCount) непрочитанных")
                        }
                        
                        print("✅ Чат обновлен из push: \(freshMessages.count) сообщений")
                        
                    case .failure(let error):
                        print("❌ Ошибка обновления чата из push: \(error)")
                    }
                }
            }
        }
        
        // 🔥 ПРОВЕРКА ОТЛОЖЕННЫХ ОБНОВЛЕНИЙ ПРИ ЗАПУСКЕ
        func checkPendingUpdates() {
            print("🔍 Проверка отложенных обновлений")
            
            // Проверяем есть ли обновления из фона
            if let chatId = UserDefaults.standard.string(forKey: "pendingChatUpdate") {
                print("🔄 Найдено отложенное обновление чата: \(chatId)")
                refreshChatFromPush(chatId: chatId)
                UserDefaults.standard.removeObject(forKey: "pendingChatUpdate")
            }
            
            // Проверяем флаг о непрочитанных
            let hasUnread = UserDefaults.standard.bool(forKey: "hasUnreadMessages")
            if hasUnread {
                print("📱 Есть непрочитанные сообщения из фона")
                newMessageIcon = "message.badge.filled.fill"
                UserDefaults.standard.set(false, forKey: "hasUnreadMessages")
            }
        }
        
        // 🔥 ЗАПУСК ПРИЛОЖЕНИЯ (ЗАГРУЗКА ВСЕХ ДАННЫХ)
        func launchApp() {
            print("🚀 Запуск приложения - начальная загрузка данных")
            
            // 1. Проверяем отложенные обновления
            checkPendingUpdates()
            
            // 2. Загружаем все чаты + по 30 сообщений в каждый
            loadInitialChatData() //‼️ если вызвать слишком рано - то ошибка входа - так как запрашивает
            
            // 3. Запускаем fallback polling (раз в 2 минуты)
            startFallbackPolling()
            
            // 🔥 ЗАГРУЖАЕМ ЧАТЫ С ПОЛЬЗОВАТЕЛЯМИ
            loadChats()
        }
        
    

    
    
    
    
    
    
    
        // 🔥 ФУНКЦИЯ ДЛЯ ОТКРЫТИЯ ПРИЛОЖЕНИЯ ИЗ PUSH
        func appDidBecomeActiveFromBackground() {
            print("📱 Приложение стало активным из фона")
            
            // Быстрая проверка обновлений
            if UserDefaults.standard.bool(forKey: "hasUnreadMessages") {
                print("🔄 Быстрая синхронизация после фона")
                performLightweightSync()
            }
        }
    
    
    // ФУНКЦИЮ ДЛЯ ЗАГРУЗКИ ЧАТОВ:
    func loadChats(completion: (() -> Void)? = nil, retryCount: Int = 3, delay: TimeInterval = 2.0) {
        guard !myidProffile.isEmpty else {
            completion?()
            return
        }
        
        YandexDBManager.shared.getUserChats { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let newChats):
                    self?.chats = newChats
                    self?.loadUsersInfoForChats()
                    print("✅ Чаты загружены: \(newChats.count) шт.")
                    completion?()
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки чатов loadChats: \(error)")
                    
                    if retryCount > 0 {
                        print("🔄 Повтор через \(delay) секунд... (осталось попыток: \(retryCount))")
                        
                        // Повтор с экспоненциальной задержкой
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            self?.loadChats(
                                completion: completion,
                                retryCount: retryCount - 1,
                                delay: min(delay * 1.5, 15.0) // Увеличиваем задержку, но не более 10 секунд
                            )
                        }
                    } else {
                        print("❌ Превышено количество попыток загрузки чатов")
                        completion?()
                    }
                }
            }
        }
    }
    
    
    
    
    
    
    
    
    /// ДОБАВИТЬ НОВУЮ КАРТОЧКУ
    func addCard(title: String, description: String, type: String) {
      //  print("добавилась картчка в cellAllInfo ====================")
        self.cellAllInfo.append([
            [GoalCell(title: title, description: description, progress: "50", color: "yellow", opacity: "1", url: "1qq", url2: "2qq", imd: UUID().uuidString, numbWin: 0, numbGoal: 0, identType: type )],
            
            [GoalCell(title: "шаг 1", description: " way step by step", progress: "99", color: "yellow", opacity: "0.9", url: "", url2: "ссылка на фото", imd: "5", numbWin: 0, numbGoal: 1, identType: "")],
          
            [GoalCell(title: "шаг 2", description: " step by step", progress: "98", color: "yellow", opacity: "0.8", url: "ссылка на фото", url2: "", imd: "6", numbWin: 0, numbGoal: 1, identType: "")],
        
            [GoalCell(title: "шаг 3", description: "About way step by step", progress: "71", color: "yellow", opacity: "0.9", url: "ссылка на фото", url2: "", imd: "7", numbWin: 0, numbGoal: 1, identType: "")]
        ])
    }
    
    
    /// ПЕРЕХОД НА РОАД МАП
    func extractCellRoadMap(idWhose: String, id: String, completion: @escaping () -> Void) {
        if idWhose == self.myidProffile {
            for i in self.cellAllInfo {
                if i[0][0].imd == id {
                    arrayCells.removeAll()
                    self.arrayCells = i
                }
            }
        } else {
            for i in self.cellAllInfoAlien {
                if i[0][0].imd == id {
                    arrayCellsAlien.removeAll()
                    self.arrayCellsAlien = i
                }
            }
        }
 //       print("общие даннные= \(self.cellAllInfo)")
  //      print(" сделал экстракт=\(self.arrayCells)")
        completion()
    }
    
    
    
    /// ОБЬЕДЕНИЕ ОТКРЫТОГО МАССИВА ЯЧЕЕК С ОСНОВНЫМ МАССИВОМ ВСЕХ КАРТОЧЕК при ыфходе из роад-мапа
    func unionArrays(idWhose: String, completion: @escaping () -> Void) {
        
        if idWhose == self.myidProffile {
            
            guard !arrayCells.isEmpty, !arrayCells[0].isEmpty else { return }
            
            let idExtracted = arrayCells[0][0].imd
            
            if let groupIndex = cellAllInfo.firstIndex(where: { !$0.isEmpty && !$0[0].isEmpty && $0[0][0].imd == idExtracted }) {
                
                cellAllInfo[groupIndex] = arrayCells
                
                //         print("исправелнный cellAllInfo= \(cellAllInfo)")
            }
        } else {
            guard !arrayCellsAlien.isEmpty, !arrayCellsAlien[0].isEmpty else { return }
            
            let idExtracted = arrayCellsAlien[0][0].imd
            
            if let groupIndex = cellAllInfoAlien.firstIndex(where: { !$0.isEmpty && !$0[0].isEmpty && $0[0][0].imd == idExtracted }) {
                
                cellAllInfoAlien[groupIndex] = arrayCellsAlien
                
                //         print("исправелнный cellAllInfoAlien= \(cellAllInfoAlien)")
            }
        }
        
        completion()
    }
    
    
    ///удаляет нужную ячейку на экране FirstScrin
    func removeCell(id: String){
        for (columnIndex, column) in self.cellAllInfo.enumerated() {
            for (_, row) in column.enumerated() {
                for (_, cell) in row.enumerated() {
                    if cell.imd == id {
                        self.cellAllInfo.remove(at: columnIndex)
                    }
                }
            }
        }
    }
    
    ///удаляет нужную ячейку на экране ROAD_MAP
    func removeCellinRoadmap(collon: Int, indexCell: Int) {
        
        print("массив перед удаления \(arrayCells)")
        
        guard arrayCells.indices.contains(collon) else {
            print("Ошибка: колонка \(collon) не существует")
            return
        }
        
        guard arrayCells[collon].indices.contains(indexCell) else {
            print("Ошибка: индекс \(indexCell) в колонке \(collon) не существует")
            return
        }
        if indexCell != 0 {
            arrayCells[collon].remove(at: indexCell)
        } else {
            print("нулевой элемент не удаляется")
            // создать алерт
        }
         print("массив после удаления \(arrayCells)")
        
    }

    
    
    ///добавляет новую ячейку в нужную колонну
    func addCell(collon: Int){
        self.arrayCells[collon].append(GoalCell(title: "step", description: "описание", progress: "90", color: "blue", opacity: "1", url: "q", url2: "w", imd: "e", numbWin: 0, numbGoal: 0, identType: ""))
    }
    
    
    /// меняет цвет ячейки роад мапа
    func redactCell(collon: Int, row: Int, newcollor: String){
        self.arrayCells[collon][row].color = newcollor
    }
    
    
    /// меняет прозрачность ячейки роад мапа
    func redactCellOpacity(collon: Int, row: Int, newopacity: Double){
        let value = String(newopacity)
        self.arrayCells[collon][row].opacity = value
    }
    
    
    /// меняет прогресс ячейки роад мапа
    func redactCellProgress(collon: Int, row: Int, newProgress: Double){
        let value: String = String(newProgress)
        self.arrayCells[collon][row].progress = value
    }
    
    
    ///вычисление числа достижений и целей для каждой карточки моих
    func countNumbWinAndGoal(idWhose: String,  complete: @escaping () -> Void) {
        
        if idWhose == self.myidProffile {
            
            for (columnIndex, column) in self.cellAllInfo.enumerated() {
                var countWin = 0
                var countGoal = 0
                
                //  print("------=====-------=====--- приход перед подсчетом числа достиж и целей\(cellAllInfo)")
                
                for rowIndex in 1..<column.count {
                    
                    for cellIndex in 0..<column[rowIndex].count {
                        
                        countWin += self.cellAllInfo[columnIndex][rowIndex][cellIndex].numbWin
                        countGoal += self.cellAllInfo[columnIndex][rowIndex][cellIndex].numbGoal
                    }
                }
                
                self.cellAllInfo[columnIndex][0][0].numbGoal = countGoal
                self.cellAllInfo[columnIndex][0][0].numbWin = countWin
            }
        } else {
            //cоздание чужих данных
            for (columnIndex, column) in self.cellAllInfoAlien.enumerated() {
                var countWin = 0
                var countGoal = 0
                
                //  print("------=====-------=====--- приход перед подсчетом числа достиж и целей\(cellAllInfo)")
                
                for rowIndex in 1..<column.count {
                    
                    for cellIndex in 0..<column[rowIndex].count {
                        
                        countWin += self.cellAllInfoAlien[columnIndex][rowIndex][cellIndex].numbWin
                        countGoal += self.cellAllInfoAlien[columnIndex][rowIndex][cellIndex].numbGoal
                    }
                }
                
                self.cellAllInfoAlien[columnIndex][0][0].numbGoal = countGoal
                self.cellAllInfoAlien[columnIndex][0][0].numbWin = countWin
            }
        }
        countAllWinsGoal(idWhose: idWhose)
        complete()
    }
    
    
    /// подсчет всего общего кол-ва побед и целей моих
    func countAllWinsGoal(idWhose: String) {
       
        if idWhose == self.myidProffile {
            
            var rezaltWin = 0
            var rezaltGoal = 0
            
            for i in self.cellAllInfo {
                rezaltGoal += i[0][0].numbGoal
                rezaltWin  += i[0][0].numbWin
            }
            rezaltWinAll = String(rezaltWin)
            rezaltGoalAll = String(rezaltGoal)
        } else {
            // созадание чужих данных
            var rezaltWin = 0
            var rezaltGoal = 0
            
            for i in self.cellAllInfoAlien {
                rezaltGoal += i[0][0].numbGoal
                rezaltWin  += i[0][0].numbWin
            }
            rezaltWinAllAlien = String(rezaltWin)
            rezaltGoalAllAlien = String(rezaltGoal)
        }
    }

    
    /// меняет цвет большой ячейки first scrin
    func redactCellColorFirstScreen(newcollor: String, id: String) {
        for (columnIndex, column) in self.cellAllInfo.enumerated() {
            for (rowIndex, row) in column.enumerated() {
                for (cellIndex, cell) in row.enumerated() {
                    if cell.id == id {
                        self.cellAllInfo[columnIndex][rowIndex][cellIndex].color = newcollor
       //                 print(" новое значение цвета\(self.cellAllInfo[columnIndex][rowIndex][cellIndex].color)")
                    }
                }
            }
        }
    }
    
    
    /// меняет тайтл и описание большой ячейки first scrin
    func redactCellTitle_Discription_FirstScreen(newTitle: String, newDiscription: String, id: String) {
        for (columnIndex, column) in self.cellAllInfo.enumerated() {
            for (rowIndex, row) in column.enumerated() {
                for (cellIndex, cell) in row.enumerated() {
                    if cell.id == id {
                        self.cellAllInfo[columnIndex][rowIndex][cellIndex].title = newTitle
                        self.cellAllInfo[columnIndex][rowIndex][cellIndex].description = newDiscription
                    }
                }
            }
        }
    }
    
    
    
    /// добавить в конкретный массив локаций по его iD новое место
    func addPlaseInArrayAllLocates(id: String, namePlace: String, commentPlace: String, url1: String, url2: String, idPlace: String) {
        print("запуск функции добавления локации в страну 🐳🐳🐳🐳🐳🐳")
        
        guard let index = userLocalesInfo.arrayLocateInfo.firstIndex(where: { $0.id == id }) else {
            print("❌ Локация с id \(id) не найдена")
            return
        }
        
        let newPlace = place(place: namePlace,
                            comment2: commentPlace,
                            url1: url1,
                            url2: url2,
                            idPlace: idPlace)
        
        userLocalesInfo.arrayLocateInfo[index].place.append(newPlace)
        print("✅ Место '\(namePlace)' добавлено в локацию")
    }

    
    /// меняет прозрачнось   большой ячейки first scrin
    func redactCellOpacitiFirstScreen(newOpacity: Double, id: String) {
        for (columnIndex, column) in self.cellAllInfo.enumerated() {
            for (rowIndex, row) in column.enumerated() {
                for (cellIndex, cell) in row.enumerated() {
                    if cell.id == id {
                        let value: String = String(newOpacity)
                    //    print("старое значение  \(self.cellAllInfo[columnIndex][rowIndex][cellIndex].opacity)")
                        self.cellAllInfo[columnIndex][rowIndex][cellIndex].opacity = value  // поменял значение - значит и во view  FirstScrin все должно обновиться но этгого не происходит
                     //   print("новое значение прозрачности \(newOpacity)")
                   //     print("новое значение  \(self.cellAllInfo[columnIndex][rowIndex][cellIndex].opacity)")
                       // self.objectWillChange.send()
                    }
                }
            }
        }
    }
    
    
    ///
    
 
    //MARK:  seett ЯНДЕКС ♻️♻️ ЗАГРУЗКА ОСНОВНЫХ  ДАННЫХ ПРИ ВЫЗОВЕ ЭТОЙ ФУНКЦИИ ЕСЛИ ДАТЬ ЕЙ uid
    func seett(yandex_id: String, compleet: @escaping () -> Void) { // uid - пока что буду подставлятьт туда яндекс-id
        print("✈️✈️✈️✈️ id- юзера \(yandex_id)")
        
        print("🔍 SEETT CALLED with yandex_id: \(yandex_id)")
        
        // Проверяем что JWT уже сохранен
            if KeychainHelper.shared.get(for: "internalJWT") == nil {
                print("❌ JWT еще не сохранен в Keychain! Ждем...")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    // Повторяем попытку через полсекунды
                    self.seett(yandex_id: yandex_id, compleet: compleet)
                }
                return
            }
            
            print("✅ JWT найден, загружаем данные...")
        
        if yandex_id == self.myidProffile { // случай загрузки моих данных
            
            YandexDBManager.shared.getUserDataWithTokenRefresh(yandexId: yandex_id) { profile, cells, locates, keywords, uid, error in
                
                DispatchQueue.main.async {
                    
                    if let error = error {
                        print("🆘🆘🆘Ошибка загрузки данных пользователя: \(error.localizedDescription)🆘🆘🆘")
                        return
                    }
                    
                    self.cellAllInfo.removeAll()
                    self.userLocalesInfo.arrayLocateInfo.removeAll()
                    
                    self.userProfile = profile ?? UserDataProfile()                                          // сохранил профиль
                    self.cellAllInfo = cells?.arrayAllCellsInfo ?? UserDataCellsInfo().arrayAllCellsInfo          // сохранил цели/достижения
                    self.userLocalesInfo = locates ?? LocatesUser()                                               // сохранил локации
                    
                    print("🫡🫡🫡🫡🫡🫡🫡🫡🫡\(self.userProfile)") // registrationDate: "2025-11-29T20:12:17.816Z ???
                    
                    self.keysSearch = keywords ?? [ self.userProfile.name,  self.userProfile.country,  self.userProfile.profession,  self.userProfile.language]
                    ///========================
                    
                    ///========================
                    self.countNumbWinAndGoal(idWhose: yandex_id) {}                                                                    // подсчитал число побед - достижений
                    //       print("подсчитал число побед - достижений\(self.cellAllInfo)")
                    self.arIDusers.isEmpty ? (self.arIDusers.append(yandex_id)) : ()
                    
                    self.udateSearchKeys() // собираю массив ключей для поиска
                    
                    compleet() // внутри асинхронного кода
                }
            }
        } else {
           //  загрузка чужих данных
            YandexDBManager.shared.getUserDataWithTokenRefresh(yandexId: yandex_id) { profile, cells, locates, keywords, uid, error in
                print("🧊🧊🧊🧊🧊🧊🧊🧊")
                DispatchQueue.main.async {
                   print("🍀🍀🍀🍀🍀🍀")
                    if let error = error {
                        print("🆘🆘Ошибка загрузки данных другого пользователя: \(error.localizedDescription)🆘🆘")
                        return
                    }
                    
                    self.AlienidProffile = yandex_id
                    
                    self.cellAllInfoAlien.removeAll()
                    self.userLocalesInfoAlien.arrayLocateInfo.removeAll()
                    
                    self.userProfileAlien = profile ?? UserDataProfile()  // сохранил профиль
                    self.cellAllInfoAlien = cells?.arrayAllCellsInfo ?? UserDataCellsInfo().arrayAllCellsInfo    // сохранил цели/достижения
                    self.userLocalesInfoAlien = locates ?? LocatesUser()      // сохранил локации
                    self.arIDusers.isEmpty ? (self.arIDusers.append(yandex_id)) : () // ?
                    self.countNumbWinAndGoal(idWhose: yandex_id) {} // подсчитал число побед - достижений
           //         print("😌😌😌😌😌😌😌")
                    compleet() // внутри асинхронного кода
                }
            }
        }
    }
    
    
    /// ФОРМИРУЕТ ИЗ ВСЕХ ДАННЫХ КЛЮЧЕВИКИ И ПЕРЕЗАПИСЫВАЕТ ИХ и обновляет F-B
    public func udateSearchKeys(){
        print("🎖️🎖️вызов функции udateSearchKeys")
        self.keysSearch = [] // зачистил
        
        for i in  self.cellAllInfo {
            for j in i {
                for l in j {
                    print("-----------ключ------------\(l.title)")
                    self.keysSearch += processStringToWords(l.title)
                }
            }
        }
        
        for i in  self.userLocalesInfo.arrayLocateInfo {
            self.keysSearch.append(i.country)
            for j in i.place {
                print("-----------ключ------------\(j.place)")
                self.keysSearch += processStringToWords(j.place)
            }
        }
        
        self.keysSearch += processStringToWords(self.userProfile.language)
        self.keysSearch += processStringToWords(self.userProfile.name)
        self.keysSearch +=  processStringToWords(self.userProfile.profession)
        self.keysSearch +=  processStringToWords(self.userProfile.country)
        self.keysSearch += processStringToWords(self.userProfile.statusUser)
        
        self.keysSearch += processStringToWords(self.userProfile.nickName)
        self.keysSearch += processStringToWords(self.userProfile.placeOfResidence)
        self.keysSearch += processStringToWords(self.userProfile.rating)
        self.keysSearch += processStringToWords(self.userProfile.secondLanguage)
       
        
        
        
        
    //    print("-------проверка ключей от карточек и локаций   \(self.keysSearch)")
        
        // фильтр на дубликаты и пустые строки
        self.keysSearch = Array(Set(self.keysSearch.filter { !$0.isEmpty }))
      
        DispatchQueue.main.async {
                 
            self.updateUserDatakeysSearch {   // сохраняю на f-b
                print(" ✅🩵🩵🩵 Данные🩵🩵 🩵+++ключей++++🩵 для поиска🩵🩵🩵 обновлены🩵🩵🩵 успешно ")
            }
        }
        
    }
    
    
    //MARK: ПОДГОТОВКА СЛОВ ДЛЯ ЗАПИСЬ В КЛЮЧЕВИКИ
    func processStringToWords(_ input: String) -> [String] {
        // 1. Разбиваем строку на компоненты по пробелам
        let words = input.components(separatedBy: .whitespaces)
        
        // 2. Обрабатываем каждое слово:
        return words.map { word in
            // Удаляем пробелы в начале и конце
            let trimmed = word.trimmingCharacters(in: .whitespaces)
            // Приводим к нижнему регистру
            return trimmed.lowercased()
        }
        // 3. Фильтруем пустые строки (если были множественные пробелы)
       // .filter { !$0.isEmpty }
        
        // 3. Фильтруем пустые строки и числа
           .filter { word in
               !word.isEmpty && !isNumber(word)
           }
    }
    private func isNumber(_ string: String) -> Bool {
        let numberRegex = "^[0-9]+$" // Регулярное выражение для чисел
        return string.range(of: numberRegex, options: .regularExpression) != nil
    }
    

    //MARK: ОБНОВЛЕНИЕ USER_PROFILE_INFO   ЯНДЕКС ♻️♻️
    func updateUserData(completion: @escaping() -> Void) {
        print("🔄 Начинаем обновление данных пользователя USER_PROFILE_INFO...")
        
        YandexDBManager.shared.updateUserDataProfileInfo(uid: self.myidProffile, profileInfo: self.userProfile) { success, error in
            DispatchQueue.main.async {
                if success {
                    print("✅ ✅Данные✅ USER_PROFILE_INFO✅ ✅успешно✅ ✅отправлены✅ ✅на✅ ✅обновление✅")
                    
                    // обновить ключевики
                    self.udateSearchKeys()
                    
                } else {
                    print("❌ Ошибка USER_PROFILE_INFO обновления: \(error ?? "unknown")")
                }
                completion() // 🔥 ВЫЗЫВАЕМ completion ТОЛЬКО ПОСЛЕ ЗАВЕРШЕНИЯ
            }
        }
    }
    
    
    //MARK:  обновление cellAllInfo на  ЯНДЕКС ♻️♻️
    func updateCellAllInfo(completion: @escaping() -> Void){
     //   print(" updateCellAllInfo  картчка в cellAllInfo ====================")
      
        YandexDBManager.shared.updateUserDataCellAllInfo(uid: self.myidProffile, cellData: self.cellAllInfo) { success, error in
            
            DispatchQueue.main.async {
                if success {
                    print("✅ Данные USER_PROFILE_INFO успешно отправлены на обновление")
                } else {
                    print("❌ Ошибка USER_PROFILE_INFO обновления: \(error ?? "unknown")")
                }
                completion() // 🔥 ВЫЗЫВАЕМ completion ТОЛЬКО ПОСЛЕ ЗАВЕРШЕНИЯ
            }
            
        }
    }
    
    
        
    //MARK:  обновление LocatesUser на  ЯНДЕКС ♻️♻️
    func updateUserDataLocatesUser(completion: @escaping() -> Void){
        print("😍то что едет на обновление \(self.userLocalesInfo)")
        print("😍😍😍😍= \(self.myidProffile)")
        
        YandexDBManager.shared.updateUserDataLocatesUser(uid: self.myidProffile, locatesData: self.userLocalesInfo.arrayLocateInfo) { success, error in
            
            DispatchQueue.main.async {
                if success {
                    print("✅ Данные LocatesUser успешно отправлены на обновление")
                } else {
                    print("❌ Ошибка обновления: LocatesUser \(error ?? "unknown")")
                }
                completion() // 🔥 ВЫЗЫВАЕМ completion ТОЛЬКО ПОСЛЕ ЗАВЕРШЕНИЯ
            }
            
        }
        
        
    }
   
    
    //MARK:  обновление keysSearch на  ЯНДЕКС ♻️♻️
    func updateUserDatakeysSearch(completion: @escaping() -> Void){
        
        YandexDBManager.shared.updateUserDatakeysSearch(uid: self.myidProffile, keysSearchData:  self.keysSearch) { success, errorrrr in
            DispatchQueue.main.async {
                if success {
                    print("✅ Данные keysSearch успешно отправлены на обновление")
                } else {
                    print("❌ Ошибка обновления: keysSearch \(errorrrr ?? "unknown")") // keysSearch Invalid JWT token
                }
                completion() // 🔥 ВЫЗЫВАЕМ completion ТОЛЬКО ПОСЛЕ ЗАВЕРШЕНИЯ
            }
        }
    }
    
    

    
    
    
    
    
    
    
  
    // ПОИСК ПО ПОЛЬЗОВАТЕЛЯМ С ПАГИНАЦИЕЙ
    func getUserData(keySearch: [String], loadMore: Bool = false, completion: @escaping () -> Void) {
        // Если это не подгрузка, сбрасываем состояние
        if !loadMore {
            self.arraySearchRezalt = []
            self.lastDocument = nil
            self.hasMoreData = true
        }
        
        // Если уже загружаем или нет данных - выходим
        guard !isFetching && (loadMore ? hasMoreData : true) else {
            completion()
            return
        }
        
        isFetching = true
        
        YandexDBManager.shared.searchUsersByMultipleKeywords(
            keywords: keySearch,
            lastDocument: loadMore ? lastDocument : nil
        ) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isFetching = false
                
                switch result {
                case .success(let data):
                    let users = data.users
                    let lastDocument = data.lastDocument
                    
                    if loadMore {
                        self.arraySearchRezalt.append(contentsOf: users)
                    } else {
                        self.arraySearchRezalt = users
                    }
                    
                    // Обновляем счетчики релевантности для всех пользователей
                    for index in self.arraySearchRezalt.indices {
                        let newValue = self.countCoincidence(arrayUserKeys: self.arraySearchRezalt[index].relevantOFmyKeys)
                        self.arraySearchRezalt[index].countRelevantToMyKeys = newValue.0
                        self.arraySearchRezalt[index].countRelClear = newValue.1
                    }
                    
                    self.lastDocument = lastDocument
                    self.hasMoreData = !users.isEmpty && lastDocument != nil
                    
                    print("😜😜😜😜😜😜 Загружено пользователей: \(self.arraySearchRezalt.count), Есть еще данные: \(self.hasMoreData)")
                    
                case .failure(let error):
                    print("Ошибка поиска: \(error.localizedDescription)")
                    if !loadMore {
                        self.arraySearchRezalt = []
                    }
                }
                completion()
            }
        }
    }
    
        // Функция для подгрузки следующих данных
        func loadMoreUsers(keySearch: [String], completion: @escaping () -> Void) {
            getUserData(keySearch: keySearch, loadMore: true, completion: completion)
        }
        
        // Сброс состояния пагинации
        func resetPagination() {
            lastDocument = nil
            hasMoreData = true
            isFetching = false
        }
    
    
    /// процент совпадений ключей другого юзера с моими ключами
    func countCoincidence(arrayUserKeys: [String]) -> (Int, Int) {
        guard !self.keysSearch.isEmpty else { return (0,0) }
        
        let myKeys = Set(self.keysSearch)
        
        print("😗my😗Keys=\(self.keysSearch)")
                         
        let anotherKeys = Set(arrayUserKeys)
        
        print("😗myKeys=\(myKeys)")
        print("😗anotherKeys=\(anotherKeys)")
        
        
        
        let countIntersection = myKeys.intersection(anotherKeys).count
        
        print("😗countIntersection=\(countIntersection)")

        let percent = (countIntersection * 100) / myKeys.count
        
        print("😗percent=\(percent)")
        
        return (percent, countIntersection)
    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
  
       
       // Вызывать этот метод при загрузке чатов
    private func loadPreviewForAllChats(chats: [Chat], completion: @escaping () -> Void) {
            let group = DispatchGroup()
            
            for chat in chats {
                group.enter()
                
                let participants = [myidProffile, chat.otherUserId].sorted()
                let chatId = participants.joined(separator: "_")
                
                YandexDBManager.shared.getEncryptedMessagesWithPagination(
                    chatId: chatId,
                    user1: myidProffile,
                    user2: chat.otherUserId,
                    limit: 30,
                    offset: 0
                ) { [weak self] result in
                    DispatchQueue.main.async {
                        switch result {
                        case .success(let messages):
                            // 🔥 ТОЛЬКО СОХРАНЯЕМ СООБЩЕНИЯ, НЕ ПРЕДЗАГРУЖАЕМ МЕДИА
                            self?.preloadedMessages[chatId] = messages
                            
                            let chatWithPreview = ChatWithPreview(
                                chat: chat,
                                messages: messages,
                                hasMoreMessages: messages.count == 30
                            )
                            self?.chatsWithPreview[chatId] = chatWithPreview
                            
                        case .failure(let error):
                            print("❌ Ошибка загрузки предпросмотра: \(error)")
                        }
                        
                        group.leave()
                    }
                }
            }
            
            group.notify(queue: .main) {
                completion()
            }
        }
    
    
    
    
    
    
    
    
    
    
 ///==================
    //MARK:  ЗАГРУЗКА И ПРОСЛУШИВАНИЕ ЧАТОВ -------------------------------------------------


    
    
// тупо проверка есть ли в чате непрочитанные сообщения
    private func checkForNewMessages(newChats: [Chat]) {
        let currentUserID = self.myidProffile
        var hasNewMessages = false
        
        print("🔍🔍🔍🔍🔍🔍🔍 ПРОВЕРКА НОВЫХ СООБЩЕНИЙ 🔍🔍🔍🔍🔍🔍🔍")
        
        for (chatId, messages) in preloadedMessages {
            print("\n--- Анализ чата \(chatId) ---")
            
            // Ищем непрочитанные сообщения от собеседника
            let unreadMessages = messages.filter { message in
                let isFromOther = message.senderId != currentUserID
                let isUnread = !message.isRead
                return isFromOther && isUnread
            }
            
            print("   - Непрочитанных от собеседника: \(unreadMessages.count)")
            
            if !unreadMessages.isEmpty {
                // Берем самое последнее непрочитанное
                if let latestMessage = unreadMessages.sorted(by: { $0.timestamp > $1.timestamp }).first {
                    print("   - Последнее: ID: \(latestMessage.id), текст: \(latestMessage.text)")
                    print("🎯🎯🎯 ОБНАРУЖЕНЫ НЕПРОЧИТАННЫЕ СООБЩЕНИЯ! 🎯🎯🎯")
                    hasNewMessages = true
                }
            }
        }
        
        // Обновляем UI
        DispatchQueue.main.async {
            self.newMessageIcon = hasNewMessages ? "message.badge.filled.fill" : "message.fill"
            print("📱 Иконка установлена: \(self.newMessageIcon)")
        }
        
        print("🔍🔍🔍🔍🔍🔍🔍 КОНЕЦ ПРОВЕРКИ 🔍🔍🔍🔍🔍🔍🔍\n")
    }
    
    
    
    

    //Смена иконки сообщений
    func resetMessageIcon() {
        print("🔄 Сброс иконки сообщений")
        newMessageIcon = "message.fill"
        newMessageID = ""
        newMessageForScroll = false
        print("   - Иконка: message.fill")
        print("   - newMessageID очищен")
    }
    
    
    


    
    // Сохраняем время последнего сообщения
     func saveLastMessageTimestamps() {
        let timestampsDict = lastMessageTimestamps.mapValues { $0.timeIntervalSince1970 }
        UserDefaults.standard.set(timestampsDict, forKey: "lastMessageTimestamps")
    }

    
    // Загружаем при старте
     func loadLastMessageTimestamps() {
        if let saved = UserDefaults.standard.dictionary(forKey: "lastMessageTimestamps") as? [String: TimeInterval] {
            lastMessageTimestamps = saved.mapValues { Date(timeIntervalSince1970: $0) }
        }
    }
    
/// ниже новое
    func loadUserInfoForChat(userId: String, completion: @escaping () -> Void) {
        // Check if we already have this user's info
        if chatUsersInfo[userId] == nil {

            YandexDBManager.shared.getUserInfo(uid: userId) { name, profession, profileUserData in
                
                DispatchQueue.main.async {
                    if let name = name, let profession = profession {
                        self.chatUsersInfo[userId] = (
                            name: name,
                            profession: profession,
                            profession2: profileUserData.profession,
                            language: profileUserData.language,
                            country: profileUserData.country,
                            avatarURL: profileUserData.avatar,
                            rating: profileUserData.rating,
                            nickName: profileUserData.nickName,
                            ratingAllInfo: profileUserData.ratingAllInfo
                        )
                    }
                    completion()
                }
            }
            
            
        } else {
            completion()
        }
    }
    /// вышено вое

    private func loadUsersInfoForChats() {
        let userIDsToLoad = chats
            .map { $0.otherUserId }
            .filter { !$0.isEmpty && chatUsersInfo[$0] == nil }
        
        for userId in userIDsToLoad {
            YandexDBManager.shared.getUserInfo(uid: userId) { [weak self] name, profession, profileUserData in
                DispatchQueue.main.async {
                    if let name = name, let profession = profession {
                        self?.chatUsersInfo[userId] = (
                            name: name,
                            profession: profession,
                            profession2: profileUserData.profession,
                            language: profileUserData.language,
                            country: profileUserData.country,
                            avatarURL: profileUserData.avatar,
                            rating: profileUserData.rating,
                            nickName: profileUserData.nickName,
                            ratingAllInfo: profileUserData.ratingAllInfo
                        )
                        // Обновляем UI если нужно
                        self?.objectWillChange.send()
                    } else {
                        print("❌ Не удалось загрузить информацию о пользователе: \(userId)")
                    }
                }
            }
        }
    }
    
    
    
    

    
    
    // В ViewModel добавьте:
    func checkForNewMessagesAfterMarkingAsRead(chatId: String? = nil) {
        print("🔍 ПРОВЕРКА НОВЫХ СООБЩЕНИЙ ПОСЛЕ ПРОЧТЕНИЯ")
        
        var hasUnreadMessages = false
        
        // Проверяем ВСЕ чаты
        for (currentChatId, messages) in preloadedMessages {
            // Если указан конкретный chatId - проверяем только его
            if let specifiedChatId = chatId, currentChatId != specifiedChatId {
                continue
            }
            
            let unreadMessages = messages.filter { message in
                message.senderId != myidProffile && !message.isRead
            }
            
            if !unreadMessages.isEmpty {
                print("📱 В чате \(currentChatId) есть непрочитанные: \(unreadMessages.count) шт.")
                hasUnreadMessages = true
                
                // Находим соответствующий чат для установки newMessageID
                if let chat = chats.first(where: {
                    let participants = [myidProffile, $0.otherUserId].sorted()
                    return participants.joined(separator: "_") == currentChatId
                }) {
                    newMessageID = chat.id
                }
                
                break // Нашли непрочитанные - выходим
            }
        }
        
        // 🔥 ОБНОВЛЯЕМ ИКОНКУ
        DispatchQueue.main.async {
            if hasUnreadMessages {
                print("📱 ИКОНКА: message.badge.filled.fill (есть непрочитанные)")
                self.newMessageIcon = "message.badge.filled.fill"
            } else {
                print("📱 ИКОНКА: message.fill (все прочитано)")
                self.newMessageIcon = "message.fill"
                self.newMessageID = ""
            }
            
            // 🔥 Отправляем уведомление для обновления UI
           // NotificationCenter.default.post(name: .messageIconUpdated, object: nil)
        }
    }
   
    
    
    
    
    
 
    
    
    //MARK: ниже новая пагинация для чатов и смс
    // 🔥 ЗАГРУЗКА ПРИ ЗАПУСКЕ ПРИЛОЖЕНИЯ
      func loadInitialChatData() {
          guard !myidProffile.isEmpty else { return }
          
          isLoadingInitialData = true
          print("🚀 Начальная загрузка всех чатов + по 30 сообщений в каждый")
          
          // 1. Загружаем чаты
          YandexDBManager.shared.getUserChats { [weak self] result in
              DispatchQueue.main.async {
                  switch result {
                  case .success(let chats):
                      print("✅✅✅✅✅✅✅✅✅✅✅✅✅ Чаты загружены: \(chats.count) шт.")
                      print("✅ Чаты загружены: \(chats) шт.")
                      self?.chats = chats
                      
                      // 2. Для каждого чата загружаем по 10 сообщений
                      self?.loadPreviewForAllChats(chats: chats) {
                          self?.isLoadingInitialData = false
                          print("🎉 Все данные загружены!")
                      }
                      
                  case .failure(let error):
                      print("❌ Ошибка загрузки чатов loadInitialChatData: \(error)")
                      self?.isLoadingInitialData = false
                  }
              }
          }
      }
      

      
      // 🔥 ЗАГРУЗКА БОЛЬШЕ СООБЩЕНИЙ ПРИ СКРОЛЛЕ
    func loadMoreMessages(chatId: String) {
        // 🔥 ИСПРАВЛЕНИЕ: создаем локальную переменную
        guard var chatPreview = chatsWithPreview[chatId] else { return }
        
        guard !chatPreview.isLoadingMore,
              chatPreview.hasMoreMessages else {
            return
        }
        
        chatPreview.isLoadingMore = true
        chatsWithPreview[chatId] = chatPreview
        
        let participants = chatId.split(separator: "_").map(String.init)
        guard participants.count == 2 else { return }
        
        let nextOffset = chatPreview.lastOffset + 10
        
        YandexDBManager.shared.getEncryptedMessagesWithPagination(
            chatId: chatId,
            user1: participants[0],
            user2: participants[1],
            limit: 30,
            offset: nextOffset
        ) { [weak self] result in
            DispatchQueue.main.async {
                // 🔥 ИСПРАВЛЕНИЕ: создаем копию для безопасного изменения
                guard var updatedPreview = self?.chatsWithPreview[chatId] else { return }
                
                updatedPreview.isLoadingMore = false
                
                switch result {
                case .success(let newMessages):
                    if newMessages.isEmpty {
                        updatedPreview.hasMoreMessages = false
                    } else {
                        // 🔥 ДОБАВЛЯЕМ К СУЩЕСТВУЮЩИМ
                        // Сначала старые сообщения, потом новые
                        let currentMessages = updatedPreview.messages
                        updatedPreview.messages = newMessages + currentMessages
                        updatedPreview.lastOffset = nextOffset
                        updatedPreview.hasMoreMessages = newMessages.count == 30
                        
                        // Обновляем общий кэш
                        self?.preloadedMessages[chatId] = updatedPreview.messages
                    }
                    
                    print("✅ Загружено еще \(newMessages.count) сообщений для чата \(chatId)")
                    
                case .failure(let error):
                    print("❌ Ошибка загрузки доп. сообщений: \(error)")
                }
                
                // 🔥 СОХРАНЯЕМ ОБНОВЛЕННУЮ СТРУКТУРУ
                self?.chatsWithPreview[chatId] = updatedPreview
            }
        }
    }
      
   
    //MARK: выше новая пагинация для чатов и смс
    
    
    
    
    
    
    
    
    
    
    
    /// ВОЗВРАЩАЕТ  ЦВЕТА В ЗАВИСИМОСТИ ОТ ТИПА ОБЬЕКТА И УСТАНОВКИ ПРОФИЛЯ
    func funcColorTheme(themeColorProfile: String) -> setColor {
        // "red" :  "orange" : "yellow" : "green" : "blue" : "purple" :  "pink" :  "gray" : cyan

//        if self.userProfile.themeColor == "gray"  {
//            self.userProfile.themeColor = "cyan"
//        }
        
        var needColor: Color
        
        switch themeColorProfile {
        case "red":
            needColor = Color(.red)
        case "orange":
            needColor = Color(.orange)
        case "yellow":
            needColor = Color(.yellow)
        case "green":
            needColor = Color(.green)
        case "blue":
            needColor = Color(.blue)
        case "purple":
            needColor = Color(.purple)
        case "pink":
            needColor = Color(.systemPink)
        case "gray":
            needColor = Color(.gray)
        case "cyan":
            needColor = Color(.blueTapped)
            
        default:
            
            needColor = Color(.cyan)
        }
        
        //дефолтный гулубо-зеленый цвет
        let rezalt = setColor(barFont: .white.opacity(0.3),
                              barIconBackG: .clear,
                              barIconForeG: .black.opacity(1),
                              barText: .black,
                              barSelectBackG: needColor.opacity(0.5),
                              
                              btnTopBackScreen: needColor,
                              
                              btnBigBackG: needColor,
                              btnBigForeG: .white,
                              btnBigBorder: .clear,
                              btnBigEmptyBack: .white,
                              btnBigEmptyFore: needColor,
                              btnBigEmptyBorder: needColor,
                              
                              textFieldBackG: needColor.opacity(0.2),
                              textFieldForeG: .black,
                              textFieldForeBorder: needColor,
                              
                              roadMapBaseCellBackG: needColor,
                              roadMapBaseCellForeG: .white,
                              
                              alertBackG: .white.opacity(0.98),
                              alertForeG: .black,
                              alertSliderFull: needColor,
                              alertSliderNull: .gray.opacity(0.4),
                              alertForeDelete: needColor,
                              alertBtnBackG: needColor,
                              alertBtnForeG: .black,
                              
                              winIconBigCard: needColor,
                              goalconBigCard: .black,
                              winIconTop: needColor,
                              goalconTop: needColor,
                              
                              progressRoadMapCardBackG: needColor,
                              progressRoadMapCardForeG: .black,
                              
                              textBlackForeAll: .black,
                              
                              bigCardJobForeTopG: .white,
                              bigCardJobForeDownG: .black,
                              bigCardJobWin: needColor,
                              bigCardJobScope: .black,
                              bigCardJobIconBackG: .white,
                              bigCardJobIconText: .black)

        return rezalt
    }
    
    /// кнопка
    func fbtnutn(focuse: Bool, size: CGFloat, iconS: String, idWhose: String, action: @escaping () -> Void) -> some View {
        
        VStack {
            Button(action: {
                action()
            }) {
                ZStack {
                    VStack {
                        Image(systemName: iconS)
                            .resizable()
                            .scaledToFit()
                            .frame(height: size)
                            .frame(width: size)
                            .padding(8)
                            // Применяем разные стили в зависимости от idWhose
                            .foregroundStyle(
                                idWhose == self.myidProffile
                                ? self.funcColorTheme(themeColorProfile: self.userProfile.themeColor).barIconForeG
                                : self.funcColorTheme(themeColorProfile: self.userProfileAlien.themeColor).barIconForeG
                            )
                            .background(
                                focuse
                                ? (idWhose == self.myidProffile
                                   ? self.funcColorTheme(themeColorProfile: self.userProfile.themeColor).barSelectBackG
                                   : self.funcColorTheme(themeColorProfile: self.userProfileAlien.themeColor).barSelectBackG)
                                : Color.clear
                            )
                            .cornerRadius(40)
                    }
                    .frame(width: 30, height: 30)
                    .padding(.top, 5)
                }
            }
        }
    }


    
    /// подвал
    func tapBar(sizeFrame: CGFloat, size: CGFloat, iconS: String, collorFront: Color, collorBack: Color, action: @escaping () -> Void) -> some View {
        
        VStack{
            Button(action: {
                action()
            }) {
                VStack {
                    Image(systemName: iconS)
                        .resizable()
                        .scaledToFit()
                        .frame(height: size)
                        .foregroundStyle(collorFront)
                    
                }
                .frame(width: sizeFrame, height: sizeFrame)
                .background(collorBack.opacity(0.5))
                .cornerRadius(10)
                .padding(.top, 5)
            }
        }
    }
    
    
    
    /// СЧИТАЕТ ЧИСЛО МЕСТ В СУММЕ СО ВСЕХ СТРАН
    func allCountPlace(idWhose: String) -> Int{
        var countAll = 0
        if idWhose == self.myidProffile {
            
          
            for i in self.userLocalesInfo.arrayLocateInfo {
                
                countAll += i.place.count
            }
         
        } else {
            // счет чужих мест
            for i in self.userLocalesInfoAlien.arrayLocateInfo {
                
                countAll += i.place.count
            }
        }
        
        return countAll
    }
    
    /// СЧИТАЕТ ЧИСЛО МЕСТ В СУММЕ В ОДНОЙ СТРАНЕ
    func allCountPlace(idWhose: String, country: String) -> Int{

        var cuntLocalCountry = 0
        if idWhose == self.myidProffile {
            
            for i in self.userLocalesInfo.arrayLocateInfo {
                if i.country == country{
                    
                    cuntLocalCountry += i.place.count
                }
            }
         
        } else { // тут ошибка в расчете - передать ей страну и сравнить
            // расчет чужих мест
            for i in self.userLocalesInfoAlien.arrayLocateInfo {
                if i.country == country{
                    
                    cuntLocalCountry += i.place.count
                }
            }
        }
        return cuntLocalCountry
    }
    
    ///ПРОВЕРКА СЛОВ НА ЗАПРЕЩЕНКУ
    func checkWord(text: String) -> Bool {
         var checkBadWords: Bool = false
        if self.sbwords.containsBadWord3(text: text) {
            print("--запретка---📛📛📛")
            checkBadWords = false
        } else {
            if self.sbwords.containsBadWord(text: text) {
                print("--запретка---🚫🚫🚫")
                checkBadWords = false
            } else {
                print("все хорошо ✅✅✅ ")
                checkBadWords = true
            }
        }
        return checkBadWords
    }
    
    /// ФУНКЦИЯ ВОЗВРАЩАЕТ МАССИВ ЗВЕЗД РЕЙТИНГА
    func ratingChange(rating: String) -> [String] {
      
        let rat = Double(rating) ?? 1.0
        
        var returnValueDefault = ["star.fill", "star.fill", "star.fill", "star.fill", "star.fill"]
        
        if 1.0..<1.5 ~= rat { returnValueDefault = ["star.fill", "star", "star", "star", "star"] }
        
        if 1.5..<2.0 ~= rat { returnValueDefault = ["star.fill","star.leadinghalf.filled","star","star","star"] }
        
        if 2.0..<2.5 ~= rat { returnValueDefault = ["star.fill","star.fill","star","star","star"] }
        
        if 2.5..<3.0 ~= rat { returnValueDefault = ["star.fill","star.fill","star.leadinghalf.filled","star","star"] }
        
        if 3.0..<3.5 ~= rat { returnValueDefault = ["star.fill","star.fill","star.fill","star","star"] }
        
        if 3.5..<4.0 ~= rat { returnValueDefault = ["star.fill","star.fill","star.fill","star.leadinghalf.filled","star"] }
        
        if 4.0..<4.5 ~= rat { returnValueDefault = ["star.fill","star.fill","star.fill","star.fill","star"] }
        
        if 4.5..<4.9 ~= rat { returnValueDefault = ["star.fill","star.fill","star.fill","star.fill","star.leadinghalf.filled"] }
        
        if 4.9..<5.1 ~= rat { returnValueDefault = ["star.fill","star.fill","star.fill","star.fill","star.fill"] }
        
        return returnValueDefault
    }
    
    ///  ВЫЧИСЛЯЕТ И ОБНОВЛЯЕТ РЕЙТИНГ ЮЗЕРА
    func changeRating( userRating: String , userAllInfo: [String : String], newRating: String, idUser: String, completion: @escaping () -> Void) -> String {

        // проверить есть ли в словаре этот ай-ди
        // если есть - то обновить значение в словаре и пересчитать значение
        // если нет - то добавить в словарь новое значеие и пересчитать рейтинг
        
        var userAll = userAllInfo
        
        if userAll.keys.contains(myidProffile) {
            userAll.updateValue(newRating, forKey: myidProffile)
        } else {
            userAll[myidProffile] = newRating
        }
        
        //пересчет рейтинга и обновление на f-b
        
        var sumValue: Double = 0
        for i in userAll.values {
            let cut = Double(i) ?? 5
            sumValue += cut
        }
        
        let rezCount = Double(userAll.values.count)
        
        let rezaltMiddleRating: Double = sumValue / rezCount
        let newValueForAnoyherUser = String(rezaltMiddleRating)
    //    print("средний рейтинг равен = \(rezaltMiddleRating)🟡")
        
        if userRating == String(rezaltMiddleRating) {
    //        print("рейтинг совпадает 🟡" )
            return userRating
            
        } else {

            YandexDBManager.shared.updateRatingAllInfo(newRatingUser: newValueForAnoyherUser, uid: idUser, newRatingData: userAll) { rezalt, description in
                
                if rezalt {
                    print(" ❇️ данные рейтига пользователя обновлены \(String(describing: description))")
                } else {
                    print(" ❌ данные рейтига пользователя НЕ обновлены \(String(describing: description))")
                }
                
            }

           
        }
        // и локально сразу обновить чтобы не было задержки через замыкание
        completion()
        return newRating
    }
    
    
    /// ДОБАВИТЬ ПОСТ ДОСТИЖЕНИЯ / ЦЕЛЬ
    func addPost(newPost: postAchivementsData, typePostDocument: String) {
        
        YandexDBManager.shared.addPost(post: newPost, typePostDocument: typePostDocument, completion: { (success) in
            
            switch success {
                
            case .failure(_) :
                print("ошибка \(success)!")
                
            case .success(_):
                print("успех \(success)!")
                
            }
            
        })
    }
    
    
    
    /// ЗАГРУЗКА ВСЕХ ПОСТОВ С ПАГИНАЦИЕЙ по 10 шт      с      сортировкой по дате
    func getAllPosts(typePostDocument: String, isLoadMore: Bool = false, completion: @escaping ([postAchivementsData], String?) -> Void) {
        
        // Если больше нечего грузить, выходим
        if isLoadMore && !canLoadMorePosts {
            completion([], nil)
            return
        }
        
        // Если это догрузка, используем последний документ
        let lastDoc: String?
        if isLoadMore {
            lastDoc = typePostDocument == "postAchivementsData" ? lastDocumentGoal : lastDocumentAction
        } else {
            lastDoc = nil
            // При первой загрузке сбрасываем флаг
            canLoadMorePosts = true
        }
        
        YandexDBManager.shared.fetchPostsWithPagination(typePostDocument: typePostDocument, lastDocument: lastDoc) { result in
            switch result {
            case .success(let (posts, lastDocument)):
                print("Получено постов: \(posts.count)")
                
                DispatchQueue.main.async {
                    // Сохраняем последний документ для пагинации
                    if typePostDocument == "postAchivementsData" {
                        self.lastDocumentGoal = lastDocument
                    } else {
                        self.lastDocumentAction = lastDocument
                    }

                    if isLoadMore && posts.count < 5 {
                        self.canLoadMorePosts = false
                        print("🎯 Достигнут конец данных для \(typePostDocument). Получено постов: \(posts.count)")
                    } else if !isLoadMore {
                        // При первой загрузке всегда разрешаем догрузку, если есть lastDocument
                        self.canLoadMorePosts = (lastDocument != nil)
                        print("🎯 Первая загрузка. canLoadMorePosts: \(self.canLoadMorePosts)")
                    }
                    
                    completion(posts, lastDocument)
                }
                
            case .failure(let error):
                print("Ошибка при загрузке постов: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion([], nil)
                }
            }
        }
    }
    
    
    
    
    // функция для загрузки следующих постов пашинации  postAchivementsData
    func loadMorePosts(typePostDocument: String, completion: @escaping ([postAchivementsData]) -> Void) {
        
        print("🙀🙀 запуск loadMorePosts ")
        
        // Проверяем, можно ли еще грузить посты
        guard !isLoadingMorePosts && canLoadMorePosts else {
            print("⏹️ Загрузка остановлена: isLoadingMorePosts=\(isLoadingMorePosts), canLoadMorePosts=\(canLoadMorePosts)")
            completion([])
            return
        }
        
        isLoadingMorePosts = true
        
        getAllPosts(typePostDocument: typePostDocument, isLoadMore: true) { newPosts, _ in
            DispatchQueue.main.async {
                print("🙀🙀🙀🙀🙀🙀🙀🙀🙀🙀 теперь новых постов добавилось \(newPosts.count)")
                self.isLoadingMorePosts = false
                completion(newPosts)
            }
        }
    }
    
  
    
    /// ВЫСТАВЛЕНИЕ РЕАКЦИИ (ЛАЙК) НА НУЖНОМ ПОСТЕ

    func setReaction(indexPost: Int, typePost: String, nameCollection: String, idPost: String) {
        print("🎯 Начало обработки реакции для поста: \(idPost)")
        print("📍 Индекс поста: \(indexPost), Тип: \(typePost), Таблица: \(nameCollection)")
        
        // 💾 СОХРАНЯЕМ СТАРОЕ СОСТОЯНИЕ ДЛЯ ВОЗМОЖНОСТИ ОТКАТА ПРИ ОШИБКЕ
        let oldReactions: [String: String]
        let oldCount: String
        
        if typePost == "action" {
            oldReactions = arrayActionsPost[indexPost].reactionsInfo
            oldCount = arrayActionsPost[indexPost].countReactions
        } else {
            oldReactions = arrayPostGoalAndAchievement[indexPost].reactionsInfo
            oldCount = arrayPostGoalAndAchievement[indexPost].countReactions
        }
        
        // 🧮 ВЫЧИСЛЯЕМ НОВОЕ СОСТОЯНИЕ ЛОКАЛЬНО
        let myID = self.myidProffile
        var newReactions = oldReactions
        var newCount = Int(oldCount) ?? 0
        
        if oldReactions[myID] == "true" {
            // ❌ УБИРАЕМ ЛАЙК
            newReactions[myID] = "false"
            newCount = max(0, newCount - 1)
            print("➖ Локально убираем лайк")
        } else {
            // ✅ ДОБАВЛЯЕМ ЛАЙК
            newReactions[myID] = "true"
            newCount += 1
            print("➕ Локально добавляем лайк")
        }
        
        // 🔄 МГНОВЕННО ОБНОВЛЯЕМ UI (ОПТИМИСТИЧНОЕ ОБНОВЛЕНИЕ)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            if typePost == "action" {
                if indexPost < self.arrayActionsPost.count {
                    self.arrayActionsPost[indexPost].reactionsInfo = newReactions
                    self.arrayActionsPost[indexPost].countReactions = String(newCount)
                    print("📱 UI обновлен мгновенно для действий: индекс \(indexPost)")
                }
            } else if typePost == "goal" {
                if indexPost < self.arrayPostGoalAndAchievement.count {
                    self.arrayPostGoalAndAchievement[indexPost].reactionsInfo = newReactions
                    self.arrayPostGoalAndAchievement[indexPost].countReactions = String(newCount)
                    print("📱 UI обновлен мгновенно для целей: индекс \(indexPost)")
                }
            }
        }
        
        print("🎨 Локальный UI обновлен мгновенно!")
        print("📊 Новые локальные данные - Реакции: \(newReactions), Счетчик: \(newCount)")
        
        // 🚀 ОТПРАВЛЯЕМ ЗАПРОС НА СЕРВЕР (после обновления UI)
        YandexDBManager.shared.handleUserReaction(
            nameCollection: nameCollection,
            postId: idPost,
            maxRetries: 3
        ) { [weak self] result in
            switch result {
            case .success(let reactionData):
                print("✅ Сервер подтвердил реакцию: \(reactionData.userAction)")
                print("📊 Серверные данные - Счетчик: \(reactionData.newCount), Реакций: \(reactionData.reactions.count)")
                
                // 🔄 СИНХРОНИЗИРУЕМ С СЕРВЕРОМ (на случай расхождений)
                DispatchQueue.main.async {
                    if typePost == "action" {
                        if indexPost < self?.arrayActionsPost.count ?? 0 {
                            self?.arrayActionsPost[indexPost].reactionsInfo = reactionData.reactions
                            self?.arrayActionsPost[indexPost].countReactions = String(reactionData.newCount)
                            print("📱 Данные синхронизированы с сервером для действий")
                        }
                    } else if typePost == "goal" {
                        if indexPost < self?.arrayPostGoalAndAchievement.count ?? 0 {
                            self?.arrayPostGoalAndAchievement[indexPost].reactionsInfo = reactionData.reactions
                            self?.arrayPostGoalAndAchievement[indexPost].countReactions = String(reactionData.newCount)
                            print("📱 Данные синхронизированы с сервером для целей")
                        }
                    }
                }
                
            case .failure(let error):
                print("❌ Ошибка на сервере: \(error.localizedDescription)")
                
                // 🔄 ОТКАТ ЛОКАЛЬНЫХ ИЗМЕНЕНИЙ ПРИ ОШИБКЕ
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    
                    print("🔄 Откатываем локальные изменения из-за ошибки сервера")
                    
                    if typePost == "action" {
                        if indexPost < self.arrayActionsPost.count {
                            self.arrayActionsPost[indexPost].reactionsInfo = oldReactions
                            self.arrayActionsPost[indexPost].countReactions = oldCount
                        }
                    } else if typePost == "goal" {
                        if indexPost < self.arrayPostGoalAndAchievement.count {
                            self.arrayPostGoalAndAchievement[indexPost].reactionsInfo = oldReactions
                            self.arrayPostGoalAndAchievement[indexPost].countReactions = oldCount
                        }
                    }
                    
                    print("📱 Локальные данные откатаны к исходному состоянию")
                    
                    // 🔔 ПОКАЗЫВАЕМ ОШИБКУ ПОЛЬЗОВАТЕЛЮ
                    print("🚨 Не удалось обновить реакцию на сервере: \(error.localizedDescription)")
                    
                    // Можно показать alert:
                    // self.showErrorAlert(message: "Не удалось обновить лайк. Проверьте соединение.")
                }
            }
        }
    }
    
    
    ///  считает число дней с ммомента регистрации
    func countDaysSinceRegistration(dataRegistration: String) -> [Any] {
        print("⛱️⛱️⛱️⛱️§то что пришло \(dataRegistration)")
        
        let dateFormatter = DateFormatter()
        // Измените формат на тот, что соответствует вашей дате
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let registrationDate = dateFormatter.date(from: dataRegistration) else {
            print("⛱️⛱️⛱️⛱️Ошибка парсинга даты")
            return [0, "дней"]
        }
        
        let currentDate = Date()
        let calendar = Calendar.current
        
        let startOfDayReg = calendar.startOfDay(for: registrationDate)
        let startOfDayNow = calendar.startOfDay(for: currentDate)
        
        let components = calendar.dateComponents([.day], from: startOfDayReg, to: startOfDayNow)
        let days = max(components.day ?? 0, 0)
        
        let daysWord: String
        let lastDigit = days % 10
        let lastTwoDigits = days % 100
        
        if lastTwoDigits >= 11 && lastTwoDigits <= 19 {
            daysWord = "дней"
        } else {
            switch lastDigit {
            case 1:
                daysWord = "день"
            case 2...4:
                daysWord = "дня"
            default:
                daysWord = "дней"
            }
        }
        
        print("⛱️⛱️⛱️⛱️ответ = \(days) \(daysWord)")
        
        return [days, daysWord]
    }
    
   
    
    //MARK:  ассинхронно обновить ссылки на фото в постах этого юзера
    //MARK:  это нужно чтобы в постах были актуальные ссылки на аватарки пользователя
    //MARK:  вызов через Tasck { upDateLincPostAvatarImage }
    // typeDocument это  postAchivementsData или postActionsData
    
    /// еще не использовал эту функцию!!!!!!!!! код 020 -> fireBAse
    func upDateLincPostAvatarImage(typeDocument: String) async -> String {
        do {
            let allMyPosts = try await withCheckedThrowingContinuation { continuation in
                YandexDBManager.shared.findPostsByAuthor(idUser: self.myidProffile, typeDocument: typeDocument) { result in
                    continuation.resume(with: result)
                }
            }
            
            var arrayOldURLpost = [String]()
            for i in allMyPosts {
                if i.urlImageAutor != self.userProfile.avatar {
                    arrayOldURLpost.append(i.idPost)
                }
            }

            for i in arrayOldURLpost {
                try await fireMan.updateURLImageAutorPOST_Actions(typeDoc: typeDocument, newURLimage: self.userProfile.avatar, uidPost: i)                                                                            
            }
            
            return "Обновлено 🅰️🅰️🅰️ \(arrayOldURLpost.count) постов"
            
        } catch {
            return " ❌❌❌ Ошибка: \(error.localizedDescription)❌"
        }
    }

    
    // проверка введенных данных в полях логин и пароль
    
    
    // подготовка данных для ввода в полях логин-пароль
    
    
   // это  ViewModel
  
   
    

}




//   YandexDBManager.shared
