//
//
//import SwiftUI


// kDr&*vUV$&Uktcy$&d7fiHypig$78@#&T86Of&746uf9ro8$79t08y&*^07%%*br


import SwiftUI
import YandexLoginSDK

class YandexLoginObserver: NSObject, YandexLoginSDKObserver {
    var onLoginResult: ((Result<LoginResult, Error>) -> Void)?
    
    func didFinishLogin(with result: Result<LoginResult, Error>) {
        DispatchQueue.main.async {
            self.onLoginResult?(result)
        }
    }
}

struct Registration: View {
    
    //static let shared = Registration()
    
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    // Основные поля
    @State var email: String = ""
    @State var birthday: String = ""
    @State var password: String = ""
    @State var name: String = ""
    @State var nickName: String = ""
    
    // Состояния
    @State private var checkRegistration: Bool = false
    @State private var isLoading = false
    @State private var showPassword = false
    
    // Яндекс
    @State private var yandexObserver: YandexLoginObserver?
    
    // Алерты
    @State private var isRegistrAlert: Bool = false
    @State private var allertCountPasswordCharacters = false
    @State private var allertCountnickNameCharacters = false
    @State private var allertNickFree = false
    
    let fireMan = FireBaseManager()
    
    // MARK: - Body
    var body: some View {
        ZStack {
            
            if isLoading {
                LoadingView().zIndex(100)
            }
            
            Color.white
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            
            VStack { //гениально
                headerView

                nameField
                nickNameField
        
                registerButton
                policyCheckbox
                
                Spacer()
            }
            .padding(20)
            
           
        }
        .onAppear {
     //       setupYandexObserver()
        }
        .onDisappear {
            if let observer = yandexObserver {
                YandexLoginSDK.shared.remove(observer: observer)
            }
        }
        
        
        .alert("Политика конфиденциальности", isPresented: $isRegistrAlert) {
            Button("OK", role: .cancel) {isLoading = false }
        } message: {
            Text("Необходимо согласие с политикой конфиденциальности")
        }
        
        
        .alert("Пароль", isPresented: $allertCountPasswordCharacters) {
            Button("OK", role: .cancel) { isLoading = false}
        } message: {
            Text("Пароль должен быть более 6 символов")
        }
        
        
        .alert("Никнейм", isPresented: $allertCountnickNameCharacters) {
            Button("OK", role: .cancel) {isLoading = false }
        } message: {
            Text("Никнейм должен быть более 3 символов")
        }
        
        .alert("Никнейм: '\(nickName)' занят 🥲", isPresented: $allertNickFree) {
            Button("OK", role: .cancel) { nickName = "" ; isLoading = false}
        } message: {
            Text("Придумайте другой Никнейм")
        }
        
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { router.navigateBack() }) {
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
    }
    
    
   // нажал зарегистрироваться
    
    private func registerUser() { //проверка запонености полей - добавить проверку на плохие слова
       
        if nickName.count < 3 {
            allertCountnickNameCharacters = true
            isLoading = false
            return
        }
        
        isLoading = true
        
        try? YandexLoginSDK.shared.logout() // выход из текущей сессии авторизации яндекса

        YandexDBManager.shared.logout() //  очистка JWT и др. данных
        
        
        YandexDBManager.shared.checkUniqueNickname(newNickName: nickName) { isAvailable, answer in
            
            if isAvailable {
print(" ответ проверки ника \(answer)")
                
                
                if !checkRegistration {
                    isRegistrAlert = true
                    return
                }

                YandexDBManager.shared.registerUserWithYandex(
                    name: name,
                    email: "",
                    nickName: nickName
                ) { success, userInfo, error in
                    
                    if success, let userInfo = userInfo {
                        print("✅ Успешная регистрация!")
                     
                        print("👤 Имя пользователя: \(userInfo.name)")
                        print("🎂 Дата рождения: \(userInfo.birthday ?? "не указана")") // 🎂 Дата рождения: 1997-11-23
                        
                       
                        DispatchQueue.main.async {
                            self.email = userInfo.email
                            self.name = userInfo.name
                            self.birthday = userInfo.birthday ?? ""
                        }
                        
                      
                       
                        YandexDBManager.shared.loginWithYandex { success, yandexId, error in
                            if success {
                                viewModel.myidProffile = yandexId ?? ""
                                print("✅ Успешный вход! Яндекс ID: \(yandexId ?? "")")
                                viewModel.seett(yandex_id: yandexId ?? "") {
                                    isLoading = false
                                    router.navigateTo(.FirstScrin)
                                }
                            } else {
                                isLoading = false
                            }
                        }
                    } else {
                        print("❌ Ошибка регистрации: \(error ?? "unknown")")
                        isLoading = false
                    }
                }
                
                
            } else {
                print(" ответ проверки ника \(answer)")
                allertNickFree = true
                isLoading = false
                
                return
            }
        }
        
        
      
        

    }
    
    // MARK: - Вью компоненты
    private var headerView: some View {
        VStack {
            Text("MeetWay")
                .padding(.top, 20)
                .font(.system(size: 33))
                .foregroundColor(.black)
            
            Text("Создать новый аккаунт")
                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
        }
    }
    
    private var nameField: some View {
        TextField("Имя", text: $name)
            .padding(10)
            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
            .cornerRadius(10)
    }
    
    private var nickNameField: some View {
        TextField("Уникальный ник-нейм", text: $nickName)
            .padding(10)
            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
            .cornerRadius(10)
    }
    

    
    private var registerButton: some View {
        Button(action: registerUser) {
            Text("Зарегистрироваться через Яндекс")
                .padding(10)
                .frame(maxWidth: .infinity)
                .cornerRadius(10)
                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG)
        }
        .buttonStyle(AuthButtonStyle())
    }
    
    private var policyCheckbox: some View {
        HStack {
            Image(systemName: checkRegistration ? "checkmark.square" : "squareshape")
                .font(.system(size: 30))
                .contentShape(Rectangle())
                .onTapGesture {
                    checkRegistration.toggle()
                }
            
            Text("Настоящим подтверждаю, что я ознакомлен(а) и согласен(а) с условиями политики конфиденциальности. Узнать больше.")
                .font(.system(size: 11))
                .onTapGesture {
                    if let url = URL(string: "http://empretradingsupport.tilda.ws") {
                        UIApplication.shared.open(url)
                    }
                }
        }
        .padding(.top, 15)
    }

    
    
    
    
    
    // Модели для ответа
    struct AuthResponse: Codable {
        let success: Bool
        let jwt: String
        let user: UserData?
        let expires_in: Int?
    }

    struct UserData: Codable {
        let id: String
        let login: String
        let email: String?
        let name: String?
    }
    
    
    
    
    
    
}

// Расширение для получения ViewController
extension View {
    func getCurrentViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return nil
        }
        return rootViewController
    }
}
