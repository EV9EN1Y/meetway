//
//  AllCountryScreenUserView.swift
//  IVAARO
//
//  Created by Evgeniy on 05.07.2025.
//

import Foundation
import SwiftUI


struct AllCountryScreenUserView: View {
    
    @State private var isPressedChangePhoto = false
    @State private var scrollOffset: CGFloat = 70
    
    @State private var text1 = ""
    @State private var text2 = ""
    let typeCard = "job"
    @State private var showCustomAlert = false
    
    @EnvironmentObject var viewModel: ViewModel // Берём существующую
    
    @State var tap22: Bool = false
    
    // -------------------------------------------
    let generator2 = UIImpactFeedbackGenerator(style: .medium)
    @State private var showSETCollorView2 = false
    @State private var cellDataLocal2 = [String]()
    
    @State private var isEditing2: Bool = false
    
    @State private var isHiddenCollorStack = true
    //---------------------------------------------
    @State private var tappedIndex: Int? = nil
    @State private var draggingItem2: GoalCell?
    
    @State  var  cellID: String
    @State var mainCell_value: Double = 0.2
    @State private var localOpacity: Double = 0.95
    
    @State var tapDeleteCountry: Bool = false
    @State private var text11 = ""
    @State private var text22 = ""
    @State private var text33 = ""
    @State private var text44 = ""
    
    // let columns = [GridItem(.fixed(200)), GridItem(.fixed(200))]
    let columns = [
        GridItem(.flexible(), spacing: 5), // Уменьшите spacing здесь
        GridItem(.flexible(), spacing: 5)
    ]
    
    @EnvironmentObject private var router: NavigationRouter
    
