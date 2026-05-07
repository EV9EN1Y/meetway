//
//  FireBaseManager.swift
//  AAIVA
//
//  Created by Евгений Черников on 18.03.2025.
//

import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import SwiftUICore // ?

import UserNotifications
import FirebaseMessaging

class FireBaseManager {
    @EnvironmentObject var viewModel: ViewModel

    
    ///создание нового акк  registration ––––––––––––––––––––––––––––––––––––––––––––––––––––-–––––––––––––––––––––––––––––––––
    
    func registrNewUser(userDataAuth: UserAuth, completion: @escaping (Bool, String, String) -> Void) {
        
        // проверка не занято ли имя ⬇︎
        var messageError: String = ""
        checkUniqueNikname(newNickName: userDataAuth.nickName) { isBusy, message in
            
            if isBusy == false {
                messageError = message
                print("⚠️ --- ОШИБКА НИКНЕЙМА: \(message)")
                completion(false, message, "" )
                return
            }
        }
        // проверка не занято ли имя ⬆︎
        
        
        Auth.auth().createUser(withEmail: userDataAuth.email, password: userDataAuth.password) { result, err in
            guard err == nil else {
                print("  FireBaseManager = Ошибка регистрации1: \(err!.localizedDescription)")
                completion(false, messageError, "\(String(describing: err?.localizedDescription))" )
                return
            }
            
            result?.user.sendEmailVerification { error in
                if let error = error {
                    print(" FireBaseManager = Ошибка отправки письма2: \(error.localizedDescription)")
                    completion(false, messageError, "\(String(describing: err?.localizedDescription))" )
                    return
                }
                
                guard let uid = result?.user.uid else {
                    completion(false, messageError, "\(String(describing: err?.localizedDescription))" )
                    return
                }
                
                let currentDateString = Date().description
                let cellInfo = UserDataCellsInfo().arrayAllCellsInfo
                let userLocate = LocatesUser().arrayLocateInfo
              
                var cellsAllJsonRezalt = ""
                var locatesAllJsonRezalt = ""
             
                // преобразую в Json сериализация инфа с ячейками
                do {
                    let jsonCellData = try JSONEncoder().encode(cellInfo)
                    let cellsAllJson = String(data: jsonCellData, encoding: .utf8)!
                    cellsAllJsonRezalt = cellsAllJson
                    print("JSON строка: cellsAllJson", cellsAllJson)
                } catch {
                    print("Ошибка сериализации: - jsonCellString= FireBaseManager3", error)
                }
                
                // преобразую в Json сериализация инфа о местах - локациях
                do {
                    let jsonLocateData = try JSONEncoder().encode(userLocate)
                    let locatesAllJson = String(data: jsonLocateData, encoding: .utf8)!
                    locatesAllJsonRezalt = locatesAllJson
                    print("JSON строка: locatesAllJson", locatesAllJson)
                } catch {
                    print("Ошибка сериализации: - locatesAllJson= FireBaseManager", error)
                }
                
                
                let userDataProfile = UserDataProfile()
                let arrayProfileInfo: [String: Any] = [
                    "email" : userDataAuth.email,
                    "name" : userDataAuth.name,
                    "name_lowercase": userDataAuth.name.lowercased(),
                    "achievements" : userDataProfile.achievements,
                    "avatar" : userDataProfile.avatar,
                    "country" : userDataProfile.country,
                    "language" : userDataProfile.language,
                    "locatesNumb" : userDataProfile.locatesNumb,
                    "profession" : userDataProfile.profession,
                    "rating" : userDataProfile.rating,
                    "registrationDate" : currentDateString,
                    "spamCount" : userDataProfile.spamCount,
                    "themeColor" : userDataProfile.themeColor,
                    "themeOpacity" : userDataProfile.themeOpacity,
                    "statusUser" : userDataProfile.statusUser,
                    "nickName" : userDataAuth.nickName,
                    "placeOfResidence" : userDataProfile.placeOfResidence,
                    "secondLanguage" : userDataProfile.secondLanguage,
                    "ratingAllInfo" : userDataProfile.ratingAllInfo,
                    "countActions" : userDataProfile.countActions,
                    "countComplaint" : userDataProfile.countComplaint,
                    "allidComplaintUsers" : userDataProfile.allidComplaintUsers
                ]
                
                
                let arrayAllKeywordsSearch = [
                  userDataAuth.name.lowercased(),
                  userDataAuth.name.lowercased(),
                  userDataProfile.country.lowercased(),
                  userDataProfile.profession.lowercased(),
                  userDataProfile.rating.lowercased(),
                  userDataProfile.language.lowercased(),
                  userDataProfile.nickName.lowercased(),
                  userDataProfile.placeOfResidence.lowercased(),
                  userDataProfile.secondLanguage.lowercased()
                  
                ].joined(separator: " ")
                
                Firestore.firestore()
                    .collection("users")
                    .document(uid)
                    .setData([
                        "email": userDataAuth.email,      //общие данные - почта
                        "name": userDataAuth.name,        //общие данные - имя
                        "name_lowercase": userDataAuth.name.lowercased(),
                        "date": currentDateString,        //общие данные - дата создания
                        "isValid": true,                  //общие данные - проверен ли майл
                        
                        "profileInfo": arrayProfileInfo,                               /// 1 параметр инфо профиля
                        "cellAllinfo": cellsAllJsonRezalt,                             /// 2 параметр вся информация о целях и достижениях
                        "localeUserAll": locatesAllJsonRezalt,                         /// 3 параметр вся инфа про посещ места и страны

                        ///4 параметр =  общее search_keywords слово по которому будет идти поисковый запрос
                        "search_keywords" : arrayAllKeywordsSearch.components(separatedBy: " ").filter { !$0.isEmpty }
                        
                        
                    ], merge: true) { err in
                        if let err = err {
                            print("Ошибка сохранения в registrNewUser: FireBaseManager \(err.localizedDescription)")
                            completion(false, messageError, "\(err.localizedDescription)" )
                        } else {
                            print("Сохранено успешно / registrNewUser FireBaseManager \(String(describing: err))")
                            completion(true, messageError, "\(String(describing: err?.localizedDescription))" )
                        }
                        
                    }
                
            }
            
        }
    }

