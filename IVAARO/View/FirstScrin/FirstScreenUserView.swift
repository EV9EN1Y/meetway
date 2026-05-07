//
//  FirstScreenUserView.swift
//  IVAARO
//
//  Created by Евгений Черников on 20.05.2025.
//

import Foundation
import PhotosUI

import SwiftUI

struct FirstScreenUserView: View {
    @State private var isPressedChangePhoto = false
@State private var scrollOffset: CGFloat = 70

@State private var text1 = ""
@State private var text2 = ""
@State private var textStatusUser = ""



@State private var typeScill = "навык"
@State var typeCard = "job"
@State private var showCustomAlert = false

@State private var showNewMess = false

    @EnvironmentObject var viewModel: ViewModel // Берём существующую

    @State var tap22: Bool = false

    // ------------------------------
    let generator2 = UIImpactFeedbackGenerator(style: .medium)
    @State private var showSETCollorView2 = false
    @State private var cellDataLocal2 = [String]()

    @State private var isEditing2: Bool = false

    @State private var isHiddenCollorStack = true
    //--------------------------------
    @State private var tappedIndex: Int? = nil
    @State private var draggingItem2: GoalCell?

    @State  var  cellID: String
    @State var mainCell_value: Double = 0.2
    @State private var localOpacity: Double = 0.95

   
let columns = [
    GridItem(.flexible(), spacing: 5), // Уменьшите spacing здесь
    GridItem(.flexible(), spacing: 5)
]

    @EnvironmentObject private var router: NavigationRouter
@State private var showAlert = false

let storage = ObjectStorageYandex()

@State private var avatarImage: UIImage? = nil

//----------
@State private var isPhotoPickerPresented = false
@State private var selectedPhoto: PhotosPickerItem?
@State private var isFullscreenPresented = false
//----------
@State private var textChangeDescrip = ""
@State private var textChangeTitle = ""
@State private var changeFocusJob:  Bool = true
@State private var changeFocusHobbi:  Bool = false
@State private var showCardOfPlase = true

@State private var showError = false

///--- новое для карточки стран
@State private var textNew11 = ""
@State private var textNew22 = ""
@State private var textNew33 = ""
@State private var textNew44 = ""
@State private var idLocate = ""
@State private var text11 = ""
@State private var text22 = ""
@State private var text33 = ""
@State private var text44 = ""
@State private var showAlertReadactCounry = false
@State var tapDeleteCountry: Bool = false
@State private var photoImage: UIImage? = nil
// @State private var avatarImage: UIImage? = nil
@State var showCountry: Bool = false
@State private var showCustomAlertCountry = false
    
    @State var showChat: Bool = false

    @State private var showInfoUser = false
    
    @State private var alertShowInfo = false
    
    
    @State private var  postTextMess = ""
    @State private var  idUserBADviolator = ""
    @State  private var  userGOOGpersonSender = ""
    @State private var  idDocument = ""
    @State  private var  typeDocument = ""
    @State  private var  collection = ""
    @State  private var  text = ""
    @State  private var  textComment = ""
    
    @State private var alertShowComplaint: Bool = false
  
