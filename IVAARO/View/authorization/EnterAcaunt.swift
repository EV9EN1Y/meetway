//
//  EnterAccount.swift
//  AAIVA
//
//  Created by Евгений Черников on 18.03.2025.
//

import SwiftUI
import UIKit

struct EnterAccount: View {

    @State private var showPassword = false
    
    @EnvironmentObject var viewModel: ViewModel // Берём существующую
    @State  var email: String
    @State var password: String
    @State  var isRegistered: Bool = false
    @State private var isFailed: Bool = false
    @State private var errorMessage: String = ""
    
    @State private var isLoading = false
    
   
    
    @EnvironmentObject private var router: NavigationRouter

    let fireMan = FireBaseManager()
    
    
    @FocusState private var EmailFocused: Bool
    @FocusState var PaswFocused : Bool
    
    
    
    var body: some View {
        ZStack {
            Color.white
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            
            VStack {
                Text("MeetWay")
                    .padding(.bottom, 300)
                    .font(.system(size: 24))
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                
                Text("Вход")
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                
//                TextField("Email", text: $viewModel.mailRegistration)
//                    .padding(10)
//                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
//                    .cornerRadius(10)
//                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
//                    .focused($EmailFocused)
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 11)
//                            .stroke(EmailFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 2)
//                    )
//                    .animation(.easeInOut(duration: 0.2), value: EmailFocused)
//                    .onChange(of: viewModel.mailRegistration) {
//                        viewModel.mailRegistration = viewModel.mailRegistration.replacingOccurrences(of: " ", with: "")
//                        }
//                
//
//                
//                if showPassword {
//                    TextField("Пароль", text: $viewModel.passwRegistration)
//                        .padding(.trailing, 40) // Место для иконки
//                        .padding(10)
//                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
//                        .cornerRadius(10)
//                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
//                        .focused($PaswFocused)
//                        .onChange(of: viewModel.passwRegistration) {
//                            viewModel.passwRegistration = viewModel.passwRegistration.replacingOccurrences(of: " ", with: "")
//                            }
//                        .overlay(
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 11)
//                                    .stroke(PaswFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 2)
//                                
//                                // Иконка глаза внутри поля
//                                HStack {
//                                    Spacer()
//                                    Button(action: { showPassword.toggle() }) {
//                                        Image(systemName: showPassword ? "eye.slash" : "eye")
//                                            .foregroundColor(.gray)
//                                            .padding(.trailing, 12)
//                                    }
//                                }
//                            }
//                        )
//                        .animation(.easeInOut(duration: 0.2), value: PaswFocused)
//                    
//                } else {
//                    SecureField("Пароль", text: $viewModel.passwRegistration)
//                        .padding(.trailing, 40) // Место для иконки
//                        .padding(10)
//                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
//                        .cornerRadius(10)
//                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
//                        .focused($PaswFocused)
//                        .onChange(of: viewModel.passwRegistration) {
//                            viewModel.passwRegistration = viewModel.passwRegistration.replacingOccurrences(of: " ", with: "")
//                            }
//                        .overlay(
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 11)
//                                    .stroke(PaswFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 2)
//                                
//                                // Иконка глаза внутри поля
//                                HStack {
//                                    Spacer()
//                                    Button(action: { showPassword.toggle() }) {
//                                        Image(systemName: showPassword ? "eye.slash" : "eye")
//                                            .foregroundColor(.gray)
//                                            .padding(.trailing, 12)
//                                    }
//                                }
//                            }
//                        )
//                        .animation(.easeInOut(duration: 0.2), value: PaswFocused)
//                   
//                }
//                
                
                
                