    /// проверка  на свободный никнейм
    func checkUniqueNikname(newNickName: String, completion: @escaping (Bool, String) -> Void) {
//       checkUniqueNickname guard !newNickName.isEmpty else {
//            completion(false, "Имя пользователя не может быть пустым")
//            return
//        }
        
        Firestore.firestore().collection("users")
            .whereField("profileInfo.nickName", isEqualTo: newNickName)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Ошибка проверки имени: \(error.localizedDescription)")
                    completion(false, "Ошибка проверки имени: \(error.localizedDescription)")
                    return
                }
                
                guard newNickName.count <= 20 else {
                    completion(false, "Ник-нейм должен содержать максимум 20 символов")
                    return
                }
                
//                guard newNickName.count >= 4 else {
//                    completion(false, "Ник-нейм должен содержать не менее 4 символов")
//                    return
//                }
                
                guard let snapshot = snapshot else {
                    completion(false, "Не удалось получить данные")
                    return
                }
                
                if snapshot.isEmpty {
                    completion(true, "Ник-нейм доступно")
                } else {
                    completion(false, "Ник-нейм уже занят")
                }
            }
    }
    
    
    /// проверка на валидацию  –––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-–––––––––––––––––––––––––––––––––
    
    func checkUserRegistration(email: String, password: String, completion: @escaping (Bool, String?, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { authResult, error in
            if let error = error {
                // Обработка ошибок
                let errorMessage = handleAuthError(error)
                completion(false, errorMessage, "")
                return
            }
            
            // Проверка, подтверждена ли почта
            if let user = authResult?.user {
                if user.isEmailVerified {
                    completion(true, "Пользователь зарегистрирован, и почта подтверждена.", user.uid)
                } else {
                    completion(false, "Почта не подтверждена.", "")
                }
            }
        }
        
        func handleAuthError(_ error: Error) -> String {
            if let errorCode = AuthErrorCode(rawValue: error._code) {
                switch errorCode {
                case .userNotFound:
                    return "Пользователь не найден."
                case .wrongPassword:
                    return "Неверный пароль."
                case .invalidEmail:
                    return "Некорректный email."
                case .userDisabled:
                    return "Аккаунт отключен."
                case .emailAlreadyInUse:
                    return "Email уже используется."
                default:
                    return "Произошла ошибка: \(error.localizedDescription)"
                }
            }
            return "Неизвестная ошибка."
        }
    }
    
    ///cброс пароля–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-––––––––––––––––––––––––––––
    
    func resetPassword(email: String, completion: @escaping (Bool) -> Void) {
        
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            
            if let error = error {
                print("ошибка смены пароля: \(error.localizedDescription)")
                completion(false)
                return
            } else {
                print("Письмо отправленно на указанный электронный адрес.")
                completion(true)
                
            }
        }
    }
    

    ///ЗАГРУЗКА ДАННЫХ ПОЛЬЗОВАТЕЛЯ–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-
    func getUserData(uid: String, completion: @escaping (UserDataProfile?, UserDataCellsInfo?, LocatesUser?, [String]?, String?, Error?) -> Void) {
        Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument(source: .default) { document, error in
                if let error = error {
                    print("Ошибка получения данных: \(error.localizedDescription)")
                    completion(nil, nil, nil, nil, nil, error)
                    return
                }
                
                guard let document = document, document.exists else {
                    print("Документ не найден")
                    completion(nil, nil, nil, nil, nil, nil)
                    return
                }
                
                let data = document.data()
                
                //  print("===-=-=-=-=-=-=-=-=-= загруженные данные \(data)")
                var profileUserData = UserDataProfile() /// 1
                
                //date --
             //   let dateFormatter = DateFormatter()
             //   dateFormatter.dateFormat = "dd.MM.yy" // Формат: день.месяц.год (например, 15.07.2023)
            //    let currentDate = Date()
            //    let dateString = dateFormatter.string(from: currentDate)
                //date --
                
                let date = data?["date"] as? String ?? ""
                
                if let profileInfo = data?["profileInfo"] as? [String: Any] {
                    
                    profileUserData.email = profileInfo["email"] as? String ?? profileUserData.email
                    profileUserData.name = profileInfo["name"] as? String ?? profileUserData.name
                    profileUserData.achievements = profileInfo["achievements"] as? String ?? profileUserData.achievements
                    profileUserData.avatar = profileInfo["avatar"] as? String ?? profileUserData.avatar
                    profileUserData.country = profileInfo["country"] as? String ?? profileUserData.country
                    profileUserData.language = profileInfo["language"] as? String ?? profileUserData.language
                    profileUserData.locatesNumb = profileInfo["locatesNumb"] as? String ?? profileUserData.locatesNumb
                    profileUserData.profession = profileInfo["profession"] as? String ?? profileUserData.profession
                    profileUserData.rating = profileInfo["rating"] as? String ?? profileUserData.rating
                    profileUserData.registrationDate = date //dateString         //profileInfo["registrationDate"] as? String ?? profileUserData.registrationDate
                    profileUserData.spamCount = profileInfo["spamCount"] as? String ?? profileUserData.spamCount
                    profileUserData.themeColor = profileInfo["themeColor"] as? String ?? profileUserData.themeColor
                    profileUserData.themeOpacity = profileInfo["themeOpacity"] as? String ?? profileUserData.themeOpacity
                    profileUserData.statusUser = profileInfo["statusUser"] as? String ?? profileUserData.statusUser
                    profileUserData.nickName = profileInfo["nickName"] as? String ?? profileUserData.nickName
                    profileUserData.placeOfResidence = profileInfo["placeOfResidence"] as? String ?? profileUserData.placeOfResidence
                    profileUserData.secondLanguage = profileInfo["secondLanguage"] as? String ?? profileUserData.secondLanguage
                    profileUserData.ratingAllInfo = profileInfo["ratingAllInfo"] as? [String : String] ?? profileUserData.ratingAllInfo
                    profileUserData.countActions = profileInfo["countActions"] as? Int ?? 0
                    profileUserData.countComplaint = profileInfo["countComplaint"] as? Int ?? 0
                    profileUserData.allidComplaintUsers = profileInfo["allidComplaintUsers"] as? [String] ?? []
                }
                
                
                // ячейки
                var userCellsInfo: UserDataCellsInfo? /// 2
                if let cellAllInfoJson = data?["cellAllinfo"] as? String,
                   let jsonData = cellAllInfoJson.data(using: .utf8) {
                    do {
                        let decodedCells = try JSONDecoder().decode([[[GoalCell]]].self, from: jsonData)
                        userCellsInfo = UserDataCellsInfo()
                        userCellsInfo?.arrayAllCellsInfo = decodedCells
                    } catch {
                      //  print("Ошибка декодирования cellAllinfo: \(error)")
                    }
                }
                
           //     print("то что приходит локации \(data?["localeUserAll"])")
              
                
                //  локации
                var locatesUser: LocatesUser?           /// 3
                if let localeUserAllJson = data?["localeUserAll"] as? String,
                   let jsonData = localeUserAllJson.data(using: .utf8) {
                  
                    do {
                        let decodedLocations = try JSONDecoder().decode([LocationInfo].self, from: jsonData)
                        locatesUser = LocatesUser()
                        locatesUser?.arrayLocateInfo = decodedLocations
             //           print("итого \(decodedLocations)")
                    } catch {
                      
                      //  print("Ошибка декодирования localeUserAll: \(error)")
                    }
                }

                // search_keywords ключевики для поиска
                var arrayKeySearch: [String] = []
                if let arrayKeySearchJson = data?["search_keywords"] as? [String] {
                    arrayKeySearch = arrayKeySearchJson
                }
                
                
                
//                //
//                print(" профиль проф----00---\(profileUserData.profession)")
//                print(" инфо ячеек ---00----\(userCellsInfo?.arrayAllCellsInfo)")
//                print(" инфо локаций ----00----\(locatesUser?.arrayLocateInfo)")
//                
                
                completion(profileUserData, userCellsInfo, locatesUser, arrayKeySearch, uid, nil)
            }
    }
    
    
    
    
    
    //MARK: ОБНОВЛЕНИЕ profileInfo ДАННЫХ ПОЛЬЗОВАТЕЛЯ–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-
    
        func updateUserDataProfileInfo( uid: String, profileInfo: UserDataProfile? = nil,) {

            var updateData: [String: Any] = [:]
    
            // Добавляем profileInfo, если он передан
            if let profileInfo = profileInfo {
                updateData["profileInfo"] = [
                    "name": profileInfo.name,
                    "email": profileInfo.email,
                    "avatar": profileInfo.avatar,
                    "profession": profileInfo.profession,
                    "country": profileInfo.country,
                    "achievements": profileInfo.achievements,
                    "rating": profileInfo.rating,
                    "registrationDate": profileInfo.registrationDate,
                    "spamCount": profileInfo.spamCount,
                    "language": profileInfo.language,
                    "themeColor": profileInfo.themeColor,
                    "themeOpacity": profileInfo.themeOpacity,
                    "locatesNumb": profileInfo.locatesNumb,
                    "statusUser" : profileInfo.statusUser,
                    "nickName" : profileInfo.nickName,
                    "placeOfResidence" : profileInfo.placeOfResidence,
                    "secondLanguage" : profileInfo.secondLanguage,
                    "ratingAllInfo" : profileInfo.ratingAllInfo,
                    "countActions" : profileInfo.countActions,
                    "countComplaint" : profileInfo.countComplaint,
                    "allidComplaintUsers" : profileInfo.allidComplaintUsers
                ]
            }
    
            Firestore.firestore()
                .collection("users")
                .document(uid)
                .updateData(updateData) { error in
                    if let error = error {
                        print("Ошибка обновления данных: в updateUserData FireBaseManager \(error.localizedDescription)")
                   //     completion(error)
                        return
                    }
    
                    print("Данные успешно обновлены / updateUserData  Firestore.firestore")
                    
                //    completion(nil)
                }
        }
   
    //MARK: ОБНОВЛЕНИЕ CellAllInfo ДАННЫХ ПОЛЬЗОВАТЕЛЯ–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-

    func updateUserDataCellAllInfo(uid: String, cellData: [[[GoalCell]]]) async throws {
        guard !uid.isEmpty else { throw NSError(domain: "Invalid uid", code: 400) }
        
        let jsonData = try JSONEncoder().encode(cellData)
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw NSError(domain: "Encoding failed", code: 500)
        }
        
        try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .updateData(["cellAllinfo": jsonString])
    }
    
    //MARK: ОБНОВЛЕНИЕ LocatesUser ДАННЫХ ПОЛЬЗОВАТЕЛЯ–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-
    func updateUserDataLocatesUser(uid: String, locatesData: [LocationInfo]) async throws {
//        print("то что едет на обновление первое  \(viewModel.userLocalesInfo)")
        guard !uid.isEmpty else { throw NSError(domain: "Invalid uid", code: 400) }
        
        let jsonData = try JSONEncoder().encode(locatesData)
        guard let jsonString = String(data: jsonData, encoding: .utf8) else {
            throw NSError(domain: "Encoding failed", code: 500)
        }
        
        try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .updateData(["localeUserAll": jsonString])
    }
    

    //MARK: ОБНОВЛЕНИЕ keysSearch ДАННЫХ lkz ПОИСКА –––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-
    func updateUserDatakeysSearch(uid: String, keysSearchData: [String]) async throws {
        guard !uid.isEmpty else { throw NSError(domain: "Invalid uid", code: 400) }
        
        // Удаляем дубликаты и пустые строки
        let uniqueKeys = Array(Set(keysSearchData.filter { !$0.isEmpty }))
        
        try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .updateData(["search_keywords": uniqueKeys])
    }
    

    //MARK: ОБНОВЛЕНИЕ ПОЛЯ ratingAllInfo НУЖНОГО ЮЗЕРА  –––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––-
    func updateRatingAllInfo(newRatingUser: String, uid: String, newRatingData: [String: String]) async throws {
        guard !uid.isEmpty else {
            throw NSError(domain: "Invalid uid", code: 400)
        }
        
        // путь к вложенному полю через точку
        let updates = ["profileInfo.ratingAllInfo": newRatingData]
        
        let updates2 = ["profileInfo.rating": newRatingUser]
        
        try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .updateData(updates)
        
        try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .updateData(updates2)
    }

 
    //MARK: ОБНОВЛЕНИЕ ПОЛЯ countComplaint НУЖНОГО ЮЗЕРА  ДОБАВЛЕНИЕ ЖАЛОБЫ + 1 и добавление в массив моего id
    func updateCountComplaint(countComplaintUser: Int, uidUSER: String, dataUsers: [String], myId: String, completion: @escaping () -> Void) async throws {
        guard !uidUSER.isEmpty else {
            throw NSError(domain: "Invalid uid", code: 400)
        }

        let countComplaintUser: Int = countComplaintUser + 1 // новое значение числа жалоб
        
        // обновление поля с числом жалоб
        let updates = ["profileInfo.countComplaint": countComplaintUser]
        
        try await Firestore.firestore()
            .collection("users")
            .document(uidUSER)
            .updateData(updates)
        
        // обновление поля где хранятся id тех кто жаловался
        var newData = dataUsers
        newData.append(myId)
        
        let updates2 = ["profileInfo.allidComplaintUsers": newData]
        
        try await Firestore.firestore()
            .collection("users")
            .document(uidUSER)
            .updateData(updates2)
        
        DispatchQueue.main.async {
            completion()
        }
    }
    
   
    //MARK: ОБНОВЛЕНИЕ ПОЛЯ countActions НУЖНОГО ЮЗЕРА  ДОБАВЛЕНИЕ  активности  + 1
    func updateCountActions(countСountActions: Int, uidUSER: String) async throws {
        guard !uidUSER.isEmpty else {
            throw NSError(domain: "Invalid uid", code: 400)
        }
        
        let countComplaintUser: Int = countСountActions + 1 // новое значение числа активностей

        // путь к вложенному полю через точку
        let updates = ["profileInfo.countActions": countComplaintUser]
        
        try await Firestore.firestore()
            .collection("users")
            .document(uidUSER)
            .updateData(updates)
    }