    @State private var calculatedHeight: CGFloat = 40
    @State private var sendShowComplaint = false
    @State private var textCamplaint = ""
    @FocusState private var textCamplaintFocus: Bool
    @State private var countDayAgoRegistr = 0
    @State var result: [Any] = [0, "дней"]
    

var body: some View {
    
    ZStack{
        
        VStack{
          
            /// ВЕРХ ПАНЕЛЬ АВАТАРА
            ZStack(alignment: .leading) {
                // Color.pink.opacity(0.1)
                
                ZStack{
                    
                    // фотография - загрузка
                    ZStack {
                        if let image = avatarImage {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: UIScreen.main.bounds.width / 2 - 30, height: 205)
                                .clipShape(RoundedRectangle(cornerRadius: 24))
                            
                                .contentShape(RoundedRectangle(cornerRadius: 24)) // новое
                            
                                .padding(.leading, 10)
                                .onTapGesture {
                                    isFullscreenPresented = true
                                }
                                .fullScreenCover(isPresented: $isFullscreenPresented) {
                                    FullscreenImageView(image: image, isPresented: $isFullscreenPresented)
                                }
                            
                        } else {
                            HStack(alignment: .center){
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .gray))
                                    .scaleEffect(2.5)
                                    .padding()
                            }
                            .frame(width: UIScreen.main.bounds.width / 2 - 30, height: 205)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            
                            .padding(.leading, 10)
                            .foregroundColor(.gray.opacity(0.3))
                            
                            .onAppear {
                                //                                               print("------------------------проверка наличия данных\(viewModel.userProfile.avatar)")
                                //
                                //MARK: ВЫГРУЗКА ИЗ ОБЛАКА по URL (который приходит из uploadImage = rezalt )
                                storage.downloadImage(photoUUID: viewModel.userProfileAlien.avatar, userId: viewModel.AlienidProffile) { result in
                                    DispatchQueue.main.async {
                                        switch result {
                                        case .success(let image):
                                            self.avatarImage = image
                                            self.viewModel.AlienAvatarImage = image
                                        case .failure(let error):
                                            print("Ошибка загрузки фото аватара: ")
                                            
                                        }
                                    }
                                }
                            }
                        }
                        
                      
                        
                    } .padding(.top, -40)
                    
                  
                    
                    
                }
                
                
                ZStack{ // весь правый столбец
                    
                    VStack(alignment: .trailing){
                        
                        Text(viewModel.userProfileAlien.nickName) // уникальный ник
                            .font(.system(size: 23, weight: .black))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -90)
                            .lineLimit(1)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.trailing)
                            .onTapGesture {
                                print("нажал на ник") // скопировать  его в буфер
                            }
                        
                        
                        Text(viewModel.userProfileAlien.profession)
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -70)
                            .lineLimit(1)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.trailing)
                        
                        Text(viewModel.userProfileAlien.country)
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -55)
                        
                        
                        
                        
                        
                    }.frame(width: UIScreen.main.bounds.width / 2 + 0)
                        .padding(.trailing, -213)
                        .padding(.top, -35)
                    
                    // цели места достижения статус
                    ZStack{
                        ///--------------------------------------------------------
                        Text("Мест")
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, -30)
                        
                        Image(systemName:  "location.fill")
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).winIconTop)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, -30)
                        
                        Text("\(viewModel.allCountPlace(idWhose: viewModel.AlienidProffile))"  )
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -30)
                        ///-------------------------------------------------------
                        
                        
                        
                        Text("Достижений"  )
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, 10)
                        
                        Image(systemName:  "trophy.fill")
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).winIconTop)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, 10)
                        
                        Text( viewModel.rezaltWinAllAlien)
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 10)
                        
                        ///--------------------------------------------------------
                        
                        
                        Text("Целей"  )
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, 60)
                        
                        Image(systemName:  "scope")
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).goalconTop)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, 60)
                        
                        Text(viewModel.rezaltGoalAllAlien)
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 60)
                        
                        
                        ///--------------------------------------------------------
                        
                        Text("Оценка")
                            .font(.system(size: 16, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 80)
                            .padding(.top, 110)
                        
                        Image(systemName:  "star.fill")
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).goalconTop)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 50)
                            .padding(.top, 110)
                        
                        Text(viewModel.userProfileAlien.rating)
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 110)
                        
                        ///--------------------------------------------------------
                    }.padding(.top, -30)
                    
                    
                    /// имя и статус
                    HStack(){
                        
                        Spacer()
                        
                        Text(viewModel.userProfileAlien.statusUser)
                            .frame(maxWidth: .infinity, alignment: .trailing) // ?
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).winIconTop)
                            .cornerRadius(10)
                            .onAppear {
                                self.textStatusUser = viewModel.userProfileAlien.statusUser
                            }
                    }
                    
                    
                    .padding(.trailing, 20)
                    .padding(.top, 135)
                    
                    
                    ///--------------------------------------------------------
                }.offset(y: 0)
                
                /// кнопка chevron - > >> > >>> показать инфу о пользователе
                
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 28))
                            .foregroundStyle(.black.opacity(1))
                            .padding(20)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                print("показать информацию")
                                showInfoUser.toggle()
                            }
                            .zIndex(100)
                        Spacer()
                    }
                }
                .offset(y: -30)
                .offset(x: 15)
                
                /// кнопка назад на аватарке
                HStack {
                    VStack {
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
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.5))
                        )
                        Spacer()
                    }
                    Spacer()
                }
                .offset(y: -20)
                .offset(x: 15)
                
            }
            
            .frame(height: 200)
 
