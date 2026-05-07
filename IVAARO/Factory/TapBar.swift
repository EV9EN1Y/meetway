//
//  TapBar.swift
//  AAIVA
//
//  Created by Евгений Черников on 21.03.2025.
//

import Foundation
import SwiftUI

struct TapBar: View {
    
 //  let typeCard: String
    
    @EnvironmentObject private var router: NavigationRouter
    @EnvironmentObject var viewModel: ViewModel
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.black.opacity(0.3), Color.gray], startPoint: .bottom, endPoint: .top)
                .edgesIgnoringSafeArea(.all)
            VStack{
                HStack {
                    Spacer()
                    VStack { viewModel.tapBar(sizeFrame: 30, size: 25, iconS: "person.fill", collorFront: .black, collorBack: .gray) {
                        print("tap 1")
                       
                        viewModel.seett(yandex_id: viewModel.arIDusers[0]) {
                            
                            router.navigateTo(.FirstScrin)
                        }
                    } }
                    Spacer()
                    
                    VStack { viewModel.tapBar(sizeFrame: 30, size: 25, iconS: "list.bullet.rectangle.fill", collorFront: .black, collorBack: .gray) {
                        print("tap 2")
                        router.navigateTo(.listAllMyChats)
                    }
                    }
                    Spacer()
                    
                    VStack { viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "magnifyingglass", collorFront: .black, collorBack: .gray) { print("tap 3") }}
                    Spacer()
                    
                    VStack { viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "gearshape.fill", collorFront: .black, collorBack: .gray) {
                        self.router.navigateTo(.SettingScreen)
                    } }
                    Spacer()
                }
                HStack{
                    Text("я").position(CGPoint(x: 70, y: 5)).font(.system(size: 12))
                    Text("чаты").position(CGPoint(x: 56, y: 5)).font(.system(size: 12))
                    Text("поиск").position(CGPoint(x: 41, y: 5)).font(.system(size: 12))
                    Text("Настройки").position(CGPoint(x: 25, y: 5)).font(.system(size: 12))
                }
            }
        }
        .frame(width: UIScreen.main.bounds.width, height: 35)
        .padding(.bottom, 0)
        .padding(.top, -8)
    }
}







/// С КНОПКОЙ ПО ЦЕНТРУ для job

struct TapBar2: View {
    
   // @State private var keyboardHeight: CGFloat = 0
    @EnvironmentObject private var router: NavigationRouter
    @EnvironmentObject var viewModel: ViewModel
    
     let typeCard: String
    
    @State private var showCustomAlert = false
    @State private var text1 = ""
    @State private var text2 = ""
    
    var body: some View {
        ZStack{
   
              //  Color.yellow.opacity(0.6)
                
                Rectangle()
             
                    .cornerRadius(30)
                //
                    .frame(width: UIScreen.main.bounds.width - 20)
                    .frame(height: 70)
                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barFont)
                    .blur(radius: 3)
                
                    .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .stroke(.white.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                
                
                
                VStack {
                    HStack(alignment: .center, spacing: 0) { // Убрали spacing между элементами
                        // 1. Профиль
                        VStack(alignment: .center) {
                            viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "person.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                print("tap 1")
                                router.navigateTo(.FirstScrin)
                            }
                            Text("я")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity) // Растягиваем на всю доступную ширину
                        .offset(y: -7)
                        
                        // 2. Чаты
                        VStack(alignment: .center) {
                            viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "list.bullet.rectangle.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                print("tap 2")
                                router.navigateTo(.listAllMyChats)
                            }
                            Text("чаты")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        .offset(y: -7)
                        
                        // 3. Центральная кнопка
                        VStack(alignment: .center) {
                            Button(action: {
                                print("добавить ячейку")
                                
                                showCustomAlert = true
                                
                            }) {
                                Image(systemName: "plus.circle")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG)
                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
                                    .cornerRadius(100)
                            }
                            .offset(y: -10)
                            Spacer()
                            
                        }
                        .frame(maxWidth: .infinity)
                        
                        // 4. Поиск
                        VStack(alignment: .center) {
                            viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "magnifyingglass", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                print("tap 3")
                                router.navigateTo(.SearchScreen)
                            }
                            Text("поиск")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        .offset(y: -7)
                        
                        // 5. Настройки
                        VStack(alignment: .center) {
                            viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "gearshape.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                self.router.navigateTo(.SettingScreen)
                            }
                            Text("Настройки")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        .offset(y: -7)
                    }
                    .padding(.horizontal) // Добавляем отступы по бокам
                }
                
                
            