//------------------------------------------------
    // MARK: `ПОИСКОВИК С ПАГИНАЦИЕЙ`
    func searchUsersByMultipleKeywords(
        keywords: [String],
        lastDocument: DocumentSnapshot? = nil,
        limit: Int = 15, // число юзеров с одной загрузки
        completion: @escaping (Result<(users: [User2], lastDocument: DocumentSnapshot?), Error>) -> Void
    ) {
        
        let searchTerms = keywords
            .map { $0.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        guard !searchTerms.isEmpty else {
            completion(.success((users: [], lastDocument: nil)))
            return
        }
        
        var query = Firestore.firestore().collection("users")
            .limit(to: limit)
        
        // Если есть последний документ, начинаем с него
        if let lastDocument = lastDocument {
            query = query.start(afterDocument: lastDocument)
        }
        
        query.getDocuments { snapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion(.success((users: [], lastDocument: nil)))
                return
            }
            
            let users = documents.compactMap { doc -> User2? in
                let data = doc.data()
                guard let keywordsArray = data["search_keywords"] as? [String] else { return nil }
                
                let lowercasedKeywords = keywordsArray.map { $0.lowercased() }
                
                let relevance = searchTerms.reduce(0) { count, term in
                    lowercasedKeywords.contains(term) ? count + 1 : count
                }
                
                guard relevance > 0 else { return nil }
                
                let profileInfo = data["profileInfo"] as? [String: Any] ?? [:]
                let search_keywords = data["search_keywords"] as? [String] ?? []
                
                return User2(
                    id: doc.documentID,
                    name: data["name"] as? String ?? "",
                    email: data["email"] as? String ?? "",
                    profession: profileInfo["profession"] as? String ?? "",
                    avatarURL: profileInfo["avatar"] as? String ?? "",
                    nickName: profileInfo["nickName"] as? String ?? "",
                    placeOfResidence: profileInfo["placeOfResidence"] as? String ?? "",
                    secondLanguage: profileInfo["secondLanguage"] as? String ?? "",
                    rating: Int(profileInfo["rating"] as? String ?? "0") ?? 0,
                    ratingAllInfo: profileInfo["ratingAllInfo"] as? [String : String] ?? [:],
                    relevanceScore: relevance,
                    relevantOFmyKeys: search_keywords,
                    countRelevantToMyKeys: 0,
                    countRelClear: 0
                )
            }
            
            let sortedUsers = users.sorted {
                if $0.relevanceScore == $1.relevanceScore {
                    return $0.name < $1.name
                }
                return $0.relevanceScore > $1.relevanceScore
            }
            
            let lastDocument = documents.last
            completion(.success((users: sortedUsers, lastDocument: lastDocument)))
        }
    }
    
    
    
  struct User2: Identifiable {
        let id: String
        let name: String
        let email: String
        let profession: String
        let avatarURL: String
        let nickName: String
        let placeOfResidence: String
        let secondLanguage: String
        let rating: Int
        let ratingAllInfo: [String : String]
        let relevanceScore: Int  //  счетчик релевантности
        let relevantOFmyKeys: [String]
        var countRelevantToMyKeys: Int
        var countRelClear: Int
    }
    //------------------------------------------------
    

    func getUserInfo(uid: String, completion: @escaping (String?, String?, UserDataProfile) -> Void) {
        //
        guard !uid.isEmpty else {
               print("⚠️ Пустой userId!")
               completion(nil, nil, UserDataProfile())
               return
           }
           //
        let db = Firestore.firestore()
        db.collection("users").document(uid).getDocument { snapshot, error in
            if let error = error {
                print("Ошибка загрузки информации о пользователе: \(error.localizedDescription)")
                completion(nil, nil, UserDataProfile())
                return
            }
            guard let data = snapshot?.data() else {
                completion(nil, nil, UserDataProfile())
                return
            }
        
            let date = data["date"] as? String ?? ""
            
            var profileUserData = UserDataProfile()
            
            if let profileInfo = data["profileInfo"] as? [String: Any] {
                
                profileUserData.email = profileInfo["email"] as? String ?? profileUserData.email
                profileUserData.name = profileInfo["name"] as? String ?? profileUserData.name
                profileUserData.achievements = profileInfo["achievements"] as? String ?? profileUserData.achievements
                profileUserData.avatar = profileInfo["avatar"] as? String ?? profileUserData.avatar
                profileUserData.country = profileInfo["country"] as? String ?? profileUserData.country
                profileUserData.language = profileInfo["language"] as? String ?? profileUserData.language
                profileUserData.locatesNumb = profileInfo["locatesNumb"] as? String ?? profileUserData.locatesNumb
                profileUserData.profession = profileInfo["profession"] as? String ?? profileUserData.profession
                profileUserData.rating = profileInfo["rating"] as? String ?? profileUserData.rating
                profileUserData.registrationDate = date //dateString//profileInfo["registrationDate"] as? String ?? profileUserData.registrationDate
                profileUserData.spamCount = profileInfo["spamCount"] as? String ?? profileUserData.spamCount
                profileUserData.themeColor = profileInfo["themeColor"] as? String ?? profileUserData.themeColor
                profileUserData.themeOpacity = profileInfo["themeOpacity"] as? String ?? profileUserData.themeOpacity
                profileUserData.statusUser = profileInfo["statusUser"] as? String ?? profileUserData.statusUser
                profileUserData.nickName = profileInfo["nickName"] as? String ?? profileUserData.nickName
                profileUserData.placeOfResidence = profileInfo["placeOfResidence"] as? String ?? profileUserData.placeOfResidence
                profileUserData.secondLanguage = profileInfo["secondLanguage"] as? String ?? profileUserData.secondLanguage
                profileUserData.ratingAllInfo = profileInfo["ratingAllInfo"] as? [String : String] ?? profileUserData.ratingAllInfo
                profileUserData.countActions = profileInfo["countActions"] as? Int ?? 0
                profileUserData.countComplaint = profileInfo["countComplaint"] as? Int ?? 0
                profileUserData.allidComplaintUsers = profileInfo["allidComplaintUsers"] as? [String] ?? []
            }
            
            let name = data["name"] as? String ?? "Пользователь-0"
            let profession = data["profession"] as? String ?? "Профессия-0"
            completion(name, profession, profileUserData)
        }
    }
    
    
    
    
    
    
    
    
    
    
    
    /// -------------------------------------------    ⬇︎   МЕНЕДЖЕР РАБОТЫ С ПОСТАМИ   ⬇︎    -------------------------------------------

    
    /// ДОБАВИТЬ ПОСТ
   // postAchivementsData  = достижения и цели
    // postActionsData     = события города
    func addPost(post: postAchivementsData, typePostDocument: String, completion: @escaping (Result<String, Error>) -> Void) {
        do {
            let data = try Firestore.Encoder().encode(post)
            
            Firestore.firestore().collection(typePostDocument).document(post.idPost).setData(data) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    print("✅ пост создан успешно \(post.idPost)")
                    completion(.success(post.idPost))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
     
    
    
    
    /// ОБНОВИТЬ ДАННЫЕ ПОСТА - redact
    func updatePost(nameCollection: String , postId: String, updatedData: postAchivementsData, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            let data = try Firestore.Encoder().encode(updatedData)
            
            Firestore.firestore().collection(nameCollection).document(postId).updateData(data) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    
    
    /// ОБНОВИТЬ ДАННЫЕ ОДНОГО ПАРАМЕТРА  ВНУТРИ ОДНОГО ПОСТА  словарь реакций
    func updatePostReactions(nameCollection: String, postId: String, nameParametr: String, updatedReactions: [String: String], completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let dataToUpdate = [nameParametr: updatedReactions]
        
        Firestore.firestore().collection(nameCollection)
            .document(postId)
            .updateData(dataToUpdate) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
    }
    
    
    /// ОБНОВИТЬ ДАННЫЕ ОДНОГО ПАРАМЕТРА  ВНУТРИ ОДНОГО ПОСТА
    func updatePostCountReactions(nameCollection: String, postId: String, nameParametr: String, updatedReactions: String, completion: @escaping (Result<Void, Error>) -> Void
    ) {
        let dataToUpdate = [nameParametr: updatedReactions]
        
        Firestore.firestore().collection(nameCollection)
            .document(postId)
            .updateData(dataToUpdate) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
    }
    
    
    
    // postAchivementsData  = достижения и цели
     // postActionsData     = события города
    
    /// УДАЛИТЬ ПОСТ
    func deletePost(typePostDocument: String, idPost: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Firestore.firestore().collection(typePostDocument).document(idPost).delete { error in
              if let error = error {
                  print("ошибка удаления поста !!!!!!!!!!!!!")
                  completion(.failure(error))
              } else {
                     print("удалено успешно - пост !!!!!!!!!!!")
                  completion(.success(()))
              }
          }
      }
    
    
    // postAchivementsData  = достижения и цели
     // postActionsData     = события города
    ///ПОИСК     =    НАЙТИ МОИ ПОСТЫ
    func findPostsByAuthor( idUser: String , typeDocument: String, completion: @escaping (Result<[postAchivementsData], Error>) -> Void) {

        Firestore.firestore().collection(typeDocument)
            .whereField("idAutor", isEqualTo: idUser)   // Ищем по полю idAutor
            .order(by: "dataCreated", descending: true) // Сортируем по дате (новые сначала)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let posts = documents.compactMap { doc -> postAchivementsData? in
                    do {
                        return try doc.data(as: postAchivementsData.self)
                    } catch {
                        print("Error decoding post: \(error)")
                        return nil
                    }
                }
                
                completion(.success(posts))
            }
    }
    

/// Поиск постов по typePost (регистронезависимый, без учета пробелов)
    func searchPostsByType(typePost: String, completion: @escaping (Result<[postAchivementsData], Error>) -> Void) {
        // Нормализация поискового запроса: нижний регистр + удаление пробелов
        let normalizedSearch = typePost
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
        
        Firestore.firestore().collection("postActionsData")
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let posts = documents.compactMap { doc -> postAchivementsData? in
                    do {
                        let post = try doc.data(as: postAchivementsData.self)
                        // Нормализация typePost из документа
                        let postTypeNormalized = post.typePost
                            .lowercased()
                            .replacingOccurrences(of: " ", with: "")
                        
                        // Сравнение нормализованных значений
                        return postTypeNormalized == normalizedSearch ? post : nil
                    } catch {
                        print("Error decoding post: \(error)")
                        return nil
                    }
                }
                
                completion(.success(posts))
            }
    }
    
    
    
    /// - Получение поста по ID
       func getPostById(postId: String, completion: @escaping (Result<postAchivementsData?, Error>) -> Void) {
           Firestore.firestore().collection("postAchivementsData").document(postId).getDocument { snapshot, error in
               if let error = error {
                   completion(.failure(error))
                   return
               }
               
               guard let document = snapshot, document.exists else {
                   completion(.success(nil))
                   return
               }
               
               do {
                   let post = try document.data(as: postAchivementsData.self)
                   completion(.success(post))
               } catch {
                   completion(.failure(error))
               }
           }
       }
    
    
    
    // postAchivementsData  = достижения и цели
     // postActionsData     = события города
    
    /// ЗАГРУЗКА ВСЕХ ПОСТОВ С ПАГИНАЦИЕЙ по 10 шт      с      сортировкой по дате
    func fetchPostsWithPagination(typePostDocument: String, limit: Int = 5, lastDocument: DocumentSnapshot? = nil,
                                  completion: @escaping (Result<(posts: [postAchivementsData], lastDocument: DocumentSnapshot?), Error>) -> Void) {
        
        // Создаем базовый запрос с обязательной сортировкой по дате (новые сначала)
        var query = Firestore.firestore().collection(typePostDocument)
            .order(by: "dataCreated", descending: true)
            .limit(to: limit)
        
        // Если передали последний документ, начинаем после него
        if let lastDocument = lastDocument {
            // Для корректной пагинации важно использовать значение поля сортировки из последнего документа
            if let lastDate = lastDocument.data()?["dataCreated"] as? String {
                query = query.start(after: [lastDate])
            } else {
                // Если по какой-то причине нет даты, просто продолжаем после документа
                query = query.start(afterDocument: lastDocument)
            }
        }
        
        query.getDocuments { snapshot, error in
            if let error = error {
                print("‼️ ошибка обращение к постам на фб: \(error)")
                completion(.failure(error))
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion(.success((posts: [], lastDocument: nil)))
                print("‼️ нет постов - ошибка")
                return
            }
            
            let posts = documents.compactMap { doc -> postAchivementsData? in
                do {
                    return try doc.data(as: postAchivementsData.self)
                } catch {
                    print("‼️ Error decoding post: \(error)")
                    return nil
                }
            }
            
            let lastDocument = documents.last
            completion(.success((posts: posts, lastDocument: lastDocument)))
        }
    }
    
    //----------------------------------------
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    /// - Получение алерта с инфой  для всех пользователей на главный экран
    func getPostById(completion: @escaping (Result<[String], Error>) -> Void) {
        Firestore.firestore()
            .collection("adminmessage")
            .document("mNdm8AtIdDeUfsjV0Kgp") // Правильный ID документа
            .getDocument { snapshot, error in
                
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let document = snapshot, document.exists else {
                print("🛑🛑🛑🛑🛑🛑🛑🛑🛑🛑 документа нет!!!!!!!!!!")
                print("Документ mNdm8AtIdDeUfsjV0Kgp не найден")
                completion(.success([]))
                return
            }
            
            // Получаем поле "alertmessage" как массив
            if let messages = document.get("alertmessage") as? [String] {
                print("💚💚💚💚💚💚 полученный документ для алерта от разработчика \(messages)")
                print("Сообщения для алерта:", messages)
                completion(.success(messages))
            } else {
                let error = NSError(
                    domain: "DataError",
                    code: 0,
                    userInfo: [NSLocalizedDescriptionKey: "Поле alertmessage не найдено или не является массивом"]
                )
                completion(.failure(error))
            }
        }
    }
 
  
    
    
    
    
    /// ДОБАВИТЬ  СООБЩЕНИЕ ДЛЯ РАЗРАБОТЧИКА
    func addMessageForDeveloper(postTextMess: String, idUserDocument: String, completion: @escaping (Result<String, Error>) -> Void) {
        // 1. Проверка входных данных
        guard !postTextMess.isEmpty, !idUserDocument.isEmpty else {
            completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Текст сообщения или ID пользователя пустые"])))
            return
        }
        
        // 2. Создаем правильную структуру данных
        let messageData: [String: Any] = [
            "text": postTextMess,
            "senderId": idUserDocument,
            "timestamp": FieldValue.serverTimestamp(),
            "status": "new"
        ]
        
        // 3. Используем автоматический ID документа
        Firestore.firestore()
            .collection("developerMessages") // Фиксированное имя коллекции
            .document() // Автоматический ID
            .setData(messageData) { error in
                if let error = error {
                    print("❌ Ошибка отправки сообщения: \(error.localizedDescription)")
                    completion(.failure(error))
                } else {
                    print("✅ Сообщение разработчику успешно сохранено")
                    completion(.success("Сообщение отправлено"))
                }
            }
    }
    

    
    
    
    
    
    
    
    //MARK: СОЗДАНИЕ ЖАЛОБЫ - ОТПРАВКА В ОБЩУЮ БАЗУ ЖАЛОБ
    func sendComplaintAllBaseData(postTextMess: String, idUserBADviolator: String, userGOOGpersonSender: String, idDocument: String, typeDocument: String, collection: String, text: String, textComment: String, completion: @escaping (Result<String, Error>) -> Void) {
       
        
        let dateCurrent = Date().description
        
        // 2. Создаем правильную структуру данных
        let messageData: [String: Any] = [
            "postTextMess": postTextMess,
            "idUserBADviolator": idUserBADviolator,
            "timestamp": FieldValue.serverTimestamp(),
            "status": "new",
            "idDocument": idDocument,
            "typeDocument": typeDocument,
            "collection": collection,
            "text": text,
            "data": dateCurrent,
            "textComment": textComment,
            "userGOOGpersonSender": userGOOGpersonSender
        ]
        
        //  автоматический ID документа
        Firestore.firestore()
            .collection("baseAllComplaints") // Фиксированное имя коллекции
            .document() // Автоматический ID
            .setData(messageData) { error in
                if let error = error {
                    print("❌ Ошибка отправки сообщения: \(error.localizedDescription)")
                    completion(.failure(error))
                } else {
                    print("✅ жалоба успешно отправелна модераторам")
                    completion(.success("Жалоба передана администратору, спасибо за помощь!"))
                }
            }
    }
    
    
    
    
    /// ПОЛУЧИТЬ ПОЛЕ  allidComplaintUsers ИЗ  profileInfo КОНКРЕТНОГО ПОЛЬЗОВАТЕЛЯ КОЛЛЕКЦИИ users
    func getComplaintData(
        userId: String,
        completion: @escaping () -> Void
    ) async throws -> (complaintUsers: [String], complaintCount: Int) {
        defer {
            DispatchQueue.main.async {
                completion()
            }
        }
        
        guard !userId.isEmpty else {
            throw NSError(domain: "Invalid userId", code: 400)
        }
        
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(userId)
            .getDocument()
        
        guard let data = snapshot.data(),
              let profileInfo = data["profileInfo"] as? [String: Any] else {
            return ([], 0)
        }
        
        let users = profileInfo["allidComplaintUsers"] as? [String] ?? []
        let count = profileInfo["countComplaint"] as? Int ?? 0
        
        return (users, count)
    }
    
    
    
    //MARK: ОБНОВЛЕНИЕ одного ПОЛЯ ПОСТА нужного типа по ID  поста
    
    /// еще не использовал эту функцию!!!!!!!!! код 020 -> viewModel
    func updateURLImageAutorPOST_Actions(typeDoc: String , newURLimage: String, uidPost: String) async throws {
        guard !uidPost.isEmpty else {
            throw NSError(domain: "Invalid uid", code: 400)
        }
        
        // путь к вложенному полю через точку
        let updates2 = ["urlImageAutor": newURLimage]
        
        try await Firestore.firestore()
            .collection(typeDoc)
            .document(uidPost)
            .updateData(updates2)
    }
    

    
    
    
    
    
    
    
    
    
    
    
    //MARK:  ---    ⬇︎   МЕНЕДЖЕР РАБОТЫ С ЧАТАМИ + шифровка   ⬇︎   -------------------------------------------

    /// Получение и дешифрование сообщений чата