//            //MARK: панель рейтинга и жалоб пользователя
            if showInfoUser {
                ZStack{
                    
                    VStack {
                    
                        Divider()
                    
                        HStack{
                            
                            // иконки слева
                            VStack(alignment: .leading){
                                Image(systemName: "hourglass.start")
                                    .foregroundStyle(.black.opacity(0.9))
                                
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(.red.opacity(0.75))
                               
                                Image(systemName: "questionmark.square")
                                    .foregroundStyle(.black.opacity(0.9))
                            }
                            
                            // тексты
                            VStack(alignment: .leading){
                                Text("Профиль существует: \(result[0]) \(result[1])").font(.system(size: 14, weight: .regular))
                                    .offset(y: -5)
                                
                                Text("Жалоб на профиль: \(viewModel.userProfileAlien.countComplaint)").font(.system(size: 14, weight: .regular))
                               
                                Text("Активность: \(viewModel.userProfileAlien.countActions)").font(.system(size: 14, weight: .regular))
                                    .offset(y: 5)
                            }
                            .onTapGesture {
                                print("алерт с пояснением")
                                alertShowInfo = true
                            }
                            
                            Spacer()
                            
                            // правая часть
                            VStack(alignment: .trailing){
                                Image(systemName: "person.crop.circle.badge.exclamationmark")
                                    .foregroundStyle(.red.opacity(0.75))
                                    .offset(x: -13)
                                Text("жалоба").font(.system(size: 14, weight: .regular))
                                   
                            }
                            .onTapGesture {
                                print("отправить жалобу на юзера")
                                
                                //данные для сообщения модератору
                                self.postTextMess = "post.titlePost"
                                self.idUserBADviolator = viewModel.AlienidProffile
                                self.userGOOGpersonSender = viewModel.myidProffile
                                self.idDocument = viewModel.AlienidProffile
                                self.typeDocument = "профиль пользователя"
                                self.collection = "users"
                                self.text = ""
                                self.textComment = ""
                                
                                
                                sendShowComplaint = true
                               
                            }
                            .onAppear(){
                                self.result = viewModel.countDaysSinceRegistration(
                                    dataRegistration: viewModel.userProfileAlien.registrationDate
                                )
                            }
                            
                            
                        }
                    }
                    .alert("Инфо", isPresented: $alertShowInfo) {
                        Button("OK", role: .cancel) {}
                    } message: {
                        Text("""
                        • «Количество жалоб» - общее число жалоб на профиль и контент пользователя\n
                        • «Активность» - создание контента и общение с пользователями\n
                        • «Оценка» - как оценивают пользователя другие пользователи\n
                        • «Профиль существует» - время с момента создания профиля\n
                        """)
                        .multilineTextAlignment(.leading)
                    }
                    
                    
                }
                //.animation(.easeInOut, value: 1)
                .offset(y: -20)
                .frame(height: 70)
                .padding(.horizontal, 20)
                .animation(.easeInOut(duration: 2), value: showInfoUser) // не работает!
            }
            
            
            /// НАВИГАЦ БАР ВЕРХ
            ZStack {
                // Color.green.opacity(0.2)
                Rectangle()
                    .cornerRadius(24)
//
                    .frame(width: UIScreen.main.bounds.width - 20)
                    .frame(height: 70)
                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barFont)
               //     .blur(radius: 0.5)
                    .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke((viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).btnBigEmptyBorder), lineWidth: 1)
                    )
                       // .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
           
                
                HStack(spacing: 0) { // Ряд кнопок
                    /// Кнопка 1
                    VStack(spacing: 4) {
                        viewModel.fbtnutn(focuse: self.changeFocusJob, size: 25, iconS: "laptopcomputer", idWhose:  viewModel.AlienidProffile) { // bag
                            print("tap 1")
                            self.typeCard =  "job"        // переход на профес навыки
              //              self.typeScill = "профессиональный навык"
                            self.changeFocusJob = true
                            self.changeFocusHobbi = false
                            showCardOfPlase = true
                            showCountry = false
                            showChat = false
                        }
                        Text("Профессии")
                            .font(.system(size: 12))
                    }
                    .frame(maxWidth: .infinity)
                    
                    /// Кнопка 2
                    VStack(spacing: 4) {
                        viewModel.fbtnutn(focuse: showCountry, size: 25, iconS: "airplane.circle", idWhose:  viewModel.AlienidProffile) {
                            print("tap 3")
                            self.changeFocusJob = false
                            self.showCountry = true          // переход на экран мест
                            showCardOfPlase = false
                            self.changeFocusHobbi = false
                            showChat = false
                        }
                        Text("Путешествия")
                            .font(.system(size: 12))
                    }
                    .frame(maxWidth: .infinity)
                    
                    /// Кнопка 3
                    VStack(spacing: 4) {
                        viewModel.fbtnutn(focuse: self.changeFocusHobbi, size: 25, iconS: "paintpalette", idWhose:  viewModel.AlienidProffile) {
                            print("tap 2")
                //            self.typeScill = "хобби или навык"
                            self.typeCard =  "hobbi"        //переход на карточки хобби
                            self.changeFocusJob = false
                            self.changeFocusHobbi = true
                            showCardOfPlase = true
                            showCountry = false
                            showChat = false
                          //  router.navigateTo(.GoalScrin)
                        }
                        Text("Хобби")
                            .font(.system(size: 12))
                    }
                    .frame(maxWidth: .infinity)
                    
                    
//                    /// Кнопка 4
//                    VStack(spacing: 4) {
//                        viewModel.fbtnutn(focuse: self.showChat, size: 25, iconS: "paperplane.circle", idWhose:  viewModel.AlienidProffile) {
//                            print("ПЕРЕХОД В ЧАТ С ПОЛЬЗОВАТЕЛЕМ")
//                            showChat = true
//                            self.changeFocusJob = false
//                            self.changeFocusHobbi = false
//                            self.showCountry = false
//
//                            
//                            // 2. Загрузка данных
////                            viewModel.loadLastMessageTimestamps()
////                            if !viewModel.myidProffile.isEmpty {
////                                viewModel.loadUserChats()
////                            }
////                            
//                            viewModel.idUserhats = viewModel.AlienidProffile /// новая правка это
//                            
//                            print("🚨🚨🚨🚨🚨🚨🚨🚨=======то что я нажимаю 1 ===\(viewModel.AlienidProffile)===")
//                            print("🚨🚨🚨🚨🚨🚨🚨🚨=======то что я нажимаю 2 ===\(viewModel.idUserhats)===")
//                            
//                            print("🍄‍🟫🍄‍🟫🍄‍🟫🍄‍🟫🍄‍🟫🍄‍🟫\(viewModel.chats)") // lrHTpZ1U9Yb8UZ29fMsII5APEcy2 - это павильный id юзера на которого нажимаю
//                            
//                            viewModel.loadUserInfoForChat(userId: viewModel.AlienidProffile) {
//                                
//                                    router.navigateTo(.Chats)
//                                }
//                            //MARK: НАСТРОИТЬ ЗАГРУЗКУ СООБЩЕНИЙ ЭТОГО ПОЛЬЗОВАТЕЛЯ И ПЕРЕХОД В ЧАТ С НИМ
//                          //  router.navigateTo(.Chats)
//                        }
//                        
//                        Text("чат")
//                            .font(.system(size: 12))
//                    }
                    /// Кнопка 4
                    VStack(spacing: 4) {
                        viewModel.fbtnutn(focuse: self.showChat, size: 25, iconS: "paperplane.circle", idWhose: viewModel.AlienidProffile) {
                            print("ПЕРЕХОД В ЧАТ С ПОЛЬЗОВАТЕЛЕМ")
                            showChat = true
                            self.changeFocusJob = false
                            self.changeFocusHobbi = false
                            self.showCountry = false

                            // Устанавливаем ID собеседника
                            viewModel.idUserhats = viewModel.AlienidProffile
                            
                            print("🚨 ID собеседника: \(viewModel.AlienidProffile)")
                            print("🚨 ID чата будет: \(viewModel.idUserhats)")
                            
                            print("🚨🚨🚨🚨🚨🚨🚨🚨=======то что я нажимаю 1 ===\(viewModel.AlienidProffile)===")
                            print("🚨🚨🚨🚨🚨🚨🚨🚨=======то что я нажимаю 2 ===\(viewModel.idUserhats)===")

                            // 1. Сначала загружаем информацию о пользователе
                            viewModel.loadUserInfoForChat(userId: viewModel.AlienidProffile) {
                                // 2. После загрузки информации переходим в чат
                                // Чат автоматически создастся при отправке первого сообщения
                                router.navigateTo(.Chats)
                            }
                        }
                        
                        Text("чат")
                            .font(.system(size: 12))
                    }
                    .frame(maxWidth: .infinity)
                    
                    .frame(maxWidth: .infinity)
                    
                }
                .animation(.easeInOut, value: 1)
                
                
            }  .frame(height: 80)
            
                .padding(.top, -25)
                .zIndex(2)
            
               
            Spacer()

            /// КАРТОЧКИ
            //MARK: карточки навыков
            if showCardOfPlase == true {
                
                ZStack {
                    // Color.yellow.opacity(0.2)
                    //Text("здесь ячейки")
                    ScrollView {
                        
                        Color.clear
                            .frame(height: 70)
                        
                        LazyVGrid(columns: columns, spacing: 5) {
                            ForEach(viewModel.cellAllInfoAlien.indices, id: \.self) { i in
                                
                                let mainCell = viewModel.cellAllInfoAlien[i].first?.first ?? GoalCell(
                                    title: "Default job",
                                    description: "",
                                    progress: "",
                                    color: "",
                                    opacity: "",
                                    url: "",
                                    url2: "",
                                    imd: UUID().uuidString,
                                    numbWin: 0,
                                    numbGoal: 0,
                                    identType: ""
                                )
                                
                                if mainCell.identType == typeCard/*"job"*/ { // только карточки работы
                                    
                                    ZStack {
                                        // Основной контент (текст)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(mainCell.title)
                                                .padding(.top, 10)
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobForeTopG)
                                                .lineLimit(3)
                                            
                                            Text(mainCell.description)
                                                .font(.system(size: 15, weight: .bold))
                                                .lineLimit(5)
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobForeDownG)
                                        }
                                        .padding(.horizontal, 6)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                        
                                        // Трофей в правом нижнем углу
                                        ZStack{
                                            VStack {
                                                Spacer()
                                                HStack {
                                                    Spacer()
                                                    /// достижения
                                                    ZStack {
                                                        Image(systemName: "trophy.fill")
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(height: 25)
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobWin)
                                                        
                                                        RoundedRectangle(cornerRadius: 100)
                                                            .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobIconBackG)
                                                            .frame(width: 20, height: 20)
                                                            .offset(x: 6, y: 6) // Смещаем кружок вниз и вправо
                                                        
                                                        // Rank number
                                                        Text("\(mainCell.numbWin)")
                                                            .font(.system(size: 10, weight: .medium))
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobIconText)
                                                            .offset(x: 6, y: 6) // То же смещение для текста
                                                    }
                                                    .offset(x: -15, y: -10)
                                                    
                                                    /// цели
                                                    ZStack {
                                                        Image(systemName: "scope")
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(height: 27)
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobScope)
                                                        
                                                        RoundedRectangle(cornerRadius: 100)
                                                            .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobIconBackG)
                                                            .frame(width: 20, height: 20)
                                                            .offset(x: 6, y: 6) // Смещаем кружок вниз и вправо
                                                        
                                                        // Rank number
                                                        Text("\(mainCell.numbGoal)")
                                                            .font(.system(size: 15, weight: .medium))
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobIconText)
                                                            .offset(x: 6, y: 6) // То же смещение для текста
                                                    }
                                                    .offset(x: -10, y: -10)
                                                }
                                            }
                                            
                                            ///от сюда
