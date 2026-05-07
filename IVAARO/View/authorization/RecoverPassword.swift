import SwiftUI
import FirebaseAuth

struct RecoverPassword: View {
    @EnvironmentObject var viewModel: ViewModel // Берём
    
    @State  var email: String = ""
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
  //  @State private var navigateToEnterAccount: Bool = false
    @FocusState private var EmailFocused: Bool
    
    let fireMan = FireBaseManager()
    @EnvironmentObject private var router: NavigationRouter
    
    
    var body: some View {
        ZStack {
            Color.white
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            
            VStack {
                Text("UJOIN")
                    .padding(.bottom, 300)
                    .font(.system(size: 24))
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                
                Text("Восстановление пароля")
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                
                TextField("Email", text: $viewModel.mailRegistration)
                    .padding(10)
                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                    .cornerRadius(10)
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .focused($EmailFocused)
//                    .onChange(of: viewModel.mailRegistration) {
//                        viewModel.mailRegistration = viewModel.mailRegistration.replacingOccurrences(of: " ", with: "")
//                        }
                    .onChange(of: viewModel.mailRegistration) { newValue in
                        viewModel.mailRegistration = newValue.replacingOccurrences(of: " ", with: "")
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 11)
                            .stroke(EmailFocused ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 2)
                    )
                    .animation(.easeInOut(duration: 0.2), value: EmailFocused)
                
                Button(action: {
                    // Восстановить пароль
                    fireMan.resetPassword(email: viewModel.mailRegistration) { success in
                        if success {
                            alertMessage = "Инструкция по восстановлению пароля отправлена на \(email)."
                            showAlert = true
                        } else {
                            alertMessage = "Неправильно указан формат электронной почты"
                            showAlert = true
                        }
                    }
                    
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }) {
                    Text("Отправить запрос")
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .cornerRadius(10)
                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigForeG)
                        
                }
                //.buttonStyle(AuthButtonStyle())
            }
            .padding(20)
            .padding(.top, -150)
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Уведомление"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK")) {
                        if alertMessage.contains("отправлена") {
                            // Переход на экран входа после успешной отправки
                            router.navigateTo(.EnterAccount(email: email, password: ""))
                        //    navigateToEnterAccount = true
                        }
                    }
                )
            }
          //  .background(
//                NavigationLink(destination: EnterAccount(email: email, password: ""), isActive: $navigateToEnterAccount) {
//                    EmptyView()
//                }
            //)
        }
       // .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        
    
        
//        .toolbar {
//                   ToolbarItem(placement: .navigationBarLeading) {
//                       Button(action: {
//                           router.navigateBack()
//                       }) {
//                           HStack(spacing: 4) {
//                               Image(systemName: "chevron.left")
//                                   .font(.system(size: 17, weight: .semibold))
//                               Text("Назад")
//                                   .font(.system(size: 17))
//                           }
//                           .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen)
//                       }
//                   }
//               }
        
        .toolbar(id: "main") {
            ToolbarItem(id: "back", placement: .navigationBarLeading) {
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

    }
}
