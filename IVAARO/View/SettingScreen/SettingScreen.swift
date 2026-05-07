//
//  SettingScreen.swift
//  IVAARO
//
//  Created by Евгений Черников on 25.04.2025.
//

import Foundation
import SwiftUI
import YandexLoginSDK

struct SettingScreen: View {
    
    @EnvironmentObject var viewModel: ViewModel
    
    @EnvironmentObject private var router: NavigationRouter
    
    @State var name: String = ""
    @State var profission: String = ""
    @State var nickName: String = ""
    
    @State var country: String = ""
    @State var language: String = ""
    
 
               
    @State var secondLanguage: String = ""
    @State var pleseRezident: String = ""
    
    
    @State var themeColor: String = "green" // default
    @State var themeOpacity: String = "1"
    
    @State private var localOpacity: Double = 0.95
    
    private var collorBackground = (Color.green.opacity(0.7))
    
    @State private var showingLogoutAlert = false
    @State private var deleteProffileAllert = false
    @State private var deleteProffileAllertDeep = false
    
    
    @FocusState private var nameFocused: Bool
    @FocusState private var nickNameFocused: Bool
    @FocusState private var professionFocused: Bool
    @FocusState private var langwFocused: Bool
    @FocusState private var countryLiveFocused: Bool
    @FocusState private var secondLanguageFocused: Bool
                            
    @FocusState private var pleseRezidentFocused: Bool
    
    @State private var alertTextNick: String = ""
    @State private var alertNickBool = false
    @State private var alertNickBoolSecs = false
    @State private var alertNickBoolErr = false
    
    @State private var alertNameBoolErr = false
    
    @State private var sendMessameForDeveloper = ""
    @State private var sendMessameForDeveloperAlert = false
    @FocusState private var sendMessameForDeveloperFocused: Bool
    @State private var textAlertMessDevelop = ""
    @State private var textAlertMessDevelopTitle = ""
    
    @State private var errProfesion = false
    @State private var errMainLangvage = false
    @State private var errTwoLangvage = false
    @State private var errContry = false
    @State private var errPlace = false
    
    @State private var bisyNickName: Bool = false
    
    
    let fbMenage = FireBaseManager()
    