                Button(action: { // кнопка входа в аккаунт после ввода пароля и логина
                   
                    isLoading = true
                    
                    //MARK: заблок на время эту функцию - тут при нажатии на войти происходит проверка зарегистрирован ли профиль и если да - то выполняется функция подгрузки данных пользователя и сохранение локально uid того кто вошел и потом переход на первый экран - иначе аллерт
                    
                    Button("Войти через Яндекс") {
                        // 🔥 ЭТУ СТРОКУ НУЖНО ЗАМЕНИТЬ:
                        // БЫЛО:
                        // YandexDBManager.shared.loginWithYandex { success, yandexId, error in
                        
                        // 🔥 СТАЛО:
                        print("🚀 Начало входа в аккаунт")
                        
                        // 🔥 ИСПРАВЛЕНИЕ: Не используем [weak self] для struct
                        YandexDBManager.shared.loginWithYandex { success, yandexId, error in
                            if success, let yandexId = yandexId {
                                self.viewModel.myidProffile = yandexId
                                UserDefaults.standard.set(yandexId, forKey: "myID")
                                print("✅ Успешный вход! Яндекс ID: \(yandexId)")
                                
                                self.viewModel.seett(yandex_id: yandexId) {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        self.router.navigateTo(.FirstScrin)
                                    }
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
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                    self.router.navigateTo(.FirstScrin)
                                                }
                                            }
                                        } else {
                                            print("❌ Обе попытки провалились")
                                            DispatchQueue.main.async {
                                                self.router.navigateTo(.EnterAccount(email: "", password: ""))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    /*
                    // проверка на зарегистрированность
                    fireMan.checkUserRegistration(email: viewModel.mailRegistration, password: viewModel.passwRegistration) { isRegistered, message, uid  in
                        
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
    
                           //     UserDefaults.standard.set(uid, forKey: "myUIDprofile")
                                UserDefaults.standard.set(self.viewModel.passwRegistration, forKey: "EnterPassword")
                                UserDefaults.standard.set(self.viewModel.mailRegistration, forKey: "EnterEmail")
                               
                                viewModel.loadLastMessageTimestamps()
                                
                                if !viewModel.myidProffile.isEmpty {
                                    viewModel.loadUserChats() // Загружаем чаты сразу при старте
                                    }
                                print("🛸🛸🛸 переход из EnterAccount")
                                    router.navigateTo(.FirstScrin) // переход на главный первый экран

                                isLoading = false
                                  
                            }

                        } else {
                            
                            
                            print("Ошибка: \(message ?? "")")
                            
                            if message == "Почта не подтверждена." {
                                self.errorMessage = "Email не подтвержден"
                            } else {
                                self.errorMessage = "Неверный логин или пароль"
                            }
                            
                            self.isFailed = true
                            
                           
                            let vibr = UIImpactFeedbackGenerator(style: .light)
                            vibr.impactOccurred()
                            
                            print("😍😍= \(viewModel.myidProffile)")
                        }
                    }
                    */
                    
                 //   router.navigateTo(.FirstScrin)  //MARK: это временное на время заблокировки
                    
                    
                    
                    
                  
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }) {
                    Text("Войти через Яндекс")
                        .padding(10)
                        .frame(maxWidth: .infinity)
 
                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG)
                        
                }
                .buttonStyle(AuthButtonStyle())
                
                NavigationLink(destination: RecoverPassword(email: self.email)) {
                    Text("Забыли пароль?")
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(.clear)
                        .cornerRadius(10)
                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                        .border(.clear, width: 0)
                }
            }
            .padding(20)
            .padding(.top, -150)
            
            //        Навигация на экран FirstScrin
            //            NavigationLink(
            //                destination: FirstScrin(viewModel: viewModel),                 // Передаём тот же экземпляр
            //                isActive: $isRegistered, //
            //                label: { EmptyView() }
            //            )
            
            if isLoading { // конец основного zstack экрана
                Color.black.opacity(0.1)
                           .ignoresSafeArea()
                           .allowsHitTesting(false) // Блокировка нажатий
                LoadingOverlay()
            }
               
        }
       
        .alert("Необходимо подтвердить почту", isPresented: $viewModel.showAlertRegistr) {
            Button("OK", role: .cancel) {
                viewModel.showAlertRegistr = false
            }
        } message: {
            Text("Письмо с подтверждением отправлено на ваш email")
        }
        
        
        
        
        
        
      //  .navigationBarHidden(false) //  скрытие навбара
        .navigationBarBackButtonHidden(true)
        
    
        
        .toolbar {
                   ToolbarItem(placement: .navigationBarLeading) {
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
                   }
               }
        
        
        
        .alert(isPresented: $isFailed) {
            Alert(
                title: Text("Упс... ошибочка"),
                message: Text(errorMessage),
                dismissButton: .default(Text("ОК")){
                    isLoading = false
                })
        }
       
    }
        
}

//#Preview {
//    ContentView()
//}



struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.gray.opacity(0.12)
                .ignoresSafeArea()
            ProgressView()
                .scaleEffect(2.5)
        }
        .padding(.top, -100)
    }
}


///   анимация кнопок
struct AuthButtonStyle: ButtonStyle {
    @EnvironmentObject var viewModel: ViewModel // Берём
    func makeBody(configuration: Configuration) -> some View {
        configuration.label

            .frame(maxWidth: .infinity)
            .cornerRadius(10)
            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG)
        
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
        
            .background(configuration.isPressed ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigBackG : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigBackG.opacity(0.8) )
            .cornerRadius(10)
    }
}