//    func getEncryptedMessages(chatId: String, user1: String, user2: String, completion: @escaping (Result<[Chats.Message], Error>) -> Void) {
//        
//        // Проверяем PIN сессию
////          guard let userPin = PinSessionManager.getCurrentPin() else {
////              print("❌ PIN сессия не активна для дешифрования")
////              completion(.success([])) // или возвращаем ошибку
////              return
////          }
//        
//        
//        let db = Firestore.firestore()
//        
//        db.collection("chats").document(chatId)
//            .collection("messages")
//            .order(by: "timestamp", descending: false)
//            .addSnapshotListener { querySnapshot, error in
//                if let error = error {
//                    completion(.failure(error))
//                    return
//                }
//                
//                guard let documents = querySnapshot?.documents else {
//                    completion(.success([]))
//                    return
//                }
//                
//                var decryptedMessages: [Chats.Message] = []
//                
//                for document in documents {
//                    let data = document.data()
//                    
//                    // Проверяем, зашифровано ли сообщение
//                    let isEncrypted = data["isEncrypted"] as? Bool ?? false
//                    var messageText = data["text"] as? String ?? ""
//                    
//                    
//                    
//                    // Если сообщение зашифровано - дешифруем с ключом ЧАТА
//                    if isEncrypted, let decryptedText = MessageCryptoManager.decryptMessage(
//                        messageText,
//                        chatBetween: user1,
//                        and: user2
//                    ) {
//                        messageText = decryptedText
//                    }
//                    
//                    guard let senderId = data["senderId"] as? String,
//                          let timestamp = data["timestamp"] as? Timestamp else {
//                        continue
//                    }
//                    
//                    let message = Chats.Message(
//                        id: document.documentID,
//                        text: messageText,
//                        senderId: senderId,
//                        timestamp: timestamp.dateValue(),
//                        isRead: data["read"] as? Bool ?? false,
//                        reactions: data["reactions"] as? [String: String]
//                    )
//                    
//                    decryptedMessages.append(message)
//                }
//                
//                completion(.success(decryptedMessages))
//            }
//    }

    /// Отправка зашифрованного сообщения в чат
    func sendEncryptedMessageToChat(receiverId: String, text: String, completion: @escaping (Bool) -> Void) {
        guard let currentUser = Auth.auth().currentUser else {
            completion(false)
            return
        }
        
        // Проверяем что PIN сессия активна
//            guard let userPin = PinSessionManager.getCurrentPin() else {
//                print("❌ PIN сессия не активна пин = nil")
//                completion(false)
//                return
//            }
        
        // Шифруем с ключом ЧАТА (обоих пользователей) + PIN
        guard let encryptedText = MessageCryptoManager.encryptMessage(
            text,
            chatBetween: currentUser.uid,
            and: receiverId
        ) else {
            print("❌ Не удалось зашифровать сообщение")
            completion(false)
            return
        }
        
        let participants = [currentUser.uid, receiverId].sorted()
        let chatId = participants.joined(separator: "_")
        
        let messageData: [String: Any] = [
            "text": encryptedText, // ЗАШИФРОВАННЫЙ текст
            "senderId": currentUser.uid,
            "timestamp": FieldValue.serverTimestamp(),
            "read": false,
            "reactions": [:],
            "isEncrypted": true // Помечаем как зашифрованное
        ]
        
        let db = Firestore.firestore()
        let chatRef = db.collection("chats").document(chatId)
        
        // Обновляем данные чата
        let chatData: [String: Any] = [
            "participants": participants,
            "lastMessage": text,//"🔒 Зашифрованное сообщение",
            "timestamp": FieldValue.serverTimestamp()
        ]
        
        chatRef.setData(chatData, merge: true) { error in
            if let error = error {
                print("❌ Ошибка обновления чата: \(error)")
                completion(false)
                return
            }
            
            // Добавляем зашифрованное сообщение
            chatRef.collection("messages").addDocument(data: messageData) { error in
                if let error = error {
                    print("❌ Ошибка отправки сообщения: \(error)")
                    completion(false)
                } else {
                    print("✅ Зашифрованное сообщение отправлено")
                    completion(true)
                }
            }
        }
    }

    /// Добавление реакции к зашифрованному сообщению
    func addReactionToEncryptedMessage(chatId: String, messageId: String, reaction: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = Auth.auth().currentUser else {
            completion(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "Пользователь не авторизован"])))
            return
        }
        
        let db = Firestore.firestore()
        let messageRef = db.collection("chats").document(chatId)
            .collection("messages").document(messageId)
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            let documentSnapshot: DocumentSnapshot
            do {
                try documentSnapshot = transaction.getDocument(messageRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            var reactions = documentSnapshot.data()?["reactions"] as? [String: String] ?? [:]
            reactions[user.uid] = reaction
            
            transaction.updateData([
                "reactions": reactions,
                "lastUpdate": FieldValue.serverTimestamp()
            ], forDocument: messageRef)
            
            return nil
        }) { (object, error) in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
}