    var body: some View {
        Text("экран к удалению")
  /*      ZStack{
            
            VStack{
                
                /// ВЕРХ ПАНЕЛЬ АВАТАРА     ________________________________________________
                ZStack(alignment: .leading) {
                    // Color.pink.opacity(0.1)
                    
                    Image("avatar")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 160, height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                        .padding(.top, 0)
                        .padding(.leading, 10)
                    
                    // Иконка редактирования
                    Image(systemName: "rectangle.and.pencil.and.ellipsis.rtl")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                        .padding(8)
                        .background(isPressedChangePhoto ? Color.green.opacity(0.3) : Color.white.opacity(1))
                        .clipShape(Circle())
                        .foregroundColor(.gray)
                        .offset(x: 135, y: -90)
                        .scaleEffect(isPressedChangePhoto ? 0.97 : 1.0)
                        .animation(.easeInOut(duration: 0.05), value: isPressedChangePhoto)
                        .onTapGesture {
                            print("Нажал - изменить фото")
                        }
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in isPressedChangePhoto = true }
                                .onEnded { _ in isPressedChangePhoto = false }
                        )
                    
                    
                    Image(systemName: "square.and.arrow.up")
                        .resizable()
                        .frame(width: 25, height: 30)
                        .offset(x: 200, y: -90)
                    
                    ZStack{ // весь правый столбец
                        
                        Text(viewModel.userProfile.name )
                            .font(.system(size: 25, weight: .black))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -110)
                        
                        Text(viewModel.userProfile.profession )
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -75)
                        
                        Text(viewModel.userProfile.country )
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -50)
                        
                        ///--------------------------------------------------------
                        Text("Мест" /*нужно создать функц для вычисления*/ )
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, -20)
                        
                        Image(systemName:  "location.fill")
                            .foregroundStyle(.yellow)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, -20)
                        
                        Text("10" /*нужно создать функц для вычисления*/ )
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -20)
                        ///-------------------------------------------------------
                        
                        
                        
                        Text("Достижений"  )
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, 20)
                        
                        Image(systemName:  "trophy.fill")
                            .foregroundStyle(.yellow)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, 20)
                        
                        Text( viewModel.rezaltWinAll)
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 20)
                        
                        ///--------------------------------------------------------
                        
                        
                        Text("Целей"  )
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, 60)
                        
                        Image(systemName:  "scope")
                            .foregroundStyle(.yellow)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, 60)
                        
                        Text(viewModel.rezaltGoalAll)
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 60)
                        ///--------------------------------------------------------
                        
                        
                        Text("создан"  )
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 100)
                            .padding(.top, 100)
                        
                        Text(viewModel.userProfile.registrationDate )
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 100)
                        ///--------------------------------------------------------
                    }.offset(y: 0)
                }
                .frame(height: 200)
                
                
                /// НАВИГАЦ БАР ВЕРХ     ________________________________________________
                ZStack {
                    // Color.green.opacity(0.2)
                    Rectangle()
                        .cornerRadius(30)
                    //
                        .frame(width: UIScreen.main.bounds.width - 20)
                        .frame(height: 70)
                        .foregroundStyle(Color.gray.opacity(0.5))
                        .blur(radius: 3)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(.white.opacity(0.3), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    
                    
                    HStack(spacing: 0) { // Ряд кнопок
                        // Кнопка 1
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: false, size: 25, iconS: "bag") {
                                print("tap 1")
                                router.navigateTo(.FirstScreenUserView)
                            }
                            Text("Работа")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Кнопка 2
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: true, size: 25, iconS: "airplane.circle") {
                                print("tap 3")
                                router.navigateTo(.AllCountryScreen)
                            }
                            Text("Путещевствия")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Кнопка 3
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: false, size: 25, iconS: "paintpalette") {
                                print("tap 2")
                                router.navigateTo(.GoalScrin)
                            }
                            Text("Хобби")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Кнопка 4
                        VStack(spacing: 2) {
                            viewModel.fbtnutn(focuse: false, size: 25, iconS: "paperplane.circle") {
                                print("tap 4")
                                router.navigateTo(.Chats)
                            }
                            Text("Чат")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
                }  .frame(height: 80)
                
                    .padding(.top, -15)
                    .zIndex(2)
                
                Spacer()
                
                /// КАРТОЧКИ     ________________________________________________
                ZStack {
                    // Color.yellow.opacity(0.2)
                    //Text("здесь ячейки")
                    ScrollView(.vertical, showsIndicators: false) {
                        
                        Color.clear
                            .frame(height: 70)
                        
                        VStack(spacing: 10) {
                            Text("Стран посещено \(viewModel.userLocalesInfo.arrayLocateInfo.count)")
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top, 10)
                            //MARK: -------------------- fore each --------------------------------------------------------------------------------------
                            ForEach(viewModel.userLocalesInfo.arrayLocateInfo, id: \.id) { locat in
                                ZStack(alignment: .topLeading) {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.black.opacity(0.6)]),
                                                startPoint: .bottom,
                                                endPoint: .top
                                            )
                                        )
                                        .frame(width: UIScreen.main.bounds.width - 40, height: 150)
                                    
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(locat.country)
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(.white.opacity(0.9))
                                        
                                        Text(locat.comment1)
                                            .foregroundColor(.black)
                                    }
                                    .padding(.top, 20)
                                    .padding(.leading, 16)
                                }
                                .padding(.horizontal, 15)
                                //MARK: обработка нажатий ---------------------============----------
                                .onTapGesture {
                                    viewModel.idPlaseForRemove = locat.id
                                    //    viewModel.arrayLocalPoint(idLocal: locat.id) {
                                    viewModel.idPlase = locat.id
                                    router.navigateTo(.Plases)
                                    //  }
                                }
                                