    var body: some View {
        
        VStack {
            
           
            
            Spacer()
            
            VStack {
                
                
                
                ScrollView(.vertical, showsIndicators: false) {
                    
                    VStack(spacing: 15) {
        
                        //MARK:  Блок 1 - Имя - nik - профессия
                        VStack(alignment: .leading, spacing: 0) {
                            
                            
                            //MARK:   Ник-нейм
                            
                            HStack {
                                Text("Ник-нейм")
                                    .font(.system(size: 15))
                                Text("Должен быть уникальным")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            
                            TextField(viewModel.userProfile.nickName, text: $nickName)
                                
                                .focused($nickNameFocused)
                                .padding(10)
                            
                                .background(alertNickBoolErr ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .animation(.easeInOut, value: alertNickBoolErr)
                            
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                               
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(nickNameFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: nickNameFocused)
                                .padding(.bottom, 10)
                               
                                .submitLabel(.done)
                                .onChange(of: nickName) {   newValue in
                                    
                                    nickNameLogicChange()
                                 /*
                                    if nickName != viewModel.userProfile.nickName {
                                        print("не совпадает с первоначальным")
                                        
                                        // можно тольок эти буквы и цифры для ввода - то есть пробелы нельзя
                                        let allowedCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789йцукенгшщзхъфыывапролджэячсмитьбюЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧС@_МИТЬБЮ")
                                        let filtered = nickName.unicodeScalars.filter { allowedCharacters.contains($0) }
                                        
                                        nickName = String(filtered)
                                        
                                        /// проверка на плохие слова
                                        if  viewModel.checkWord(text: nickName) {
                                            print("успешная проверка на прохие слова")
                                            
                                            /// проверка на уникальность
                                            self.fbMenage.checkUniqueNikname(newNickName: nickName) { isAvailable, answer in
                                                print("запуск проверки на уникальность")
                                                if isAvailable {
                                                    print("успешно имя свободно")
                                                    // все ок свободен - подкрасить в зеленое
                                                    alertNickBoolErr = false
                                                    alertNickBoolSecs = true
                                                    viewModel.userProfile.nickName = nickName
                                                    alertNickBool = false
                                                    // UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                                    
                                                } else {
                                                    print("неудача - имя занято")
                                                    // алерт имя занято или более 20 или менее 4 == answer
                                                    alertTextNick = answer
                                                    alertNickBool = true
                                                    alertNickBoolSecs = false
                                                    alertNickBoolErr = true
                                                    nickName = viewModel.userProfile.nickName
                                                }
                                            }
                                            
                                            
                                        }  else {
                                            // алерт  - плохие  слова подкрасить в красное текст поле
                                            print("обнаружено плохое слово")
                                            alertNickBoolSecs = false
                                            alertNickBoolErr = true
                                            nickName = viewModel.userProfile.nickName
                                        }
                                    }
                                    print("нет изменений")
                                */
                                    
                                    
                                    
                                }
                                .onAppear {
                                    nickName = viewModel.userProfile.nickName  // начальное значение
                                }
                            
                                .onSubmit {
                                    saveuserProfile()    // успех - сохраняю fb
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    
                                }

//                                .alert("Ошибка", isPresented: $alertNickBool) {
//                                    Button("OK", role: .cancel) {
//                                        alertNickBoolErr = false
//                                        nickName = viewModel.userProfile.nickName
//                                    }
//                                } message: {
//                                    Text("")
//                                }
                            
                            
                            //MARK:   Имя  ----------------------------------------------
                            
                            
                            
                            
                            HStack {
                                Text("Имя")
                                    .font(.system(size: 15))
                                Text("Отображается в профиле")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            
                            TextField(viewModel.userProfile.name, text: $name)
                                .focused($nameFocused)
                                .padding(10)
                            
                            
                                .background(alertNameBoolErr ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .animation(.easeInOut, value: alertNameBoolErr)
                            

                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                               
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(nameFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: nameFocused)
                            //  .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.bottom, 10)
                                .onChange(of: name) {   newValue in
                                    nameLogicChange()
                                    
                                }
                                .onAppear {
                                    name = viewModel.userProfile.name  // начальное значение
                                }
                                .submitLabel(.done)
                                .onSubmit {
                                    saveuserProfile()
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            
//                                .alert("Ошибка", isPresented: $alertNameBoolErr) {
//                                    Button("OK", role: .cancel) {
//                                        alertNameBoolErr = false
//                                        name = viewModel.userProfile.name
//                                    }
//                                } message: {
//                                    Text("")
//                                }
                            
                            // -----------------------------
                            
                            
                            
                            
                            
                            //MARK:     Основная профессия
                            
                            HStack {
                                Text("Основная профессия")
                                    .font(.system(size: 15))
                                Text("Отображается в профиле")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            TextField(viewModel.userProfile.profession, text: $profission)
                                .focused($professionFocused)
                            //  .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(10)
                            
                                .background(errProfesion ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .animation(.easeInOut, value: errProfesion)
                            
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                               
                                .onChange(of: profission) {   newValue in
                                    professionLogicChange()
                                    
                                    
                                   
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(professionFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: professionFocused)
                                .onAppear {
                                    profission = viewModel.userProfile.profession
                                }
                                .submitLabel(.done)
                                .onSubmit {
                                    saveuserProfile()
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            
//                                .alert("Ошибка", isPresented: $errProfesion) {
//                                    Button("OK", role: .cancel) {
//                                        errProfesion = false
//                                        profission = viewModel.userProfile.profession
//                                    }
//                                } message: {
//                                    Text("")
//                                }
 
                        } //vstack block
                        .padding()
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(.black.opacity(0.3), lineWidth: 1)
                        )
         
       
    
                        //MARK:  Блок       2 Основной - Язык
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text("Основной язык")
                                    .font(.system(size: 15))
                                Text("Влияет на перевод сообщений в чатах")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            TextField(viewModel.userProfile.language, text: $language)
                                .focused($langwFocused)
                            // .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(10)
                            
                                .background(errMainLangvage ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .animation(.easeInOut, value: errMainLangvage)
                            
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                               
                                .onChange(of: language) {  newValue in
                                    languageLogicChange()
                                    
                                   
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(langwFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: langwFocused)
                                .onAppear {
                                    language = viewModel.userProfile.language
                                }
                                .submitLabel(.done)
                                .onSubmit {
                                    saveuserProfile()
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
//                                .alert("Ошибка", isPresented: $errMainLangvage) {
//                                    Button("OK", role: .cancel) {
//                                        errMainLangvage  = false
//                                        language = viewModel.userProfile.language
//                                    }
//                                } message: {
//                                    Text("")
//                                }
////                            
                            
                            //MARK: Второй язык -------------------------
                            
                            HStack {
                                Text("Второй язык")
                                    .font(.system(size: 15))
                                Text("")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            TextField(viewModel.userProfile.secondLanguage, text: $secondLanguage)
                                .focused($secondLanguageFocused)
                            // .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(10)
                          
                                .background(errTwoLangvage ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                            
                                .animation(.easeInOut, value: errTwoLangvage)
                            
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
//                           
                                .onChange(of: secondLanguage) {   newValue in
                                    secondLangLogicChange()

                                }
                            
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(secondLanguageFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: secondLanguageFocused)
                                .onAppear {
                                    secondLanguage = viewModel.userProfile.secondLanguage
                                }
                                .submitLabel(.done)
                                .onSubmit {
                                    saveuserProfile()
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
//                                .alert("Ошибка", isPresented: $errTwoLangvage) {
//                                    Button("OK", role: .cancel) {
//                                        errTwoLangvage = false
//                                        secondLanguage = viewModel.userProfile.secondLanguage
//                                    }
//                                } message: {
//                                    Text("")
//                                }
                            
                        }
                        .padding()
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(.black.opacity(0.3), lineWidth: 1)
                        )
      
                        
       
                 
                 //MARK:         Блок 3 - Страна проживания
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text("Страна проживания")
                                    .font(.system(size: 15))
                                Text("")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            TextField(viewModel.userProfile.country, text: $country)
                                .focused($countryLiveFocused)
                                .padding(10)
                                                    
                            
                            
                                .background(errContry ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .animation(.easeInOut, value: errContry)
 
                            
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                               
                                .onChange(of: country) {   newValue in
                                    countryLogicChange()
                                    
                                
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(countryLiveFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: countryLiveFocused)
                                .onAppear {
                                    country = viewModel.userProfile.country
                                }
                                .submitLabel(.done)
                                .onSubmit {
                                    saveuserProfile()
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
//                                .alert("Ошибка", isPresented: $errContry) {
//                                    Button("OK", role: .cancel) {
//                                        errContry = false
//                                        country = viewModel.userProfile.country
//                                    }
//                                } message: {
//                                    Text("")
//                                }
                            
                            
                            //MARK:  Место проживания -------------------------------------
                            HStack {
                                Text("Место проживания")
                                    .font(.system(size: 15))
                                Text("Населенный пункт или район")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            TextField(viewModel.userProfile.placeOfResidence, text: $pleseRezident)
                                .focused($pleseRezidentFocused)
                            //.textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(10)
                            
                                .background(errPlace ? Color.red.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .animation(.easeInOut, value: errPlace)
                            
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                             
                                .onChange(of: pleseRezident) {   newValue in
                                    placeLogicChange()
                                    
                                  
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 11)
                                        .stroke(pleseRezidentFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: pleseRezidentFocused)
                                .onAppear {
                                    pleseRezident = viewModel.userProfile.placeOfResidence
                                }
                                .submitLabel(.done)
                                .onSubmit {
                                    saveuserProfile()
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
//                                .alert("Ошибка", isPresented: $errPlace) {
//                                    Button("OK", role: .cancel) {
//                                        errPlace = false
//                                        pleseRezident = viewModel.userProfile.placeOfResidence
//                                    }
//                                } message: {
//                                    Text("")
//                                }
//                            
                            
                            
                        }
                        .padding()
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(.black.opacity(0.3), lineWidth: 1)
                        )
                       
                        ///  блок цвета
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text("Цветовая тема приложения")
                                    .font(.system(size: 15))
                                Text(viewModel.userProfile.themeColor)
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            HStack {
                                ZStack{
                                    VStack{
                                        ZStack{
                                            Rectangle()
                                                .fill(Color.gray.opacity(0.7))
                                                .cornerRadius(35)
                                                .frame(width: UIScreen.main.bounds.width  - 40)
                                                .frame( height: 40)
                                            
                                            let w: CGFloat = 25
                                            
                                            HStack{
                                                Rectangle().fill(Color.red).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - red")
                                                    themeColor = "red"
                                                    viewModel.userProfile.themeColor = "red"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                    
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.orange).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - orange")
                                                    themeColor = "orange"
                                                    viewModel.userProfile.themeColor = "orange"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.yellow).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - yellow")
                                                    themeColor = "yellow"
                                                    viewModel.userProfile.themeColor = "yellow"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.green).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - green")
                                                    themeColor = "green"
                                                    viewModel.userProfile.themeColor = "green"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.blue).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - blue")
                                                    themeColor = "blue"
                                                    viewModel.userProfile.themeColor = "blue"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.purple).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - purple")
                                                    themeColor = "purple"
                                                    viewModel.userProfile.themeColor = "purple"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.pink).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - pink")
                                                    themeColor = "pink"
                                                    viewModel.userProfile.themeColor = "pink"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.gray).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - gray")
                                                    themeColor = "gray"
                                                    viewModel.userProfile.themeColor = "gray"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                Spacer()
                                                Rectangle().fill(Color.cyan).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - cyan")
                                                    themeColor = "cyan"
                                                    viewModel.userProfile.themeColor = "cyan"
                                                    UserDefaults.standard.set(themeColor, forKey: "themeColorUser") // сохранил в юд
                                                }
                                                
                                            }
                                            .padding(.horizontal, 5)
                                        }
                                        
                                        
                                        // слайдер-----не нужен----------------------------------------------------
                                        //                                        Slider(
                                        //                                            value: $localOpacity,
                                        //                                            in: 0.1...1.0,
                                        //                                            step: 0.1,
                                        //                                            onEditingChanged: { editing in
                                        //
                                        //                                            }
                                        //                                        )
                                        //                                        .frame(width: .infinity)
                                        //                                        .onAppear {
                                        //
                                        //                                        }
                                        //                                        .onChange(of: localOpacity) { newValue in
                                        //                                            print("новое значение \(newValue)") // 0.6
                                        //                                            let newOpacity: String = String(newValue)
                                        //                                            self.themeOpacity = newOpacity
                                        //                                        }
                                        // слайдер---------------------------------------------------------
                                        
                                    }
                                    .frame(width: .infinity )
                                    
                                    
                                }
                            }
                            
                        }
                        .padding()
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(25)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(.black.opacity(0.3), lineWidth: 1)
                        )
                        
                        
                        
                        
                    }
                    .padding(.horizontal, 15) //  горизонтальный padding для всего VStack
                    
                    
                    
                    
                    
                    
                    
                    
                    
                    //MARK: блок жалоб и преджложений   ⬇︎⬇︎   ------------------------------
                    
                    
                    HStack {
                        Text("👨‍💻")
                            .font(.system(size: 35))
                        
                        Text("Техподдержка")
                            .font(.system(size: 15))
                             
                            
                             Spacer()
                    }
                    .padding(.horizontal, 30)
                    
                    HStack{
                        Text("Проект находится на стадии разработки и тестирования, прошу отнестись с пониманием к найденным багам. Приложение разработанно и поддерживается одним разработчиком, если Вы нашли баг или у Вас есть предложение, то пожалуйста, сообщите об этом. Вместе мы можем создать приложение лучше!")
                            .font(.system(size: 13))
                            .foregroundColor(.gray.opacity(0.6))
                    }
                    .padding(.horizontal, 30)
                    
                    
                    HStack {
                        DynamicHeightTextEditor(text: $sendMessameForDeveloper, minHeight: 40, maxHeight: 450, lineLimit: 150)
                            .font(.callout)
                            .scrollContentBackground(.hidden)
                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                            .cornerRadius(10)
                            .focused($sendMessameForDeveloperFocused)
                           
                            .animation(.easeInOut(duration: 0.2), value: sendMessameForDeveloperFocused)
                            .padding(.horizontal, 10)
                            .multilineTextAlignment(.leading)
                        
                        
                            .overlay(
                                RoundedRectangle(cornerRadius: 11)
                                    .stroke(sendMessameForDeveloperFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                            )
                            .animation(.easeInOut(duration: 0.2), value: sendMessameForDeveloperFocused)
                            .onAppear {
                                sendMessameForDeveloper = "Расскажите о проблеме..."
                            }
                            .submitLabel(.done)
                        
                            .onSubmit {
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                            .alert(textAlertMessDevelopTitle, isPresented: $sendMessameForDeveloperAlert) {
                                Button("OK", role: .cancel) {
                                    sendMessameForDeveloperAlert = false
                                }
                            } message: {
                                Text(textAlertMessDevelop)
                            }
                    }
                    .padding(.horizontal, 20)
                    
                    /// кнопка сохранить
                    Button {
                        
                        // сохранить на f-b данные сообщения жалоб и предложений
                        viewModel.fireMan.addMessageForDeveloper(postTextMess: self.sendMessameForDeveloper, idUserDocument: self.viewModel.myidProffile ) { result in
                            switch result {
                            case .failure(let error):
                                self.textAlertMessDevelopTitle = "Ошибка"
                                self.textAlertMessDevelop = "Может быть проблема с доступов в интернет?"
                                self.sendMessameForDeveloperAlert = true
                                
                            case .success:
                                self.textAlertMessDevelopTitle = "Спасибо!"
                                self.textAlertMessDevelop = "Сообщение успешно отправлено разработчику 😊"
                                self.sendMessameForDeveloperAlert = true
                                self.sendMessameForDeveloper = "Расскажите о проблеме..."
                            }
                        }
                        
                        print("🫡 сохранить на F_B данное обращение \(sendMessameForDeveloper) от пользователя id = \(viewModel.myidProffile)")
                        
                        
                    } label: {
                        Text("Отправить")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .background(
                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigBackG
                    )
                    .foregroundColor(
                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG
                    )
                    .cornerRadius(30)
                    .frame(height: 50)
                    .font(.system(size: 16, weight: .semibold))
                    .padding(.horizontal, 40)
                    
                    //MARK: блок жалоб и преджложений   ⬆︎    ------------------------------
                    
                    
                    
                    
                }   // ScrollView
                .padding(.top, 20)
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            print("скрол вниз5555555")
                            
                            if value.translation.height > 100 {
                                print("скрол вниз666666")
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                )
 
                Spacer()

                // нижние кнопки две
                HStack(spacing: 30) {
                    Text("выйти из профиля")
                        .foregroundColor(.black)
                        .onTapGesture {
                            showingLogoutAlert = true
                        }
                        .alert("Подтверждение выхода", isPresented: $showingLogoutAlert) {
                            Button("Отмена", role: .cancel) {}
                            Button("Выйти", role: .destructive) {
                                
                                viewModel.myidProffile = ""
                                viewModel.cellAllInfo.removeAll()
                                viewModel.userLocalesInfo.arrayLocateInfo.removeAll()
                                viewModel.userProfile =  UserDataProfile()
                                viewModel.keysSearch.removeAll()
                                
                                viewModel.AlienidProffile = ""
                                viewModel.cellAllInfoAlien.removeAll()
                                viewModel.userLocalesInfoAlien.arrayLocateInfo.removeAll()
                                viewModel.userProfileAlien =  UserDataProfile()
                                
                                try? YandexLoginSDK.shared.logout() // выход из текущей сессии авторизации яндекса

                                YandexDBManager.shared.logout() //  очистка JWT и др. данных
                                  
                             

                                self.router.navigateTo(.Welcome)
                            }
                        } message: {
                            Text("Вы уверены, что хотите выйти из профиля?")
                        }
                    
                    
                    // Spacer()
                    
                    
                    Text("Удалить профиль")
                        .foregroundColor(.red)
                        .onTapGesture {
                            deleteProffileAllert = true
                        }
                        .alert("Подтверждение ", isPresented: $deleteProffileAllert) {
                            Button("Отмена", role: .cancel) {}
                            Button("Удалить", role: .destructive) {
                                
                                deleteProffileAllertDeep = true
                            }
                        } message: {
                            Text("Вы уверены, что хотите навсегда удалить профиль?")
                        }
                    
                        .alert("Подтверждение удаления аккаунта", isPresented: $deleteProffileAllertDeep) {
                            Button("Отмена", role: .cancel) {}
                            Button("Удалить навсегда!", role: .destructive) {
                                
                              
                                YandexDBManager.shared.DELETE_User_Account { rezalt in
                                    switch rezalt {
                                    case .success():
                                        print("аккаунт полностью удален навсвегда ")
                                    case .failure(_):
                                        print("ошибка ")
                                    }
                                }
                                UserDefaults.standard.set([false, false, false, false, false, false], forKey: "key_1_enter") // очистка данных
                                self.router.navigateTo(.ContentView) // покажет пейдж лист  и потом на 
                                
                            }
                        } message: {
                            Text("Все данные профиля будут навсегда удалены. Восстановить данные будет невозможно. УДАЛИТЬ ПРОФИЛЬ НАВСЕГДА ? ")
                        }
                }
                
                
         
            } //  VStack 2
            
            
        }   // на нем лежит весь экран
        
        .addSwipeBackGesture {  // свайп
            router.navigateBack()
            // dismiss() //закр экран
        }
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    
                    ///  выход
                    router.navigateBack()
                    saveuserProfile()
                    
                }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Сохранить")
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                }
            }
        }
        
    } // body
    
    
    
    
    private func saveuserProfile() {
        
        if bisyNickName == false { // имя занято
            
        } else {
            // если имя свободно то добавим его во вью модель и потом сохраним - но тут может быть проблема если два юзера одновременно сохранят одинаковый ник
            viewModel.userProfile.nickName = self.nickName
        }
        
        
        viewModel.userProfile.profession = self.profission
        viewModel.userProfile.name = self.name
        viewModel.userProfile.country = self.country
        viewModel.userProfile.language = self.language
        viewModel.userProfile.secondLanguage = self.secondLanguage
        viewModel.userProfile.placeOfResidence = self.pleseRezident
        
        ///сохраняю cyan в дефолтс если не нажимались кружки цвета
        viewModel.userProfile.themeColor = UserDefaults.standard.string(forKey: "themeColorUser") ?? "cyan"
        
        /// обновляю на F-B
        viewModel.updateUserData() {  }
    }
    
    
    private func nickNameLogicChange() {
        
        if nickName != viewModel.userProfile.nickName {
            print("не совпадает с первоначальным")
            
            // можно тольок эти буквы и цифры для ввода - то есть пробелы нельзя
            let allowedCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789йцукенгшщзхъфыывапролджэячсмитьбюЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧС@_МИТЬБЮ")
            let filtered = nickName.unicodeScalars.filter { allowedCharacters.contains($0) }
            
            nickName = String(filtered)
            
            /// проверка на плохие слова
            if  viewModel.checkWord(text: nickName) {
                print("успешная проверка на прохие слова")

                //проверка уникальности
                
                
                YandexDBManager.shared.checkUniqueNickname(newNickName: nickName) { isAvailable, answer in
                    if isAvailable {
                        bisyNickName = true
                        print("успешно имя свободно")
                        // все ок свободен - подкрасить в зеленое
                        alertNickBoolErr = false
                        alertNickBoolSecs = true
                   
                        alertNickBool = false
                        // UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        
                    } else {
                        bisyNickName = false
                        print("неудача - имя занято")
                        // алерт имя занято или более 20 или менее 4 == answer
                        alertTextNick = answer
                        alertNickBool = true
                        alertNickBoolSecs = false
                        alertNickBoolErr = true
                       // nickName = viewModel.userProfile.nickName
                    }
                    
                }
                

                
            }  else {
                // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                alertNickBoolSecs = false
                alertNickBoolErr = true
              //  nickName = viewModel.userProfile.nickName
            }
        }
        print("нет изменений")
        
        
    }

    private func nameLogicChange() {
        
        
        if name != viewModel.userProfile.name {
            print("не совпадает с первоначальным")
            
            // можно тольок эти буквы и цифры для ввода - то есть пробелы нельзя
            let allowedCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789йцукенгшщзхъфыывапролджэячсмитьбюЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯ@_ЧСМИТЬБЮ")
            let filtered = name.unicodeScalars.filter { allowedCharacters.contains($0) }
            
            name = String(filtered)
            
            /// проверка на плохие слова
            if  viewModel.checkWord(text: name) {
                print("успешная проверка на прохие слова")
            }  else {
                // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                alertNameBoolErr = true
                name = viewModel.userProfile.name
            }
            
         
            
        }
    }
    
    private func professionLogicChange() {
        
        if profission != viewModel.userProfile.profession {
            print("не совпадает с первоначальным")
            
        
            
            /// проверка на плохие слова
            if  viewModel.checkWord(text: profission ) {
                print("успешная проверка на прохие слова")
            }  else {
                // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                errProfesion = true
                profission = viewModel.userProfile.profession
            }
        }
    }

    private func languageLogicChange() {
        
        
        if language != viewModel.userProfile.language {
            print("не совпадает с первоначальным")
            
          
            
            /// проверка на плохие слова
            if  viewModel.checkWord(text: language) {
                print("успешная проверка на прохие слова")
            }  else {
                // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                errMainLangvage = true
                language  = viewModel.userProfile.language
            }
        }
    }
    
    private func secondLangLogicChange() {
        
        if secondLanguage != viewModel.userProfile.secondLanguage {
            print("не совпадает с первоначальным")
            
//
//
//                                        /// проверка на плохие слова
            if  viewModel.checkWord(text: secondLanguage) {
                print("успешная проверка на прохие слова")
            }  else {
//                                            // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                errTwoLangvage = true
                secondLanguage = viewModel.userProfile.secondLanguage
            }
            
            
       }
    }
    
    private func countryLogicChange() {
        
        
        if country != viewModel.userProfile.country {
            print("не совпадает с первоначальным")
            
           
            
            /// проверка на плохие слова
            if  viewModel.checkWord(text: country) {
                print("успешная проверка на прохие слова")
            }  else {
                // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                errContry = true
                country = viewModel.userProfile.country
            }
        }
    }
    
    private func placeLogicChange() {
        
        
        if  pleseRezident != viewModel.userProfile.placeOfResidence {
            print("не совпадает с первоначальным")
            
            
            
            /// проверка на плохие слова
            if  viewModel.checkWord(text: pleseRezident) {
                print("успешная проверка на прохие слова")
            }  else {
                // алерт  - плохие  слова подкрасить в красное текст поле
                print("обнаружено плохое слово")
                errPlace = true
                pleseRezident = viewModel.userProfile.placeOfResidence
            }
        }
    }
    
}


//#Preview {
//    SettingScreen()
//}
