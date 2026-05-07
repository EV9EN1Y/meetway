//
//  NAVIGATION_ROUTER.swift
//  AAIVA
//
//  Created by Евгений Черников on 16.04.2025.
//

import Foundation
import SwiftUI


// Перечисление всех возможных экранов в приложении
enum Screen: Hashable {
    case ContentView
    case Welcome
    case Registration
    case RecoverPassword
    case EnterAccount(email: String, password: String)
    case FirstScrin
    case GoalScrin
    case RoadMap
    case SettingScreen
    case AllCountryScreen
    case Plases
    case SearchScreen
    case LisAfterSearch
    case Chats
    case FirstScreenUserView
    case GoalScreenUserView
    case RoadMapsUserView
    case listAllMyChats
    case PageList
    case AllCountryScreenUserView
    case PlasesUserView
    case LentaMainView
    
   
    var title: String {
        switch self {
        case .ContentView:       return "Экран 1"
        case .Welcome:           return "Экран 2"
        case .Registration:      return "Экран 3"
        case .RecoverPassword:   return "Экран 4"
        case .EnterAccount:      return "Экран 5"
        case .FirstScrin:        return "Экран 6"
        case .GoalScrin:         return "Экран 7"
        case .RoadMap:           return "Экран 8"
        case .SettingScreen :    return "Экран 9"
        case .AllCountryScreen:  return "Экран 10"
        case .Plases:            return "Экран 11"
        case .SearchScreen:      return "Экран 12"
        case .LisAfterSearch:    return "Экран 13"
        case .Chats:             return "Экран 14"
        case .FirstScreenUserView: return "Экран 15"
        case .GoalScreenUserView : return "Экран 16"
        case .RoadMapsUserView:    return "Экран 17"
        case .listAllMyChats:      return "Экран 18"
        case .PageList:            return "Экран 19"
        case .AllCountryScreenUserView: return  "Экран 20"
        case .PlasesUserView:           return "Экран 21"
        case .LentaMainView:            return "Экран 22"
        }
    }
}

//MARK: Класс для управления навигацией
class NavigationRouter: ObservableObject {
    // Массив путей, который отслеживает текущий стек навигации
    @Published var path = NavigationPath()
    
    // Функции для навигации к конкретным экранам
    func navigateTo(_ screen: Screen) {
        path.append(screen)
    }
    
    // Навигация назад на один экран
    func navigateBack() {
        path.removeLast()
    }
    
    // Возврат к корневому экрану
    func popToRoot() {
        path.removeLast(path.count)
        
    }
}
