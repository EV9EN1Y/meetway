//
//  searchScreen.swift
//  IVAARO
//
//  Created by Евгений Черников on 19.05.2025.
//

import Foundation
import SwiftUI

struct SearchScreen: View {
    
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    @State private var currentCounry: String = ""
    @FocusState private var currentCounryFocused: Bool
    
    @State private var currentLocate: String = ""
    @FocusState private var currentLocateFocused: Bool
    
    @State private var nativeLanguage: String = ""
    @FocusState private var nativeLanguageFocused: Bool
    
    @State private var secondlLanguage: String = ""
    @FocusState private var secondlLanguageFocused: Bool
    
    @State private var profession: String = ""
    @FocusState private var professionFocused: Bool
    
    @State private var scills: String = ""
    @FocusState private var scillsFocused: Bool
    
    @State private var visitedcountry: String = ""
    @FocusState private var visitedcountryFocused: Bool
    
    @State private var visitedLocate: String = ""
    @FocusState private var visitedLocateFocused: Bool
    
    @State private var nickName: String = ""
    @FocusState private var nickNameFocused: Bool
    
    @State private var status: String = ""
    @FocusState private var statusFocused: Bool
    
    @State private var anyData: String = ""
    @FocusState private var anyDataFocused: Bool
    
    @State private var isLoading: Bool = false
   
    var body: some View {
        ZStack{
            ScrollView(.vertical) {
                
                /// КОНТЕЙНЕР СО ВСЕМИ ПОЛЯМИ
                VStack() {
                    
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Страна проживания")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Страна ", text: $currentCounry)
                                .animation(.easeInOut(duration: 0.2), value: currentCounryFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($currentCounryFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(currentCounryFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: currentCounryFocused)
                            
                            
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }
                    .padding(.top, 30)
                    .onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Место проживания")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Локация", text: $currentLocate)
                                .animation(.easeInOut(duration: 0.2), value: currentLocateFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($currentLocateFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(currentLocateFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: currentLocateFocused)
                            
                                
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Родной язык")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Русский", text: $nativeLanguage)
                                .animation(.easeInOut(duration: 0.2), value: nativeLanguageFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($nativeLanguageFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(nativeLanguageFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: nativeLanguageFocused)
                            
                                
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Второй язык")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("English", text: $secondlLanguage)
                                .animation(.easeInOut(duration: 0.2), value: secondlLanguageFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($secondlLanguageFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(secondlLanguageFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: secondlLanguageFocused)
     
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Профессия")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Специальность", text: $profession)
                                .animation(.easeInOut(duration: 0.2), value: professionFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($professionFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(professionFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: professionFocused)
                               
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Навыки")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Умения / хобби", text: $scills)
                                .animation(.easeInOut(duration: 0.2), value: scillsFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($scillsFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(scillsFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: scillsFocused)
                               
                               
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Посещенная страна")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Россия", text: $visitedcountry)
                                .animation(.easeInOut(duration: 0.2), value: visitedcountryFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($visitedcountryFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(visitedcountryFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: visitedcountryFocused)
                               
                               
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Посещенное место")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Эрмитаж", text: $visitedLocate)
                                .animation(.easeInOut(duration: 0.2), value: visitedLocateFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($visitedLocateFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(visitedLocateFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: visitedLocateFocused)
                               
                            
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    ///-------------------------------------------------------
                    
                    HStack {
                        VStack {
                            Text("Никнейм")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("", text: $nickName)
                                .animation(.easeInOut(duration: 0.2), value: nickNameFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($nickNameFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(nickNameFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: nickNameFocused)
                               
                                
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Статус")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Готов к общению", text: $status)
                                .animation(.easeInOut(duration: 0.2), value: statusFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($statusFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(statusFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: statusFocused)
                               
                                
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    ///-------------------------------------------------------
                    HStack {
                        VStack {
                            Text("Дополнительное поле")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        }
                        .padding(.leading, 16)
                        
                        VStack {
                            TextField("Интересующие Вас данные", text: $anyData)
                                .animation(.easeInOut(duration: 0.2), value: anyDataFocused)
                                .padding(12)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .cornerRadius(10)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .focused($anyDataFocused)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(anyDataFocused ? Color.borderBlue : Color.clear, lineWidth: 2)
                                )
                                .animation(.easeInOut(duration: 0.2), value: anyDataFocused)
                               
                                
                        }
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    }.onTapGesture {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    ///-------------------------------------------------------
                    
                    Button {
                        isLoading = true
                        print("запрос на поиск")
                        
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) // убрать клаву
                        
                        //поиск по параметрам и потом переход на экран
                        print(" НИЖЕ КЛЮЧИ ДЛЯ ПОИСКА ПОЛЬЗОВАТЕЛЕЙ =====================")
                        print("\(currentCounry)")
                        print("\(currentLocate)")
                        print("\(nativeLanguage)")
                        print("\(secondlLanguage)")
                        print("\(profession)")
                        print("\(scills)")
                        print("\(visitedcountry)")
                        print("\(visitedLocate)")
                        print("\(nickName)")
                        print("\(anyData)")
                        print("\(status)")
                        print(" ВЫШЕ КЛЮЧИ ДЛЯ ПОИСКА ПОЛЬЗОВАТЕЛЕЙ =====================")
                        // преобразование данных
                        
                        var searchTerms  = [""]
                       
                        searchTerms += viewModel.processStringToWords(currentCounry)
                        searchTerms += viewModel.processStringToWords(currentLocate)
                        searchTerms += viewModel.processStringToWords(nativeLanguage)
                        searchTerms += viewModel.processStringToWords(secondlLanguage)
                        searchTerms += viewModel.processStringToWords(profession)
                        searchTerms += viewModel.processStringToWords(scills)
                        searchTerms += viewModel.processStringToWords(visitedcountry)
                        searchTerms += viewModel.processStringToWords(visitedLocate)
                        searchTerms += viewModel.processStringToWords(nickName)
                        searchTerms += viewModel.processStringToWords(anyData)
                        searchTerms += viewModel.processStringToWords(status)
           
                        //  .filter { !$0.isEmpty }

                        
                        viewModel.getUserData(keySearch: searchTerms) {
                            router.navigateTo(.LisAfterSearch)
                            isLoading = false
                        }
                        
                    } label: {
                        Text("Найти")
                    }
                    .frame(width: UIScreen.main.bounds.width - 50, height: 40)
                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigBackG)
                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG)
                    .cornerRadius(25)
                    .padding(.top, 35)
                    
                }
                
                
                
            }
            .padding(.top, 15)
            
            if isLoading {
                LoadingOverlay2()  //    LoadingOverlay() // индикатор загрузки
            }
        }
        .addSwipeBackGesture {  // свайп
            router.navigateBack()
            // dismiss() //закр экран
        }
        .navigationBarHidden(true)
        
        .overlay(
               VStack {
                   HStack {
                       // Кастом кнопка "Назад"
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
                       .padding(.top, )
                       
                       Spacer()
                   }
                   Spacer()
               }
           )
    }
    
}


//#Preview {
//    SearchScreen()
//}