//                                .onLongPressGesture(minimumDuration: 0.2) {
//                                    viewModel.idPlaseForRemove = locat.id
//                                    // print("tap on country = \(locat.id)")
//                                    tapDeleteCountry = true
//                                    
//                                }
//                                .alert("Удалить страну со всеми локациями внутри это страны?", isPresented: $tapDeleteCountry) {
//                                    Button("Отмена", role: .cancel) {}
//                                    Button("Удалить навсегда", role: .destructive) {
//                                        print("tap on country = \(locat.id)")
//                                        
//                                        viewModel.idPlaseForRemove = locat.id
//                                        viewModel.userLocalesInfo.arrayLocateInfo.removeAll { $0.id == locat.id }
//                                        viewModel.updateUserDataLocatesUser {
//                                            print("страна \(locat.country) удалена")
//                                            tapDeleteCountry = false
//                                        }
//                                    }
//                                    
//                                }
                            }
                        }
                        .padding(.bottom, 70) // Отступ для тап-бара
                    }
                    .padding(.horizontal)
                    
                    
                }
                .padding(.bottom, -80)
                .padding(.top, -80)
                
                
                Spacer()
                
                /// НИЖНИЙ ТАП БАР    ________________________________________________
                ZStack {
                    //                    Color.purple
                    
                    Rectangle()
                    
                        .cornerRadius(30)
                    //
                        .frame(width: UIScreen.main.bounds.width - 20)
                        .frame(height: 70)
                        .foregroundStyle(Color.gray.opacity(0.5))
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
                                viewModel.tapBar(size: 25, iconS: "person.fill", collorFront: .black, collorBack: .gray) {
                                    print("tap 1")
                                    viewModel.seett(uid: UserDefaults.standard.string(forKey: "myUIDprofile") ?? viewModel.myidProffile) {
                                        router.navigateTo(.FirstScrin)
                                    }
                                }
                                Text("я")
                                    .font(.system(size: 12))
                            }
                            .frame(maxWidth: .infinity) // Растягиваем на всю доступную ширину
                            .offset(y: -7)
                            
                            // 2. Чаты
                            VStack(alignment: .center) {
                                viewModel.tapBar(size: 25, iconS: "list.bullet.rectangle.fill", collorFront: .black, collorBack: .gray) {
                                    print("tap 2")
                                    router.navigateTo(.listAllMyChats)
                                }
                                Text("чаты")
                                    .font(.system(size: 12))
                            }
                            .frame(maxWidth: .infinity)
                            .offset(y: -7)
                            
                            // 3. Центральная кнопка  --------------------------------
                            VStack(alignment: .center) {
                                Button(action: {
                                    print("добавить ячейку")
                                    
                                    showCustomAlert = true
                                    
                                }) {
                                    Image(systemName: "plus.circle")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 60, height: 60)
                                        .foregroundStyle(.black)
                                        .background(.green.opacity(0.6))
                                        .cornerRadius(100)
                                }
                                .offset(y: -10)
                                Spacer()
                                
                            }
                            .frame(maxWidth: .infinity)
                            
                            // 4. Поиск
                            VStack(alignment: .center) {
                                viewModel.tapBar(size: 25, iconS: "magnifyingglass", collorFront: .black, collorBack: .gray) {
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
                                viewModel.tapBar(size: 25, iconS: "gearshape.fill", collorFront: .black, collorBack: .gray) {
                                    self.router.navigateTo(.SettingScreen)
                                }
                                Text("Настройки")
                                    .font(.system(size: 12))
                            }
                            .frame(maxWidth: .infinity)
                            .offset(y: -7)
                        }
                        .padding(.horizontal) //  отступы по бокам
                    }
                    
                    //настройка иконок внутри бара
                    .frame(width: UIScreen.main.bounds.width, height: 65)
                    .padding(.bottom, 0)
                    .padding(.top, -8)
                    
                }
                .frame(height: 80)
                .padding(.bottom, 0)
                .zIndex(1)
                
                //                Spacer()
            } .ignoresSafeArea()
                .padding(.top, 65)
            
            
            /// АЛЕРТ ДОБАВИТЬ СТРАНУ С ЛОКАЦИЕЙ   ________________________________
          /*  if showCustomAlert {
                ZStack{
                    
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.7))
                        .frame(width: UIScreen.main.bounds.width - 10, height: UIScreen.main.bounds.height - 10)
                        .ignoresSafeArea()
                        .cornerRadius(5)
                        .blur(radius: 50)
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
                            Text("Добавить новую страну и место")
                                .font(.headline)
                            
                            TextField("Страна", text: $text11)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            TextField("Комментарий к стране", text: $text22)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            TextField("Место / город", text: $text33)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            TextField("Комментарий к месту", text: $text44)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            HStack(spacing: 20) {
                                Button("Отмена") {
                                    showCustomAlert = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(10)
                                
                                Button("Сохранить") {
                                    
                                    ///add coutnry
                                    viewModel.userLocalesInfo.arrayLocateInfo.append(.init(
                                        country: text11,
                                        comment1: text22,
                                        place: [place(place: text33,
                                                      comment2: text44,
                                                      url1: "",
                                                      url2: "",
                                                      url3: "")],
                                        
                                        id: UUID().uuidString))
                                    
                                    ///save country in forebase
                                    
                                    viewModel.updateUserDataLocatesUser { showCustomAlert = false } // обновил внутренние данные / вышел
                                    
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
                
                
                
            } */
            
        }   .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .ignoresSafeArea()
     */
        
        
    }
}