            .frame(width: UIScreen.main.bounds.width, height: 65) // ?
            .padding(.bottom, 0)
            .padding(.top, -8)
            
            
        
            ///  экран алерта создания ячейки

            if showCustomAlert {
                ZStack{
                  //  Color.cyan.opacity(0.8)
                    
                        Rectangle()
                            .fill(Color.black.opacity(1))
                            .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
                            .ignoresSafeArea()
                            .cornerRadius(5)
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    showCustomAlert = false
                                }
                            }

                        ScrollView(.vertical) {
                            Color.clear
                                .frame(height: 370)

                            VStack(spacing: 20) {
                          //      Color.orange.opacity(0.6)
                                Text("Добавить навык")
                                    .font(.headline)

                                TextField("Название", text: $text1)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .padding(.horizontal)

                                TextField("Описание", text: $text2)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .padding(.horizontal)

                                HStack(spacing: 20) {
                                    Button("Отмена") {
                                        showCustomAlert = false
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(10)

                                    Button("Сохранить") {

                                        viewModel.addCard(title: text1, description: text2, type: typeCard)

                                        //                                viewModel.getUserData(keySearch: ["", "жека", "турция", "пилот", ""])

                                        showCustomAlert = false

                                        viewModel.updateCellAllInfo(completion: { }) // сохранил изменения на fb
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                                }
                                .padding(.horizontal)
                            }
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(15)
                            .shadow(radius: 10)
                            .frame(width: 340)


                        }
                        .padding(.top, 0)
                       
                    
                }//.offset(y: -UIScreen.main.bounds.height / 1.8 )
            
               
                
            }
        }
//        .overlay(
//            Group {
             
        /*})*/
        
    }
    
}