//                                            HStack{
//                                                
//                                                Image(systemName: "gearshape.fill")
//                                                    .resizable()
//                                                    .scaledToFit()
//                                                    .frame(height: 22)
//                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobScope)
//                                                    .offset(x: 5, y: 5)
//                                                // .frame(width: 30, height: 20)
//                                                //MARK: КАСАНИЕ НАСТРОЙКИ ЯЧЕЙКИ
//                                                    .onTapGesture {
//                                                        tap22 = true
//                                                        print(" открываю настройки карточки: \(mainCell.title) =id= \(mainCell.imd)") // English leval C2 =id= 9CA62A0D-4FBD-4BB4-9887-854812DAF0C7
//                                                        cellDataLocal2 = [mainCell.title, mainCell.imd, mainCell.description]
//                                                        
//                                                        mainCell_value = Double(mainCell.opacity) ?? 0.2
//                                                        //  print("=========    значение для слайдера показать = \(mainCell_value)") // =========    значение для слайдера показать = 0.9
//                                                        cellID = mainCell.imd
//                                                        withAnimation(.easeInOut(duration: 0.3)) {
//                                                            showSETCollorView2.toggle()
//                                                        }
//                                                        
//                                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
//                                                            tap22 = false
//                                                        }
//                                                    }
//                                            }// с настройкой ...
//                                            .frame(width: 40, height: 22) // поле нажатия
//                                            .offset(x: -75, y: 55)        // положение точек
                                            /// до сюда
                                        }
                                    }// zstack
                                    .frame(width: UIScreen.main.bounds.width / 2 - 20, height: 160)
                                    /// цвета ячейки
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                First().getColor(for: mainCell).opacity( Double(mainCell.opacity) ?? 1.0  ),
                                                Color.black.opacity(0.5)
                                            ]),
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                        .cornerRadius(24)
                                    )
                                    .padding(.leading, 15)
                                    .padding(.trailing, 15)
                                    
                                    .scaleEffect(tappedIndex == i ? 1 :
                                                    (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 1.0 : 1.0)
                                    .shadow(color: .black.opacity(tappedIndex == i ? 0.5 :
                                                                    (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 0.4 : 0.2),
                                            
                                            radius: tappedIndex == i ? 10 :
                                                (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 15 : 5,
                                            x: 0, y: tappedIndex == i ? 5 :
                                                (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 8 : 2)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: tappedIndex)
                                    .animation(.spring(response: 0.4, dampingFraction: 0.6), value: draggingItem2)
                                    .zIndex(draggingItem2?.imd == mainCell.imd ? 1 : 0)
                                    
                                    
                                    /// ОБРАБОТКА КАСАНИЙ -------------------------------------------------------------------------------
                                    .onTapGesture {
                                        tappedIndex = i
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                            tappedIndex = nil
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                            guard !tap22 else { return }
                                            print("Касание: \(mainCell.title) =id= \(mainCell.imd)") // Wed Design =id= AB636A15-8B83-4AF0-A85E-24BEB03E2B04
                                            cellDataLocal2 = [mainCell.title, mainCell.imd, mainCell.description]
                                            
                                            mainCell_value = Double(mainCell.opacity) ?? 0.2
                                            cellID = mainCell.imd
                                            // вызвать функцию из vm которая принимет id ищет по id нужный массив присваивает его новому свойству которое находится в vm и после завершения работы функции вызывается переход на другой экран
                                            //
                                            viewModel.extractCellRoadMap(idWhose: viewModel.AlienidProffile, id: mainCell.imd) {
                                                router.navigateTo(.RoadMapsUserView)
                                            } // выделяет нужный массив из большого массива и потом переход на экран - с этого момента там в массиве уже есть инфа
                                        }
                                    }
                                    
                        
                                }
                            }//
                        }
                        
                        Color.clear
                            .frame(height: 70)
                        
                    }
                    
                    //                    .onAppear {
                    //                        //UIScrollView.appearance().contentOffset.y = 70
                    //                    }
                    
                }
                .padding(.bottom, -80)
                .padding(.top, -83)
            }
            
            //MARK: карточки СТРАНЫ
            if showCountry == true {
                // страны
                 ZStack {
                     
                     VStack(spacing: 30) {
                         Text("Стран посещено  \(viewModel.userLocalesInfoAlien.arrayLocateInfo.count) ")
                             .font(.system(size: 20, weight: .bold))
                             .padding(.top, 0)
                         
                         ScrollView(.vertical, showsIndicators: false) {
                         
                         ForEach(viewModel.userLocalesInfoAlien.arrayLocateInfo, id: \.id) { locat in
                             ZStack {
                                 // Фон карточки
                                 RoundedRectangle(cornerRadius: 20)
                                     .fill(Color.white.opacity(0.7))
                                     .overlay(
                                         RoundedRectangle(cornerRadius: 20)
                                             .stroke(.black.opacity(0.3), lineWidth: 1)
                                     )
                                     .allowsHitTesting(false) // Отключаем нажатия на фон
                                 
                                 VStack(alignment: .leading, spacing: 8) {
                                     // Верхняя часть с текстом
                                     HStack(alignment: .top) {
                                         VStack(alignment: .leading, spacing: 8) {
                                             Text(locat.country)
                                                 .font(.system(size: 23, weight: .bold))
                                                 .foregroundColor(.black)
                                             
                                             Text(locat.comment1)
                                                 .foregroundColor(.black)
                                                 .font(.system(size: 18, weight: .regular))
                                         }
                                         Spacer()
                                     }
                                     .padding(.horizontal, 25)
                                     .padding(.top, 15)
                                     .allowsHitTesting(false)
                                     
                                     // Блок с фотографией
                                     ZStack {
                                         if let image = viewModel.loadedImages[locat.id] {
                                             Image(uiImage: image)
                                                 .resizable()
                                                 .aspectRatio(contentMode: .fill)
                                                 .frame(height: 180)
                                                 .clipShape(RoundedRectangle(cornerRadius: 20))
                                                 .onTapGesture {
                                                     viewModel.idPlaseForRemove = locat.id
                                                     //    viewModel.arrayLocalPoint(idLocal: locat.id) {
                                                     viewModel.idPlase = locat.id
                                                     
                                                     viewModel.nameCoutryPlace = locat.country
                                                     
                                                     router.navigateTo(.PlasesUserView)  /// ПЕРЕХОД В  Plases
                                                     //  }
                                                 }
                                         } else {
                                             HStack(alignment: .center) {
                                                 ProgressView()
                                                     .progressViewStyle(CircularProgressViewStyle(tint: .gray))
                                                     .scaleEffect(2.5)
                                                     .padding()
                                             }
                                             .frame(height: 180)
                                             .clipShape(RoundedRectangle(cornerRadius: 20))
                                             .foregroundColor(.gray.opacity(0.3))
                                             .onAppear {
                                                 guard let firstPlace = locat.place.first,
                                                       !firstPlace.url1.isEmpty else { return }
                                                 
                                                 
                                                 if firstPlace.url1 == "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/1EEB32E4-2BC3-4A6D-9B73-4FD4869A0E9D.jpg" {
                                                     //заглушка
                                                     //  viewModel.myidProffile = "ShWOosv5KHeuyvGlBnrGInRGzFv2" // id аккаунта 2_zheka
                                                       storage.downloadImage(photoUUID: firstPlace.url1, userId: "ShWOosv5KHeuyvGlBnrGInRGzFv2") { result in
                                                           DispatchQueue.main.async {
                                                               switch result {
                                                               case .success(let image):
                                                                   viewModel.loadedImages[locat.id] = image
                                                               case .failure(let error):
                                                                   print("Ошибка загрузки для локации 1 \(locat.id): \(error.localizedDescription)")
                                                               }
                                                           }
                                                       }
                                                     
                                                 } else {
                                                     
                                                     storage.downloadImage(photoUUID: firstPlace.url1, userId: viewModel.AlienidProffile) { result in
                                                         DispatchQueue.main.async {
                                                             switch result {
                                                             case .success(let image):
                                                                 viewModel.loadedImages[locat.id] = image
                                                             case .failure(let error):
                                                                 print("Ошибка загрузки для локации \(locat.id): \(error.localizedDescription)")
                                                             }
                                                         }
                                                     }
                                                 }
                                             }
                                         }
          
                                         ZStack{
                                         // Количество посещенных мест
                                             Text("Посещено мест в этой стране: \(viewModel.allCountPlace(idWhose: viewModel.AlienidProffile, country: locat.country))")
                                             .font(.system(size: 18, weight: .regular))
                                             .foregroundColor(.white)
                                             .padding(.horizontal, 8)
                                             .padding(.vertical, 6)
                                             .background(
                                                 Color.black.opacity(0.6)
                                                     .cornerRadius(10)
                                             )
                                             .frame(maxWidth: .infinity, alignment: .leading)
                                             .allowsHitTesting(false)
                                         }
                                         .offset(x: 0, y: 70)
                                     }
                                    
                                 }
                                 
                                 /// редактирovat  КАСАНИЕ
//                                 VStack {
//                                     HStack {
//                                         Spacer()
//                                         Image(systemName: "ellipsis") // "ellipsis"   xmark
//                                             .resizable()
//                                             .scaledToFit()
//                                             .frame(height: 15)
//                                             .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
//                                             .padding(12) // Увеличиваем область нажатия
//                                             .contentShape(Rectangle())
//                                             .onTapGesture {
//                                                 print("нажал редактир страну")
//                                                 print("=\(locat.id)=")
//                                                 print("==\(locat.place)==")
//                                                 print("===\(locat.country)===")
//                                                 print("==\(locat)==")
//                                                 print("=\(locat.comment1)=")
//                                                 
//                                                 self.textNew11 = locat.country
//                                                 self.textNew22 = locat.comment1
//                                                 self.idLocate = locat.id
//                                              
//                                                 showAlertReadactCounry = true
//                                                 //tapDeleteCountry = true
//                                             
//                                             }
//                                     }
//                                     Spacer()
//                                 }
//                                 .padding(.top, 8)
//                                 .padding(.trailing, 8)
                             }
                             .frame(width: UIScreen.main.bounds.width - 20)
                             .padding(.vertical, 15)
//                             .alert("Удалить страну со всеми локациями внутри этой страны?", isPresented: $tapDeleteCountry) {
//                                 Button("Отмена", role: .cancel) { /*print("\(viewModel.userLocalesInfo.arrayLocateInfo)")*/
//                                     
//                                     
//                                 }
//                                 
//                                 Button("Удалить навсегда", role: .destructive) {
//                                     print("tap on country = \(locat.id)")
//                                     
//                                     viewModel.idPlaseForRemove = locat.id
//                                     viewModel.userLocalesInfo.arrayLocateInfo.removeAll { $0.id == locat.id }
//                                     viewModel.updateUserDataLocatesUser {
//                                         print("страна \(locat.country) удалена")
//                                         tapDeleteCountry = false
//                                     }
//                                 }
//                                 
//                             }
                         }
                         Color.clear
                             .frame(height: 100)
                         }
                         .offset(x: 0, y: -10)
                 }
             }
                .padding(.bottom, -80)
                .padding(.top, 0)
            }

            
            Spacer()

            /// НИЖНИЙ ТАП БАР
            ZStack {
//                    Color.purple
                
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
                        /// 1. Профиль
                        VStack(alignment: .center) {
                            viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "person.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG, collorBack: .clear) {
                                print("tap 1")
                                // (ОБНОВИТЬСЯ) загрузка ТОЛЬКО МОИХ данных !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
                                viewModel.seett(yandex_id: UserDefaults.standard.string(forKey: "myUIDprofile") ?? viewModel.myidProffile) {
                                    DispatchQueue.main.async {
                                        self.router.navigateTo(.FirstScrin)
                                    }
                                }
                            }
                            Text("я")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity) // Растягиваем на всю доступную ширину
                        .offset(y: -7)
                        
                        /// 2. Чаты
                        VStack(alignment: .center) {
                            
                            // message.badge.filled.fill
                            // "message.fill"
                            
                          //  newMessage
                         
                            /// Кнопка чатов в TapBar
                            viewModel.tapBar(
                                sizeFrame: 30,
                                size: 25,
                                iconS: viewModel.newMessageIcon,
                                collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG,
                                collorBack: .clear
                            ) {
                                print("Нажата кнопка чатов")
                                /// ПРОБЛЕМА == ПОПАДАНИЕ В ЧАТЫ ДРУГОГО ЮЗЕРА
                                /// РЕШЕНИЕ ПРОБЛЕМЫ - РАЗДЕЛЕНИЕ ДАННЫХ И ФУНКЦИЙ
                                // 1. Запрос разрешения на уведомления
                                requestNotificationPermission()
                                
                                // 2. Загрузка данных      --          моих чатов а не юзера
                                viewModel.loadLastMessageTimestamps()
                                if !viewModel.myidProffile.isEmpty {
                                   // viewModel.loadUserChats()           // моих чатов а не юзера
                                }
                                
                                // 3. Переход на экран чатов     --      моих чатов а не юзера
                                router.navigateTo(.listAllMyChats)
                            }
                            Text("Чаты")
                                .font(.system(size: 12))
                            }
                            .frame(maxWidth: .infinity)
                            .offset(y: -7)
