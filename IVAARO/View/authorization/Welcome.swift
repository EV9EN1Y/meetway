//
//  Welcome.swift
//  AAIVA
//
//  Created by Евгений Черников on 18.03.2025.
//

import Foundation
import FirebaseCore
import SwiftUI

struct Welcome: View {
    
    @EnvironmentObject var viewModel: ViewModel // Берём существующую
    @EnvironmentObject private var router: NavigationRouter
    @State private var isLoaded: Bool = false
    @State private var isRegisterAccount: Bool = false
    
    var body: some View {
        
        ZStack {
            
                        if isLoaded {
            
                            LoadingView().zIndex(1000)
                        }
            
            Color.white
                .edgesIgnoringSafeArea(.all) // Для того чтобы цвет заполнял весь экран
            
            VStack {
                Text("Добро пожаловать")
                    .font(.largeTitle)
                    .padding()
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                
                Button {
                    //   viewModel.isLoadedWellcome = true
                    
                    print("ЗАПУСК ПРОЦЕССА АВОРИЗАЦИИ")
                    isLoaded = true
                    
                    
//                    YandexDBManager.shared.loginWithYandex { success, yandexId, error in
//                        if success {
//                            viewModel.myidProffile = yandexId ?? ""
//                            print("✅ Успешный вход! Яндекс ID: \(yandexId ?? "")")
//                            viewModel.seett(yandex_id: yandexId ?? "") {
//                                //  viewModel.isLoadedWellcome = false
//                                isLoaded = false
//                                router.navigateTo(.FirstScrin)
//                            }
//                        } else {
//                            //если ошибка входа
//                            isLoaded = false
//                            print(" 😡  😡  😡//если ошибка входа = \(error ?? "нет ошибки") - success = \(success), yandexId = \(yandexId ?? "нет yandexId")")
//                            
//                            if error == "USER_NOT_REGISTERED" {
//                                print("аккаунта вообще не сузествует - > алерт о регистрации")
//                                isRegisterAccount = false
//                            }
//                            
//                            router.navigateTo(.Welcome)
//                        }
//                    }
                    
                    
                    // В методе loginWithYandex в Welcome экране:
                    YandexDBManager.shared.loginWithYandex { success, yandexId, error in
                        if success {
                            viewModel.myidProffile = yandexId ?? ""
                            print("✅ Успешный вход! Яндекс ID: \(yandexId ?? "")")
                            viewModel.seett(yandex_id: yandexId ?? "") {
                                isLoaded = false
                                router.navigateTo(.FirstScrin)
                                isRegisterAccount = false
                            }
                        } else {
                          
                            if let error = error, error.contains("USER_NOT_REGISTERED") {
                                print("❌ Пользователь не зарегистрирован")
                                print(" 😡  😡  😡//если ошибка входа = \(error) - success = \(success), yandexId = \(yandexId ?? "нет yandexId")")
                                isLoaded = false
                                if error == "USER_NOT_REGISTERED" {
                                    print("аккаунта вообще не сузествует - > алерт о регистрации")
                                    isRegisterAccount = true
                                }
                                
                                
                            } else {
                                print("❌ Другая ошибка входа: \(error ?? "unknown")")
                                print(" 😡  😡😡😡😡😡  😡//если ошибка входа = \(error ?? "нет ошибки") - success = \(success), yandexId = \(yandexId ?? "нет yandexId")")
                                isLoaded = false
                                isRegisterAccount = false
                                
                            }
                        }
                    }
                    
                    
                    
                    
                } label: {
                    Text("Войти")
                        .frame(maxWidth: .infinity)
                }
                .padding(10)
                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigBackG)
                .cornerRadius(10)
                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG)
                .contentShape(Rectangle()) // Делает всю область кликабельной
                
                
                
                Button {
                    router.navigateTo(.Registration)
                } label: {
                    Text("Зарегистрироваться")
                        .frame(maxWidth: .infinity)
                }
                .padding(10)
                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigEmptyBack)
                .cornerRadius(10)
                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigEmptyFore)
                .border(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigEmptyBorder, width: 1)
                .contentShape(Rectangle()) // Делает всю область кликабельной
                //                .cornerRadius(10)
                
            }
            .padding(20)
            
            
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        
        .alert("Ошибка входа", isPresented: $isRegisterAccount) {
            Button("OK", role: .cancel) {
                isRegisterAccount = false
                isLoaded = false
            }
        } message: {
            Text("Аккаунт не зарегистрирован. Пожалуйста, пройдите регистрацию")
            
        }
    }
    
}