/// С КНОПКОЙ ПО ЦЕНТРУ для LocateCountry
//
//struct TapBarLocateCountry: View {
//    @EnvironmentObject private var router: NavigationRouter
//    @State private var showCustomAlert = false
//    
//    var body: some View {
//        
//        VStack(spacing: 0) {
//
//            HStack(alignment: .center, spacing: 0) {
//                // 1. Главная
//                tabBarButton(icon: "person.fill", label: "Главная") {
//                    router.navigateTo(.FirstScrin)
//                }
//                
//                // 2. Чаты
//                tabBarButton(icon: "list.bullet.rectangle.fill", label: "Чаты") {
//                    router.navigateTo(.listAllMyChats)
//                }
//                
//                // 3. Центральная кнопка
//                Button(action: {
//                    showCustomAlert = true
//                }) {
//                    Image(systemName: "plus.circle")
//                        .resizable()
//                        .frame(width: 50, height: 50)
//                        .foregroundColor(.white)
//                        .background(Circle().fill(Color.green))
//                        .offset(y: -20)
//                }
//                .frame(width: 60)
//                
//                // 4. Поиск
//                tabBarButton(icon: "magnifyingglass", label: "Поиск") {
//                    router.navigateTo(.SearchScreen)
//                }
//                
//                // 5. Настройки
//                tabBarButton(icon: "gearshape.fill", label: "Настройки") {
//                    router.navigateTo(.SettingScreen)
//                }
//            }
//            .padding(.horizontal, 5)
//            .frame(height: 50)
//            .background(Color.gray.opacity(0.3))
//            
//            Spacer().frame(height: 20) // Отступ для безопасной зоны
//        }
//        .frame(height: 70)
//        .sheet(isPresented: $showCustomAlert) {
//            AddLocationAlertView(isPresented: $showCustomAlert)
//        }
//    }
//    
//    private func tabBarButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
//        Button(action: action) {
//            VStack(spacing: 4) {
//                Image(systemName: icon)
//                    .font(.system(size: 20))
//                Text(label)
//                    .font(.system(size: 10))
//            }
//            .frame(maxWidth: .infinity)
//        }
//    }
//}
//
//struct AddLocationAlertView: View {
//    
//    @EnvironmentObject var viewModel: ViewModel
//    
//    @Binding var isPresented: Bool
//    @State private var text1 = ""
//    @State private var text2 = ""
//    @State private var text3 = ""
//    @State private var text4 = ""
//    
//    var body: some View {
//    
//        VStack(spacing: 20) {
//            
//            Text("Добавить место")
//                .font(.headline)
//            
//            TextField("Страна", text: $text1)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//            
//            TextField("Комментарий к стране", text: $text2)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//            
//            TextField("Место / город", text: $text3)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//            
//            TextField("Комментарий к месту", text: $text4)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//            
//            HStack(spacing: 20) {
//                Button("Отмена") {
//                    isPresented = false
//                }
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(Color.gray.opacity(0.2))
//                .cornerRadius(10)
//                
//                Button("Сохранить") {
//                  
//                    ///add coutnry
//                    viewModel.userLocalesInfo.arrayLocateInfo.append(.init(
//                        country: text1,
//                        comment1: text2,
//                        place: [place(place: text3,
//                                      comment2: text4,
//                                      url1: "",
//                                      url2: "",
//                                      url3: "")],
//                        
//                        id: UUID().uuidString))
//                    
//                    ///save country in forebase
//                    
//                    viewModel.updateUserDataLocatesUser { isPresented = false }
//                    
//                   
//                }
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(Color.blue)
//                .foregroundColor(.white)
//                .cornerRadius(10)
//            }
//        }
//        .padding()
//        .background(Color.white)
//        .cornerRadius(15)
//        .padding(.horizontal, 20)
//        .presentationDetents([.height(300)])
//    }
//}
//
//
//
//struct AddLocationAlertViewForPlases: View {
//    
//    @EnvironmentObject var viewModel: ViewModel
//    
//    @Binding var isPresented: Bool
//    @State private var text1 = ""
//    @State private var text2 = ""
//    @State private var text3 = ""
//    @State private var text4 = ""
//    
//    
//    
//    var body: some View {
//    
//        VStack(spacing: 20) {
//            Text("Добавить место / город")
//                .font(.headline)
//            
//            TextField("Место", text: $text1)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//            
//            TextField("Комментарий к месту", text: $text2)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
////            
////            TextField("Место / город", text: $text3)
////                .textFieldStyle(RoundedBorderTextFieldStyle())
////            
////            TextField("Комментарий к месту", text: $text4)
////                .textFieldStyle(RoundedBorderTextFieldStyle())
//            
//            HStack(spacing: 20) {
//                Button("Отмена") {
//                    isPresented = false
//                }
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(Color.gray.opacity(0.2))
//                .cornerRadius(10)
//                
//                Button("Сохранить") {
//                   
//                    ///add coutnry
//                    
//                    viewModel.addPlaseInArrayAllLocates(id: viewModel.idPlase,
//                                                        namePlace: text1,
//                                                        commentPlace: text2,
//                                                        url1: "",
//                                                        url2: "",
//                                                        url3: "")
//                    
//                    viewModel.updateUserDataLocatesUser {
//                        
//                    }
//                    
//
//                    isPresented = false
//                   
//                }
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(Color.blue)
//                .foregroundColor(.white)
//                .cornerRadius(10)
//            }
//        }
//        .padding()
//        .background(Color.white)
//        .cornerRadius(15)
//        .padding(.horizontal, 20)
//        .presentationDetents([.height(340)])
//    }
//}
//
//
//
//