//                                .onChange(of: viewModel.newMessage) { _, newValue in
//                                    showNewMess = viewModel.newMessage
//                                    withAnimation(.easeInOut(duration: 0.2)) {
//
//                                        if showNewMess == true {
//                                            newMessageIcon = "message.badge.filled.fill"
//                                        } else {
//                                            newMessageIcon = "message.fill"
//                                        }
//
//                                    }
//                                }
                        
                        .alert(isPresented: $showAlert) {
                                  Alert(
                                      title: Text("Разрешить уведомления"),
                                      message: Text("Это нужно для своевременного получения новых сообщений"),
                                      primaryButton: .default(Text("Разрешить")) {
                                          openAppSettings()
                                      },
                                      secondaryButton: .cancel(Text("Запретить"))
                                  )
                              }
                        
                        
                        /// 3. Центральная кнопка - нет
//                        VStack(alignment: .center) {
//                            Button(action: {
//                                print("добавить ячейку")
//                                
//                                
//                                if  self.showCountry == false {
//                                    
//                                    self.showCustomAlert = true
//                                    
//                                } else {
//                                    self.showCustomAlertCountry = true
//                                }
//                                
//                             
//                                
//                            }) {
//                                Image(systemName: "plus.circle")
//                                    .resizable()
//                                    .scaledToFit()
//                                    .frame(width: 60, height: 60)
//                                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG)
//                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
//                                    .cornerRadius(100)
//                            }
//                            .offset(y: -10)
//                            Spacer()
//                            
//                        }
//                        .frame(maxWidth: .infinity)
                        
                        /// 4. Поиск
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
                        
                        
                        /// 5. Настройки
                        VStack(alignment: .center) {
                            
                            //MARK: НУЖНО ЧТОБЫ ПЕРЕХОД БЫЛ ПОСЛЕ СКАЧИВАНИЯ МОИХ ДАННЫХ А НЕ НАСТРОИТЬ ЧУЖИЕ
                            viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "gearshape.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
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
           .padding(.bottom, -10)
           .zIndex(1)
           .onAppear(){
              
           }
            
//                Spacer()
        } .ignoresSafeArea()
            .padding(.top, 65)
           

        /// ФОРМА ЖАЛОБЫ НА ПОЛЬЗОВАТЕЛЯ
        if sendShowComplaint {
            ZStack {
                Rectangle()
                    .fill(Color.gray.opacity(0.7))
                    .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height + 20)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            print("скрыть sendShowComplaint")
                            sendShowComplaint = false
                        }
                    }

                ScrollView(.vertical) {
                    Color.clear
                        .frame(height: 300)
                    
                    // Основная карточка с серым фоном
                    ZStack {
                        // Серый фон как основание карточки
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: UIScreen.main.bounds.width - 10)
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(.black.opacity(0.3), lineWidth: 1)
                            )
                        
                        //MARK:  Контент карточки
                        VStack(spacing: 15) {
                            
                            
                            
//                                Text("Опишите проблему")
//                                    .font(.title2).fontWeight(.bold)
                            
                            
                          //  @State private var textCamplaint = ""
                        //    @FocusState private var textCamplaintFocus: Bool
                            
                            
                            VStack{
                                Text("Пожалуйста, расскажите о проблеме")
                                    .font(.system(size: 12, weight: .regular, design: .default))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 20)
                                /// часть с типом
                                HStack {
                                    ZStack(alignment: .topLeading) {
                                        // Невидимый Text для измерения высоты
                                        Text(textCamplaint.isEmpty ? " " : textCamplaint)
                                            .font(.title2)
                                            .lineLimit(15)
                                            .padding(8) // Учитываем отступы TextEditor
                                            .hidden()
                                            .background(GeometryReader { geo in
                                                Color.clear
                                                    .onChange(of: textCamplaint) { _ in
                                                        let newHeight = min(max(geo.size.height + 24, 40), 230)
                                                        calculatedHeight = newHeight
                                                    }
                                            })

                                        // Основной TextEditor
                                        TextEditor(text: $textCamplaint)
                                            .font(.title2)
                                            .scrollContentBackground(.hidden)
                                            .background(
                                                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor)
                                                    .textFieldBackG
                                                    .opacity(0.5)
                                            )
                                            .foregroundColor(
                                                viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor)
                                                    .textFieldForeG
                                            )
                                            .cornerRadius(10)
                                            .focused($textCamplaintFocus)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(
                                                        textCamplaintFocus ?
                                                        viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor)
                                                            .textFieldForeBorder :
                                                            Color.clear,
                                                        lineWidth: 1
                                                    )
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textCamplaintFocus)
                                            .frame(height: calculatedHeight) // Динамическая высота
                                            .multilineTextAlignment(.leading) // Выравнивание по левому краю
                                    }
                                    .padding(.horizontal, 10)
                                    .onAppear {
                                        textCamplaint = ""
                                        calculatedHeight = 40
                                    }
                                    .submitLabel(.done)
                                    .onSubmit {
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    }
                                }

                           
                                
                             
                                .padding(.horizontal, 0)
                            }.padding(.top, 15)
                            

                            Divider()
                                .padding(.horizontal, 20)

                            /// Кнопки внизу
                            HStack(spacing: 20) {
                                Button("Отмена") {
                                    sendShowComplaint = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                .cornerRadius(10)
                                
                                Button("Отправить жалобу 🚨") {
                                    
                                    
                                    
                                    // 1  сразу отправляю жалобу модераторам
                                    YandexDBManager.shared.sendComplaintAllBaseData(
                                        postTextMess:   "",
                                        idUserBADviolator: viewModel.AlienidProffile,
                                        userGOOGpersonSender: viewModel.myidProffile,
                                        idDocument: "",
                                        typeDocument: "",
                                        collection: "USERS",
                                        text: "НА ПРОФИЛЬ ЖАЛОБА !!!",
                                        textComment: textCamplaint
                                    ) { result in
                                        
                                        switch result {
                                        case .success:
                                            print("✅✅😎😎😎✅✅ жалоба успешно сохранена")
                                            DispatchQueue.main.async {
                                                alertShowComplaint = true
                                                sendShowComplaint = false
                                            }
                                            
                                        case .failure(let error):
                                            print("❌ ошибка отправки жалобы: \(error.localizedDescription)")
                                           
                                        }
                                    }
                                    
                                    
                                    // проверка на наличие уже жалоб существующих от этого профиля перед отправкой сообщения модераторам
                                    if viewModel.userProfileAlien.allidComplaintUsers.contains(viewModel.myidProffile)  {
                                        
                                        print("уже жалоба была отправлена от моего аккаунта ❌")
                                        sendShowComplaint = false
                                    } else {
                                        // если нет жалоб от моего id у этого юзера - то + 1 к числу жалоб на него
                                        
                                        
                                        YandexDBManager.shared.updateCountComplaint(
                                            countComplaintUser: viewModel.userProfileAlien.countComplaint,
                                            uidUSER: viewModel.AlienidProffile,
                                            dataUsers: viewModel.userProfileAlien.allidComplaintUsers,
                                            myId: viewModel.myidProffile) { success, errorrrr in
                                            
                                            DispatchQueue.main.async {
                                                if success {
                                                    print("✅ Данные успешно отправлены на обновление  ОБНОВЛЕНИЕ ПОЛЯ countComplaint НУЖНОГО ЮЗЕРА + ДОБАВЛЕНИЕ ЖАЛОБЫ")
                                                } else {
                                                    print("❌ Ошибка обновления:  ОБНОВЛЕНИЕ ПОЛЯ countComplaint НУЖНОГО ЮЗЕРА + ДОБАВЛЕНИЕ ЖАЛОБЫ\(errorrrr ?? "unknown")")
                                                }
                                                viewModel.userProfileAlien.countComplaint = viewModel.userProfileAlien.countComplaint + 1 //локально число
                                                viewModel.userProfileAlien.allidComplaintUsers.append(viewModel.myidProffile) // локально добавил мой id  в  allidComplaintUsers этого юзера
                                            }
                                        }
                                        

                                        
                               
                                       
                                        sendShowComplaint = false
                                    }

                                    sendShowComplaint = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                .cornerRadius(10)
                                
                                
                                
                                
                            }
                            .frame(height: 40)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                            
                            
                            
                            
                        }
                        .padding(.vertical, 20)
                    }
                    .padding(.horizontal, 10)
                    
                    Color.clear
                        .frame(height: 300)
                }
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            print("скрол вниз11")
                            
                            if value.translation.height > 100 {
                                print("скрол вниз22")
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                )
            }
            .animation(.easeInOut(duration: 0.3), value: sendShowComplaint)
        }
        
    }
    //.ignoresSafeArea()
    .addSwipeBackGesture {  // свайп
        router.navigateBack()
        // dismiss() //закр экран
    } //MARK: наверно удалить нужно тут это
    .padding(.top, -40)
    .navigationBarBackButtonHidden(true)
//    .toolbar {
//        ToolbarItem(placement: .navigationBarLeading) {
//            Button(action: {
//                router.navigateBack()
//            }) {
//                HStack(spacing: 4) {
//                    Image(systemName: "chevron.left")
//                        .font(.system(size: 17, weight: .semibold))
//                    Text("Назад")
//                        .font(.system(size: 17))
//                }
//                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen)
//            }
//        }
//    }

        
       
    //MARK: =   алерт при успехе отправки жалобы на пост
    .alert("Отлично!", isPresented: $alertShowComplaint) {
        Button("OK", role: .cancel) {
            alertShowComplaint = false
        }
    } message: {
        Text("Жалоба передана администраторам, благодарим за помощь!")
    }
    
    
    
    
}

func requestNotificationPermission() {
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
          DispatchQueue.main.async {
              if let error = error {
                  print("Ошибка: \(error.localizedDescription)")
              } else if !granted {
                  self.showAlert = true
              }
          }
      }
  }
  
  func openAppSettings() {
      if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
      }
  }

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
}




















