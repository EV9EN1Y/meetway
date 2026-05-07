////
////  FirstScrin.swift
////  AAIVA
////
////  Created by Евгений Черников on 18.03.2025.
////
//


//
//  FirstScrin.swift
//  AAIVA
//
//  Created by Евгений Черников on 18.03.2025.
//



import SwiftUI
import LocalAuthentication
import PhotosUI


struct FirstScrin: View {
    
    @State private var photoImageEditCountry: UIImage? = nil // ← НОВАЯ переменная для редактирования
    
    @State var countLoad = 0
    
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
    
    @State private var isLoading = false
    @State private var animationBarTop: Bool = false
    
    enum ActiveTab { case job, travel, hobby }
    @State private var activeTab: ActiveTab = .job
    
    
    private func calculateActiveButtonOffset() -> CGFloat {
        let buttonWidth = (UIScreen.main.bounds.width - 20) / 3
        switch activeTab {
        case .job: return -buttonWidth
        case .travel: return 0
        case .hobby: return buttonWidth
        }
    }

    @State private var alertShowInfo = false
    @State private var showInfoUser = false
    @State private var alertShowComplaint: Bool = false
    @State private var calculatedHeight: CGFloat = 40
    @State private var sendShowComplaint = false
    @State private var textCamplaint = ""
    @FocusState private var textCamplaintFocus: Bool
    
    @FocusState private var fieldFocuse1: Bool
    @FocusState private var fieldFocuse2: Bool
    
    
    
    @State private var countDayAgoRegistr = 0
    @State var result: [Any] = [0, "дней"]
    
    
    @State private var showPlaceholderText = false
    
    @State private var isVisible_0: Bool = true
    @State private var isVisible_1: Bool = true
    @State private var isVisible_2: Bool = true
    @State private var isVisible_3: Bool = true
    
    @State private var showAlertPhoto: Bool = false
     
   
    
    var body: some View {
//        Spacer()
//        // Пример вызова в SwiftUI View
//        Button("Отправить тестовый пуш") {
//            YandexDBManager.shared.sendTestPushToSelf(idFromUser: "тут id получателя", textMessage: "текст пуша", chat_ID: "что тут?" ) { success, error in
//                if success {
//                    print("✅ Уведомление отправлено!")
//                } else {
//                    print("❌ Ошибка: \(error ?? "unknown")")
//                }
//            }
//        }
//        Spacer()
        
        ZStack{
          
           
            
            if isLoading {
                Color.black.opacity(0.1)
                           .ignoresSafeArea()
                           .allowsHitTesting(false)
                LoadingOverlay2()  //    LoadingOverlay() // индикатор загрузки
            }
            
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
                                
                                    .padding(.leading, 10)
                                    .onTapGesture {
                                        isFullscreenPresented = true
                                    }
                                    .fullScreenCover(isPresented: $isFullscreenPresented) {
                                        FullscreenImageView(image: image, isPresented: $isFullscreenPresented)
                                    }
                                
                            } else {
                                
                                HStack(alignment: .center) {
                                    if showPlaceholderText {
                                        Text("Добавить фото")
                                            .foregroundColor(.gray)
                                            .font(.system(size: 16))
                                            .onTapGesture {
                                                print("Нажал текст- изменить фото")
                                                requestPhotoLibraryPermission()
                                            }
                                        
                                    } else {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .gray))
                                            .scaleEffect(2.5)
                                            .padding()
                                            .onTapGesture {
                                                print("Нажал прогресс вью- изменить фото")
                                                requestPhotoLibraryPermission()
                                            }
                                    }
                                }
                                .task {
                                    // Ждем 20 секунд и показываем текст
                                    try? await Task.sleep(nanoseconds: 20 * 1_000_000_000)
                                    showPlaceholderText = true
                                }
                                .frame(width: UIScreen.main.bounds.width / 2 - 30, height: 205)
                                .clipShape(RoundedRectangle(cornerRadius: 24))
                                
                                .padding(.leading, 10)
                                .foregroundColor(.gray.opacity(0.3))
                                
                                .onAppear {
                                    
                                    
                                    //MARK: ВЫГРУЗКА ИЗ ОБЛАКА по URL (который приходит из uploadImage = rezalt )
                                    storage.downloadImage(photoUUID: viewModel.userProfile.avatar, userId: viewModel.myidProffile) { result in
                                        DispatchQueue.main.async {
                                            switch result {
                                            case .success(let image):
                                                self.avatarImage = image
                                                viewModel.myAvatarImage = image
                                            case .failure(let error):
                                                print("Ошибка загрузки фото аватар")
                                                
                                            }
                                        }
                                    }
                                }
                            }
                            
                            
                            
                        }
                        .padding(.top, -40)
                        .onAppear {
//                            if UserDefaults.standard.array(forKey: "key_1_enter") == nil {
//                                UserDefaults.standard.set([false, false, false, false, false, false], forKey: "key_1_enter")
//                            }
                            
                            
//                            let debugArray = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool] ?? []
//                            print("🔍 DEBUG: Массив key_1_enter = \(debugArray), количество элементов = \(debugArray.count)")
//
                            
                            
                        }
                        //   --------   он-боард аллерт 0
                        
                        if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool], // число элем в ContentView
                           alerts.count > 0,
                           alerts[0] == false {
                            
                            CustomAlertViewOnboard(
                                imageName: "RectangleTopRight",
                                text: "Аватарка профиля",
                                width: 150,
                                height: 60,
                                onDismiss: {
                                    isVisible_0 = false
                                    
                                    // Получаю, изменяю и сохраняю массив
                                               if var updatedAlerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                                                  updatedAlerts.count > 0 {
                                                   updatedAlerts[0] = true
                                                   UserDefaults.standard.set(updatedAlerts, forKey: "key_1_enter")
                                               }
                                    
                                    print("тап по алерту 0000 ")
                                })
                            .zIndex(1999)
                            .opacity(isVisible_0 ? 1 : 0)
                            .animation(.easeInOut(duration: 0.2), value: isVisible_0)
                            .offset(x: 15, y: -50)
                        }
                        
                    }
                    
                    // Иконка редактирования
                    Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90.camera")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                        .padding(8)
                        .background(isPressedChangePhoto ? Color.white.opacity(0.97) : Color.white.opacity(0.85))
                    // .clipShape(Circle())
                        .foregroundColor(.gray)
                        .cornerRadius(20)
                        .offset(x: 140, y: -100)
                        .scaleEffect(isPressedChangePhoto ? 0.97 : 1.0)
                        .animation(.easeInOut(duration: 0.05), value: isPressedChangePhoto)
                    
                    //MARK: ВЫБОР ФОТО И ЕГО ЗАГРУЗКА В ЯНДЕКС И URL В FIRE_BASE
                        .onTapGesture {
                            print("Нажал - изменить фото")
                            requestPhotoLibraryPermission()
                        }
                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                      selection: $selectedPhoto,
                                      matching: .images)
                        .onChange(of: selectedPhoto) { newItem in
                            Task {
                                if let image = await loadImage(from: newItem) {
                                    // Обработка выбранного изображения
                                    
                                    handleSelectedImage(image) {
                                        
                                    }
                                }
                            }
                        }
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in isPressedChangePhoto = true }
                                .onEnded { _ in isPressedChangePhoto = false }
                        )
                    
                    
                    //                    Image(systemName: "square.and.arrow.up")
                    //                        .resizable()
                    //                        .frame(width: 25, height: 30)
                    //                        .offset(x: 200, y: -90)
                    
                    
                    
                    
                    ZStack{ // весь правый столбец
                        
                        VStack(alignment: .trailing){
                            
                            Text(viewModel.userProfile.nickName) // уникальный ник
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
                            
                            
                            Text(viewModel.userProfile.profession)
                                .font(.system(size: 18, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing, 20)
                                .padding(.top, -70)
                                .lineLimit(1)
                                .fixedSize(horizontal: false, vertical: true)
                                .multilineTextAlignment(.trailing)
                            
                            Text(viewModel.userProfile.country)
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
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).winIconTop)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing, 50)
                                .padding(.top, -30)
                            
                            Text("\(viewModel.allCountPlace(idWhose: viewModel.myidProffile))"  )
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
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).winIconTop)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing, 50)
                                .padding(.top, 10)
                            
                            Text( viewModel.rezaltWinAll)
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
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing, 50)
                                .padding(.top, 60)
                            
                            Text(viewModel.rezaltGoalAll)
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
                                .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing, 50)
                                .padding(.top, 110)
                            
                            Text(viewModel.userProfile.rating)
                                .font(.system(size: 16, weight: .bold))
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.trailing, 20)
                                .padding(.top, 110)
                            
                            ///--------------------------------------------------------
                        }.padding(.top, -30)
                        
                        
                        
                        //                        Text("создан"  )
                        //                            .font(.system(size: 16, weight: .regular))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 100)
                        //                            .padding(.top, 100)
                        //
                        //                        Text(viewModel.userProfile.registrationDate )
                        //                            .font(.system(size: 16, weight: .bold))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 20)
                        //                            .padding(.top, 100)
                        
                        
                        /// имя и статус
                        ZStack{
                            HStack(){
                                //                            Text(viewModel.userProfile.name)
                                //                                .font(.system(size: 20, weight: .black))
                                //                                .frame(maxWidth: .infinity, alignment: .leading)
                                //                                .padding(.leading, 10)
                                ////                                .padding(.top, 140)
                                //                                .multilineTextAlignment(.leading)
                                //                                .lineLimit(1)
                                
                                Spacer()
                                
                                TextField("Статус", text: $textStatusUser, onCommit: {
                                    print("Статус сохранен: \(textStatusUser)")
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    
                                    viewModel.userProfile.statusUser = textStatusUser
                                    viewModel.updateUserData {
                                        print("✅ статус успешно обновлен в FIRE-base")
                                        viewModel.udateSearchKeys()
                                       
                                            
                                            
                                            DispatchQueue.main.async {
                                                viewModel.updateUserDatakeysSearch() {
                                                    print(" ✅ Данные ключей для поиска обновлены успешно ")
                                                }
                                            }
                                            
                                        
                                            
                                            
                                        
                                        
                                        
                                    }
                                    
                                })
                                .font(.system(size: 16, weight: .bold))
                                //                            .foregroundStyle(.blue)
                                .multilineTextAlignment(.trailing)
                                .submitLabel(.done) /// Готово
                                .frame(width: UIScreen.main.bounds.width / 2 - 20, alignment: .trailing)
                                
//                                .onChange(of: textStatusUser) { //'onChange(of:initial:_:)' is only available in iOS 17.0 or newer
//                                    showError = !viewModel.checkWord(text: textStatusUser)
//                                    if showError {
//                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
//                                            textStatusUser = ""
//                                            showError = false
//                                        }
//                                    }
//                                }
                                
                                .onChange(of: textStatusUser) { newValue in
                                    showError = !viewModel.checkWord(text: newValue)
                                    if showError {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                                            textStatusUser = ""
                                            showError = false
                                        }
                                    }
                                }
                                
                                
                                
                                .foregroundStyle(showError ? Color.red.opacity(0.6) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).winIconTop)
                                .cornerRadius(10)
                                .animation(.easeInOut, value: showError)
                                
                                .onAppear {
                                    self.textStatusUser = viewModel.userProfile.statusUser
                                }
                            }
                            
                           
                            
                            
                             
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 135)
                        
                        
                        ///--------------------------------------------------------
                    }.offset(y: 0)
                    
                    //  MARK:  стрелка доп инфо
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
                    .offset(y: -55)
                    .offset(x: 10)
                    
                    
                   
                    //  onBoadr_Alert 1
                    if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                       alerts.count > 1,
                       alerts[1] == false {
                        
                        CustomAlertViewOnboard(
                            imageName: "RectangleBotttomRight",
                            text: "Оценка - \n(После общения \nс пользователем \nможно оставить \nоценку).\nНиже - Ваш статус.\n\n",
                            width: 150,
                            height: 150,
                            onDismiss: {
                                isVisible_1 = false
                                
                                // Получаю, изменяю и сохраняю массив
                                           if var updatedAlerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                                              updatedAlerts.count > 0 {
                                               updatedAlerts[1] = true
                                               UserDefaults.standard.set(updatedAlerts, forKey: "key_1_enter")
                                           }
                                
                                print("тап по алерту 1  isVisible_2 = false")
                            })
                        .zIndex(2000)
                        .opacity(isVisible_1 ? 1 : 0)
                        .animation(.easeInOut(duration: 0.2), value: isVisible_1)
                        .offset(x: 190, y: -40)
                    }
                    
                    
                    
                }
                .frame(height: 200)
                
                //MARK: панель рейтинга и жалоб пользователя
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
                                            Text("Профиль существует: \(result[0]) \(result[1])").font(.system(size: 14, weight: .regular)) //Thread 1: Fatal error: Index out of range
                                                .offset(y: -5)
                                            
                                            Text("Жалоб на профиль: \(viewModel.userProfile.countComplaint)").font(.system(size: 14, weight: .regular))
                                        
                                            Text("Активность: \(viewModel.userProfile.countActions)").font(.system(size: 14, weight: .regular))
                                                .offset(y: 5)
                                        }
                                        .onTapGesture {
                                            print("алерт с пояснением")
                                            alertShowInfo = true
                                        }
                                        .onAppear(){
                                            print("ВЫЗОВ ОН АПЕАР 😳😳😳 \(viewModel.userProfile.registrationDate)")
                                            
                                            // ВЫЗОВ ОН АПЕАР 😳😳😳 2025-12-13 17:03:42 +0000
                                      //      ⛱️⛱️⛱️⛱️§то что пришло 2025-12-13 17:03:42 +0000
                                       //     ⛱️⛱️⛱️⛱️Ошибка парсинга даты
                                            
                                            self.result = viewModel.countDaysSinceRegistration(dataRegistration: viewModel.userProfile.registrationDate)
                                        }

                                        
                                        Spacer()
                                        
//                                         // правая часть
//                                         VStack(alignment: .trailing){
//                                             Image(systemName: "person.crop.circle.badge.exclamationmark")
//                                                 .foregroundStyle(.red.opacity(0.75))
//                                                 .offset(x: -13)
//                                             Text("жалоба").font(.system(size: 14, weight: .regular))
//
//                                         }
//                                         .onTapGesture {
//                                             sendShowComplaint = true
//                                             print("отправить жалобу на юзера")
//                                         }
                                        
                                        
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
                    
                        .frame(width: UIScreen.main.bounds.width - 20)
                        .frame(height: 70)
                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barFont)
                    
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke((viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigEmptyBorder), lineWidth: 1)
                        )
                   
                    
                    
                    HStack(spacing: 0) { // Ряд кнопок
                        
                        
                        // Кнопка 1
                        VStack(spacing: 4) {
                            
                            
                            viewModel.fbtnutn(focuse: self.changeFocusJob, size: 25, iconS: "laptopcomputer", idWhose:  viewModel.myidProffile) { // bag
                                print("tap 1")
                                self.typeCard =  "job"
                                self.typeScill = "профессиональный навык"
                                self.changeFocusJob = true
                                self.changeFocusHobbi = false
                                showCardOfPlase = true
                                showCountry = false
                                animationBarTop.toggle()
                            }
                            Text("Профессии")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Кнопка 2
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: showCountry, size: 25, iconS: "airplane.circle", idWhose:  viewModel.myidProffile) {
                                print("tap 3")
                                self.changeFocusJob = false
                                self.showCountry = true
                                showCardOfPlase = false
                                self.changeFocusHobbi = false
                                //router.navigateTo(.AllCountryScreen)
                                animationBarTop.toggle()
                                
                                print("😍нажал на страны😍= \(viewModel.myidProffile)")
                                
                            }
                            Text("Путешествия")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
//                        .onAppear(){
//                            print("😍onAppear😍= \(viewModel.myidProffile)")
//                        }
                        
                        // Кнопка 3
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: self.changeFocusHobbi, size: 25, iconS: "paintpalette", idWhose:  viewModel.myidProffile) {
                                print("tap 2")
                                self.typeScill = "хобби или навык"
                                self.typeCard =  "hobbi"
                                self.changeFocusJob = false
                                self.changeFocusHobbi = true
                                showCardOfPlase = true
                                showCountry = false
                                animationBarTop.toggle()
                                //  router.navigateTo(.GoalScrin)
                            }
                            Text("Хобби")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .animation(.easeInOut, value: 1)
                    
                    
                }
                .frame(height: 80)
                .padding(.top, -25)
                .zIndex(2)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value:   animationBarTop)

                Spacer()
                
                /// КАРТОЧКИ все  здесь!
                if showCardOfPlase == true {
                    //MARK:  карточки навыков
                    ZStack {
                       
                        //Text("здесь ячейки")
                        ScrollView {
                            
                                Color.clear
                                    .frame(height: 70)
                                
                                LazyVGrid(columns: columns, spacing: 5) {
                                    
                                    ForEach(viewModel.cellAllInfo.indices, id: \.self) { i in
                                        
                                        let mainCell = viewModel.cellAllInfo[i].first?.first ?? GoalCell(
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
                                        
                                        /// typeCard - вид карточки - настройка из топ навиг бара
                                        
                                        if mainCell.identType == typeCard   /*"job"*/ { // только карточки работы
                                            
                                            ZStack {
                                                // Основной контент (текст)
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(mainCell.title)
                                                        .padding(.top, 10)
                                                        .font(.system(size: 18, weight: .bold))
                                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobForeTopG)
                                                        .lineLimit(3)
                                                    
                                                    Text(mainCell.description)
                                                        .font(.system(size: 15, weight: .bold))
                                                        .lineLimit(5)
                                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobForeDownG)
                                                }
                                                .padding(.horizontal, 6)
                                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                                //  .padding(.top, 4)
                                                
                                                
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
                                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobWin)
                                                                
                                                                RoundedRectangle(cornerRadius: 100)
                                                                    .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobIconBackG)
                                                                    .frame(width: 20, height: 20)
                                                                    .offset(x: 6, y: 6) // Смещаем кружок вниз и вправо
                                                                
                                                                // Rank number
                                                                Text("\(mainCell.numbWin)")
                                                                    .font(.system(size: 10, weight: .medium))
                                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobIconText)
                                                                    .offset(x: 6, y: 6) // То же смещение для текста
                                                            }
                                                            .offset(x: -15, y: -10)
                                                            
                                                            /// цели
                                                            ZStack {
                                                                Image(systemName: "scope")
                                                                    .resizable()
                                                                    .scaledToFit()
                                                                    .frame(height: 27)
                                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
                                                                
                                                                RoundedRectangle(cornerRadius: 100)
                                                                    .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobIconBackG)
                                                                    .frame(width: 20, height: 20)
                                                                    .offset(x: 6, y: 6) // Смещаем кружок вниз и вправо
                                                                
                                                                // Rank number
                                                                Text("\(mainCell.numbGoal)")
                                                                    .font(.system(size: 15, weight: .medium))
                                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobIconText)
                                                                    .offset(x: 6, y: 6) // То же смещение для текста
                                                            }
                                                            .offset(x: -10, y: -10)
                                                        }
                                                    }
                                                    HStack{
                                                        
                                                        Image(systemName: "gearshape.fill")
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(height: 22)
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
                                                            .offset(x: 5, y: 5)
                                                        // .frame(width: 30, height: 20)
                                                        //MARK: КАСАНИЕ НАСТРОЙКИ ЯЧЕЙКИ
                                                            .onTapGesture {
                                                                tap22 = true
                                                                print(" открываю настройки карточки: \(mainCell.title) =id= \(mainCell.imd)") // English leval C2 =id= 9CA62A0D-4FBD-4BB4-9887-854812DAF0C7
                                                                cellDataLocal2 = [mainCell.title, mainCell.imd, mainCell.description]
                                                                
                                                                mainCell_value = Double(mainCell.opacity) ?? 0.2
                                                                //  print("=========    значение для слайдера показать = \(mainCell_value)") // =========    значение для слайдера показать = 0.9
                                                                cellID = mainCell.imd
                                                                withAnimation(.easeInOut(duration: 0.3)) {
                                                                    showSETCollorView2.toggle()
                                                                }
                                                                
                                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                                                                    tap22 = false
                                                                }
                                                            }
                                                    }// с настройкой ...
                                                    .frame(width: 40, height: 22) // поле нажатия
                                                    .offset(x: -75, y: 55)        // положение точек
                                                    
                                                }
                                            }// zstack
                                            .frame(width: UIScreen.main.bounds.width / 2 - 20, height: 160)
                                            /// цвета ячейки
                                            .background(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        First().getColor(for: mainCell).opacity( Double(mainCell.opacity) ?? 1.0  ),
                                                        Color.black.opacity(0.5)//////-----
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
                                                    viewModel.extractCellRoadMap(idWhose: viewModel.myidProffile, id: mainCell.imd) {
                                                        router.navigateTo(.RoadMap)
                                                    } // выделяет нужный массив из большого массива и потом переход на экран - с этого момента там в массиве уже есть инфа
                                                }
                                            }
                                            
                                            
                                            /// --------------------------------------------------------------
                                            .onDrag {
                                                print("Начало перетаскивания: \(mainCell.title)")
                                                self.draggingItem2 = mainCell
                                                return NSItemProvider(object: mainCell.imd as NSString)
                                            }
                                            .onDrop(
                                                of: [.text],
                                                delegate: DragRelocateDelegate(
                                                    item: mainCell,
                                                    items: $viewModel.cellAllInfo,
                                                    draggingItem: $draggingItem2
                                                )
                                            )
                                        }
                                    }//
                                }
                                
                                Color.clear
                                    .frame(height: 70)
                                
                                
                            
                        }
                        
                        //  onBoadr_Alert 2
                        if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                           alerts.count > 2,
                           alerts[2] == false {
                            
                            CustomAlertViewOnboard(
                                imageName: "RectangleTopRight",
                                text: "\n\nНастройка ячейки.\nМеняйте тест и цвет ячейки.\nЯчейки можно менять\nместами при длительном\nнажатии на ячейку.\nКубок 🏆- это число достижений\nв данной ячейке, \nцель 🎯 - число целей\nсоответственно.",
                                width: 255,
                                height: 195,
                                onDismiss: {
                                    isVisible_2 = false
                                    
                                    // Получаю, изменяю и сохраняю массив
                                               if var updatedAlerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                                                  updatedAlerts.count > 0 {
                                                   updatedAlerts[2] = true
                                                   UserDefaults.standard.set(updatedAlerts, forKey: "key_1_enter")
                                               }
                                    
                                    print("тап по алерту 2")
                                })
                            .zIndex(2000)
                            .opacity(isVisible_2 ? 1 : 0)
                            .animation(.easeInOut(duration: 0.2), value: isVisible_2)
                            .offset(x: -32, y: -10)
                        }
                        
                        
                        //                    .onAppear {
                        //                        //UIScrollView.appearance().contentOffset.y = 70
                        //                    }
    
                    }
                    .padding(.bottom, -80)
                    .padding(.top, -83)
                }
                
                if showCountry == true {
                    // страны
                    ZStack {
                        
                        VStack(spacing: 30) {
                            Text("Стран посещено  \(viewModel.userLocalesInfo.arrayLocateInfo.count) ")
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top, 0)
                            
                            ScrollView(.vertical, showsIndicators: false) {
                                
                                ForEach(viewModel.userLocalesInfo.arrayLocateInfo, id: \.id) { locat in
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
                                                            
                                                            viewModel.idPlase = locat.id
                                                            
                                                            viewModel.nameCoutryPlace = locat.country
                                                            print("😍😍перехожу на экран places= \(viewModel.myidProffile)")
                                                            router.navigateTo(.Plases)
  
                                                        }
                                                    
                                                } else {
                                                    
                                                    HStack(alignment: .center) {
                                                        ProgressView()
                                                            .progressViewStyle(CircularProgressViewStyle(tint: .gray))
                                                            .scaleEffect(2.5)
                                                            .padding()
                                                            .onTapGesture {
                                                                viewModel.idPlaseForRemove = locat.id
                                                                
                                                                viewModel.idPlase = locat.id
                                                                
                                                                viewModel.nameCoutryPlace = locat.country
                                                                
                                                                print("😍😍перехожу на экран places= \(viewModel.myidProffile)")
                                                                
                                                                router.navigateTo(.Plases)
                                                            }
 
                                                    }
                                                    .frame(height: 180)
                                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                                    .foregroundColor(.gray.opacity(0.3))
                                                    .onAppear {
                                                        guard let firstPlace = locat.place.first,
                                                              !firstPlace.url1.isEmpty else { return }
                                                        
                                                        // дефолт костыль для фото питера
                                                        if firstPlace.url1 == "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/1EEB32E4-2BC3-4A6D-9B73-4FD4869A0E9D.jpg" {
                                                            //заглушка
                                                          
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
                                                            //viewModel.myidProffile = viewModel.myidProffile
                                                          
                                                            storage.downloadImage(photoUUID: firstPlace.url1, userId: viewModel.myidProffile) { result in
                                                                DispatchQueue.main.async {
                                                                    switch result {
                                                                    case .success(let image):
                                                                        viewModel.loadedImages[locat.id] = image
                                                                    case .failure(let error):
                                                                        print("Ошибка загрузки для локации 2 \(locat.id): \(error.localizedDescription)")
                                                                    }
                                                                }
                                                            }
                                                        }
                                                        
                                                       
                                                    }
                                                }
                                                
                                                ZStack{
                                                    // Количество посещенных мест
                                                    Text("Посещено мест в этой стране: \(viewModel.allCountPlace(idWhose: viewModel.myidProffile, country: locat.country))")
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
                                        
                                        ///  КАСАНИЕ
                                        VStack {
                                            HStack {
                                                Spacer()
                                                Image(systemName: "gearshape.fill") // "ellipsis"   xmark
                                                    .resizable()
                                                    .scaledToFit()
                                                    .frame(height: 22)
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
                                                    .padding(12) // Увеличиваем область нажатия
                                                    .contentShape(Rectangle())
                                                    .onTapGesture {
                                                        
                                                        viewModel.idPlaseForRemove = locat.id
                                                        
                                                        print("нажал редактир страну")
                                                        print("=\(locat.id)=")
                                                        print("==\(locat.place)==")
                                                        print("===\(locat.country)===")
                                                        print("==\(locat)==")
                                                        print("=\(locat.comment1)=")
                                                        
                                                        self.textNew11 = locat.country
                                                        self.textNew22 = locat.comment1
                                                        self.idLocate = locat.id
                                                        
                                                        showAlertReadactCounry = true
                                                        //tapDeleteCountry = true
                                                        
                                                    }
                                            }
                                            Spacer()
                                        }
                                        .padding(.top, 3)
                                        .padding(.trailing, 3)
                                    }
                                    .frame(width: UIScreen.main.bounds.width - 20)
                                    .padding(.vertical, 15)
                                    .alert("Удалить страну со всеми локациями внутри этой страны?", isPresented: $tapDeleteCountry) {
                                        
                                        Button("Отмена", role: .cancel) {
                                            print("🪼🪼🪼🪼🪼 данные с локациями = \(viewModel.userLocalesInfo.arrayLocateInfo)")
                                            print(" ☠️☠️☠️ tap on country = \(locat.id)")
                                        }
                                        
                                        Button("Удалить навсегда", role: .destructive) {
                                            print("tap on country = \(locat.id)")
                                            
                                            viewModel.idPlaseForRemove = locat.id
                                            viewModel.userLocalesInfo.arrayLocateInfo.removeAll { $0.id == locat.id }
                                            viewModel.updateUserDataLocatesUser {
                                                print("страна \(locat.country) удалена")
                                                tapDeleteCountry = false
                                            }
                                        }
                                    }
                                }
                                /*
                                 
🪼🪼 данные с локациями = [
                IVAARO.LocationInfo(country: "Аа", comment1: "Но", place: [
                IVAARO.place(place: "Елки", comment2: "Что .", url1: "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/1DF0683E-A6F4-41A0-9C11-399754F916B4.jpg", url2: "", idPlace: "6C9EEBE5-45D0-4075-AF29-394F57945036"), IVAARO.place(place: "", comment2: "", url1: "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/F0FE3828-DD28-4C04-8596-90EBF1A93608.jpg", url2: "", idPlace: "9CF2D9E8-1B9E-41A7-A503-3A9C4E4CED7A")], id: "1FD92B66-157C-4471-AFA1-8F2C71E8289C"),
                                 
                                 
                                 
                IVAARO.LocationInfo(country: "Проверка", comment1: "Еее", place: [IVAARO.place(place: "Нана", comment2: "Коммент", url1: "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/58D276E8-BCCC-48A4-BC3B-F1CAAE26730E.jpg", url2: "", idPlace: "B98D8323-8AEA-4B00-AA3F-BCEAFF88E9F9")], id: "8CFFAC1B-3B01-4F01-911F-8658ED4591BE"),
                
                                 
                                 
                IVAARO.LocationInfo(country: "Проверка", comment1: "Еее", place: [IVAARO.place(place: "Нана", comment2: "Коммент", url1: "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/DF3E6CAA-80A0-4CD4-A68D-00FDAB3F335E.jpg", url2: "", idPlace: "CE60417A-6C19-4FAA-9729-033B7AD1CCD8")], id: "A5A16B83-3EEF-4F3C-A6D1-E3592A3B1052")]
                                 
                                 */
  
                                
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
                            
                            
                            
                            /// 1.  lenta
                            VStack(alignment: .center) {
                                viewModel.tapBar(sizeFrame: 30, size: 25, iconS: "photo.on.rectangle.angled", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                    
                                    
                                    
                                    viewModel.canLoadMorePosts = true // пагинац
                                    viewModel.lastDocumentGoal = nil // пагинац
                                    viewModel.lastDocumentAction = nil // пагинац
                                    
                                    print("tap 1")
                                    
                                    isLoading = true

                                    var completedRequests = 0
                                    let totalRequests = 2

                                    // Первый запрос
                                    //MARK: посты цели и достижения загрузка
                                    viewModel.getAllPosts(typePostDocument: "postAchivementsData") { allPosts, lastDocument in
                                        print("Всего постов: postAchivementsData = \(allPosts.count)штук")
                                        viewModel.arrayPostGoalAndAchievement = allPosts
                                        
                                        for post in allPosts {
                                            print("Заголовок: поста postAchivementsData = \(post.titlePost)")
                                        }
                                        
                                        if let lastDoc = lastDocument {
                                            print("Последний документ для пагинации: \(lastDoc)")
                                        }
                                        
                                        completedRequests += 1
                                        checkAllCompleted()
                                    }

                                    // Второй запрос
                                    //MARK: посты событий в городе - загрузка
                                    viewModel.getAllPosts(typePostDocument: "postActionsData") { allPosts, lastDocument in
                                        print("Всего постов: postActionsData = \(allPosts.count)штук")
                                        viewModel.arrayActionsPost = allPosts
                                        
                                        for post in allPosts {
                                            print("Заголовок: поста postActionsData = \(post.titlePost)")
                                        }
                                        
                                        if let lastDoc = lastDocument {
                                            print("Последний документ для пагинации: \(lastDoc)")
                                        }
                                        
                                        completedRequests += 1
                                        checkAllCompleted()
                                    }

                                    func checkAllCompleted() {
                                        if completedRequests == totalRequests {
                                            DispatchQueue.main.async {
                                                print("💀💀💀💀💀💀💀💀вызов части кода где меняем экран на LentaMainView")
                                                router.navigateTo(.LentaMainView)
                                                isLoading = false
                                            }
                                        }
                                    }
                                    
                                }
                                Text("Лента")
                                    .font(.system(size: 12))
                            }
                            .frame(maxWidth: .infinity) // Растягиваем на всю доступную ширину
                            .offset(y: -7)
                            
                            
                            
                            
                            /// 2. Чаты
                            VStack(alignment: .center) {
                                
                           
                               
                                
                                viewModel.tapBar(
                                    sizeFrame: 30,
                                    size: 25,
                                    iconS: viewModel.newMessageIcon,
                                    collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG,
                                    collorBack: .clear
                                ) {
                                    print("🎯 Нажата кнопка чатов")
                                    print("   - Текущая иконка: \(viewModel.newMessageIcon)")
                                    print("   - Есть новые сообщения: \(viewModel.newMessageIcon == "message.badge.filled.fill")")
                                    
                                    
                                    
                                    
                                    
                                    // 1. Сбрасываем иконку при переходе в чаты
                                    viewModel.resetMessageIcon()
                                    
                                    // 2. Запрос разрешения на уведомления
                                    requestNotificationPermission()
                                    
                                    // 3. Загрузка данных
                                    viewModel.loadLastMessageTimestamps()
                                    
                                    if !viewModel.myidProffile.isEmpty {
                                       // viewModel.loadUserChats()
                                    }
                                    
                                    // 4. Переход на экран чатов
                                    // + требование на разблокировку экрана
                                    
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
                            
                           
                            
                            
                            /// 3. Центральная кнопка
                            VStack(alignment: .center) {
                                Button(action: {
                                    print("добавить ячейку")
                                    
                                    
                                    if  self.showCountry == false {
                                        
                                        self.showCustomAlert = true
                                        
                                    } else {
                                        
                                        //обнуляю параметры внутри формы
                                        photoImage  = UIImage(named: "1007") ?? UIImage()
                                        text11 = ""
                                        text22 = ""
                                        text33 = ""
                                        text44 = ""
                                        
                                        self.showCustomAlertCountry = true
                                    }
                                    
                                    
                                    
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
                            
                            /// 4. Поиск
                            VStack(alignment: .center) {
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "magnifyingglass", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                    print("tap 3")
                                    router.navigateTo(.SearchScreen)
                                }
                                Text("Поиск")
                                    .font(.system(size: 12))
                            }
                            .frame(maxWidth: .infinity)
                            .offset(y: -7)
                            
                            
                            /// 5. Настройки
                            VStack(alignment: .center) {
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "gearshape.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
                                    
                                    // ВНИМАНИЕ ❌
                                    
                                    // проверка - установлен ли вообще на телефоне пароль на экран блокировки - закомментировал в учебных целях - нужно расскоментить чтобы работало
                                    
                                    if checkScreenLockExists() {
                                        print("✅ экран блокировки настроен")
                                        self.router.navigateTo(.SettingScreen)
                                    } else {
                                        print("⚠️ внимание! На телефоне нет пароля!")
                                        // алерт или блокируем доступ
                                        self.router.navigateTo(.FirstScrin)
                                    }
                                   
                                    
                                 //   self.router.navigateTo(.SettingScreen)
                                    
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
                    
                    
                    //  onBoadr_Alert 3
                    if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                       alerts.count > 3,
                       alerts[3] == false {

                        CustomAlertViewOnboard(
                            imageName: "RectangleBotttomCenter",
                            text: "Добавить ячейку\n(профессии / путешествия / хобби)\nв зависимости от выбранной \nвкладки выше над ячейками.\n",
                            width: 255,
                            height: 110,
                            onDismiss: {
                                isVisible_3 = false
                                
                                // Получаю, изменяю и сохраняю массив
                                           if var updatedAlerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                                              updatedAlerts.count > 0 {
                                               updatedAlerts[3] = true
                                               UserDefaults.standard.set(updatedAlerts, forKey: "key_1_enter")
                                           }
                                
                                print("тап по алерту 3")
                            })
                        .zIndex(2001)
                        .opacity(isVisible_3 ? 1 : 0)
                        .animation(.easeInOut(duration: 0.2), value: isVisible_3)
                        .offset(x: 0, y: -100)
                    }
                    
                    
                }
                .frame(height: 80)
                .padding(.bottom, -10)
                .zIndex(1)
                .onAppear(){
                    if !viewModel.myidProffile.isEmpty {
                       // viewModel.loadUserChats() // загружаю чаты сразу
                    }
                }
                
                //                Spacer()
                
                
            } .ignoresSafeArea()
                .padding(.top, 65)
                .onAppear() {
                    UserDefaults.standard.set("8137tr8gf", forKey: "kkr15")
                }
            
            
            ///_ ЭКРАН  НАСТРОЙКА ПАРАМЕТРОВ  ЯЧЕЙКИ
                .overlay(
                    Group {
                        
                        if showSETCollorView2 {
                            ZStack{
                                
                                Rectangle()
                                    .fill(Color.gray.opacity(0))
                                    .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
                                    .ignoresSafeArea()
                                    .cornerRadius(5)
                                    .onTapGesture {
                                        generator2.prepare()
                                        generator2.impactOccurred()
                                        withAnimation(.easeInOut(duration: 3)) {
                                            showSETCollorView2 = false
                                        }
                                    }
                                
                                ScrollView{
                                    
                                    ZStack{
                                        //фон общий
                                        Rectangle()
                                            .fill(Color.white.opacity(0))
                                            .ignoresSafeArea()
                                            .cornerRadius(35)
                                            .frame(width: UIScreen.main.bounds.width - 35, height: UIScreen.main.bounds.height * 1.5)
                                        
                                        ZStack{
                                            // карточки фон
                                            Rectangle()
                                                .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBackG)
                                                .cornerRadius(35)
                                                .frame(width: UIScreen.main.bounds.width - 30, height: 375)
                                            
                                            VStack{
                                                
                                                VStack(spacing: 20) {
                                                    
                                                    HStack{
                                                        Button(action: {
                                                            print("кнопка назад")
                                                            showSETCollorView2 = false
                                                        }) {
                                                            HStack(spacing: 4) {
                                                                Image(systemName: "chevron.left")
                                                                    .font(.system(size: 17, weight: .semibold))
                                                                Text("Назад")
                                                                    .font(.system(size: 17))
                                                            }
                                                            .foregroundColor(.black)
                                                        }
                                                        
                                                        Spacer()
                                                        
                                                        Text("Изменить")
                                                            .font(.headline)
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                                        
                                                        Spacer()
                                                        
                                                        Text("0000000")
                                                            .font(.headline)
                                                            .foregroundColor(.clear)
                                                        
                                                    }
                                                    .padding(.horizontal, 18)
                                                    .padding(.vertical, 15)
                                                    
                                                    
                                                    VStack {
                                                        TextEditor(text: $textChangeTitle)
                                                            .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                                            .font(.system(size: 18, weight: .heavy))
                                                            .scrollContentBackground(.hidden)
                                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                                            .cornerRadius(10)
                                                            .focused($fieldFocuse1)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 20)
                                                                    .stroke(fieldFocuse1 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                                            )
                                                            .animation(.easeInOut(duration: 0.2), value: fieldFocuse1)
                                                    }
                                                    .fixedSize(horizontal: false, vertical: true)
                                                    .padding(.horizontal, 10)
                                                    .padding(.top, 20)
                                                    
                                                    VStack {
                                                        TextEditor(text: $textChangeDescrip)
                                                            .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                                            .font(.system(size: 16, weight: .regular))
                                                            .scrollContentBackground(.hidden)
                                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                                            .cornerRadius(10)
                                                            .focused($fieldFocuse2)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 20)
                                                                    .stroke(fieldFocuse2 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                                            )
                                                            .animation(.easeInOut(duration: 0.2), value: fieldFocuse2)
                                                    }
                                                    .fixedSize(horizontal: false, vertical: true) // ← Ключевое изменение!
                                                    .padding(.horizontal, 10)
                                                    .padding(.top, 20)
                                                    
                                                    
                                                }
                                                .padding(.top, 15)
                                                .onAppear(){
                                                    self.textChangeTitle = cellDataLocal2[0]
                                                    self.textChangeDescrip = cellDataLocal2[2]
                                                }
                                                
                                                ZStack{
                                                    // фон под кружки
                                                    Rectangle()
                                                        .fill(Color.gray.opacity(0.7))
                                                        .cornerRadius(35)
                                                        .frame(width: UIScreen.main.bounds.width - 60, height: 40)
                                                    
                                                    let w: CGFloat = 23
                                                    
                                                    /// набор цветов
                                                    HStack{
                                                        Rectangle().fill(Color.red).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - red")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "red", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.orange).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - orange")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "orange", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.yellow).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - yellow")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "yellow", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.green).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - green")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "green", id: cellID)
                                                            
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.blue).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - blue")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "blue", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.purple).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - purple")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "purple", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.pink).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - pink")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "pink", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.gray).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - gray")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "gray", id: cellID)
                                                        }
                                                        Spacer()
                                                        Rectangle().fill(Color.cyan).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - cyan")
                                                            self.viewModel.redactCellColorFirstScreen(newcollor: "cyan", id: cellID)
                                                        }
                                                        
                                                    }
                                                    .frame(width: UIScreen.main.bounds.width - 70)
                                                }
                                                .padding(.top, 15)
                                                
                                                
                                                // слайдер---------------------------------------------------------⬇︎
                                                Slider(
                                                    value: $localOpacity,
                                                    in: 0.1...1.0,
                                                    step: 0.01,
                                                    onEditingChanged: { editing in
                                                        
                                                        viewModel.redactCellOpacitiFirstScreen(newOpacity: localOpacity, id: cellID)
                                                    }
                                                )
                                                .frame(width: UIScreen.main.bounds.width - 60)
                                                .accentColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertSliderNull)
                                                .tint(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertSliderFull)
                                                .onAppear {
                                                    
                                                    localOpacity = mainCell_value
                                                }
                                                .onChange(of: localOpacity) { newValue in
                                                    
                                                    viewModel.redactCellOpacitiFirstScreen(newOpacity: localOpacity, id: cellID)
                                                }
                                                // слайдер---------------------------------------------------------⬆︎
                                                
                                                
                                                
                                                HStack{
                                                    Button(action: {
                                                        print("нажал - Удалить ячейку")
                                                        
                                                        viewModel.removeCell(id: cellDataLocal2[1])
                                                        showSETCollorView2.toggle()
                                                        viewModel.updateCellAllInfo(completion: { }) // сохранил изменения на fb
                                                        
                                                    }, label: {
                                                        Text("Удалить ячейку")
                                                            .frame(height: 35)
                                                            .font(.system(size: 16, weight: .bold, design: .default))
                                                            .background(Color.clear)
                                                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                                            .cornerRadius(15)
                                                        
                                                    })
                                                    .padding()
                                                    
                                                    Spacer()
                                                    
                                                    Button(action: {
                                                        print("нажал - OK ячейку")
                                                        
                                                        // заменил данные в локальном хранилище
                                                        self.viewModel.redactCellTitle_Discription_FirstScreen(newTitle: textChangeTitle, newDiscription: textChangeDescrip, id: cellID)
                                                        
                                                        
                                                        
                                                        // обновление cellAllInfo на FIRE--BASE
                                                        viewModel.updateCellAllInfo(completion: { })
                                                        showSETCollorView2.toggle()
                                                        
                                                    }, label: {
                                                        Text("Сохранить")
                                                            .frame(width: 115, height: 35)
                                                            .font(.system(size: 16, weight: .bold, design: .default))
                                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                                            .cornerRadius(15)
                                                    })
                                                    .padding()
                                                }
                                                .padding(.bottom, 15)
                                            }
                                            
                                            .frame(width: UIScreen.main.bounds.width - 40)
                                            
                                        }//zstack
                                        .padding(.top, -100)
                                        
                                    }
                                    
                                }.scrollIndicators(.hidden)
                            }
                            .transition(.move(edge: .bottom)) // Плавное появление снизу
                            .zIndex(1)
                            
                        }
                    }
                )
            
            /// АЛЕРТ ДОБАВИТЬ КАРТОЧКУ
            if showCustomAlert {
                ZStack{
                    
                    //фон
                    Rectangle()
                        .fill(Color.black.opacity(0.13))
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
                            Text("Добавить \(typeScill)")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            TextField("Название", text: $text1)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                               
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                                )
                             
                            TextEditor(text: $text2)
                                .frame(minHeight: 50, maxHeight: 300)
                                .font(.system(size: 16))
                                .scrollContentBackground(.hidden) // Убираем стандартный фон
//                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                                )
                            
                            HStack(spacing: 20) {
                                Button("Отмена") {
                                    showCustomAlert = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.clear)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                .cornerRadius(10)
                                
                                Button("Сохранить") {
                                    print("добавляю карточку работы---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------")
                                    
                                    viewModel.addCard(title: text1, description: text2, type: typeCard)
                                    
                                    // добавить проверку на плохие слова
                                    
                                    showCustomAlert = false
                                    viewModel.udateSearchKeys()
                                    
                                    viewModel.updateCellAllInfo(completion: { }) // сохранил изменения на fb
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                .cornerRadius(10)
                            }
                            .padding(.horizontal)
                        }
                        .padding()
                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBackG)
                        .cornerRadius(15)
                        .shadow(radius: 10)
                        .frame(width: 340)
                        
                        
                    }
                    .padding(.top, 0)
                    
                    
                }//.offset(y: -UIScreen.main.bounds.height / 1.8 )
                
            }
            
            
            /// АЛЕРТ -  редактировать страну firstScrin
    /*        if showAlertReadactCounry {
                            ZStack{
                                
                                
                                
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
                                    .ignoresSafeArea()
                                    .cornerRadius(5)
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            showAlertReadactCounry = false
                                        }
                                    }
                                
                                ScrollView(.vertical) {
                                    
                                    ZStack{
                                        //фон общий
                                        Rectangle()
                                            .fill(Color.white.opacity(0))
                                            .ignoresSafeArea()
                                            .cornerRadius(35)
                                            .frame(width: UIScreen.main.bounds.width - 35, height: UIScreen.main.bounds.height * 1.5)
                                        
                                        
                                        ZStack{
                                            // карточки фон
                                            Rectangle()
                                                .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBackG)
                                                .cornerRadius(35)
                                                .frame(width: UIScreen.main.bounds.width - 30, height: 375)
                                        
                                        
                                        VStack(spacing: 20) {
                                            //      Color.orange.opacity(0.6)
                                            Text("Редактировать описание")
                                                .font(.headline)
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                            
                                            
                                            
                                            
                                            VStack {
                                                TextEditor(text: $text11)
                                                    .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                                    .font(.system(size: 18, weight: .heavy))
                                                    .scrollContentBackground(.hidden)
                                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                                    .cornerRadius(10)
                                                    .focused($fieldFocuse1)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 20)
                                                            .stroke(fieldFocuse1 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                                    )
                                                    .animation(.easeInOut(duration: 0.2), value: fieldFocuse1)
                                            }
                                            .fixedSize(horizontal: false, vertical: true)
                                            .padding(.horizontal, 10)
                                            .padding(.top, 20)
                                            
                                            VStack {
                                                TextEditor(text: $text22)
                                                    .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                                    .font(.system(size: 18, weight: .heavy))
                                                    .scrollContentBackground(.hidden)
                                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                                    .cornerRadius(10)
                                                    .focused($fieldFocuse1)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 20)
                                                            .stroke(fieldFocuse1 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                                    )
                                                    .animation(.easeInOut(duration: 0.2), value: fieldFocuse1)
                                            }
                                            .fixedSize(horizontal: false, vertical: true)
                                            .padding(.horizontal, 10)
                                            .padding(.top, 20)
                                            
                                            
                                            Button("Удалить страну \(self.textNew11) ?", role: .destructive) {
                                                showAlertReadactCounry = false
                                                print("tap on country = \(self.idLocate)")
                                                tapDeleteCountry = true
                                                
                                            }
                                            
                                            
                                            //MARK: загрузка в облако фото
                                            //
                                            //                            ZStack{
                                            //
                                            //                                if let image = photoImage {
                                            //
                                            //                                        Image(uiImage: image)
                                            //                                            .resizable()
                                            //                                            .aspectRatio(contentMode: .fill)
                                            //                                            .frame(width: UIScreen.main.bounds.width - 50, height: 200)
                                            //                                            .clipShape(RoundedRectangle(cornerRadius: 20))
                                            //                                            .contentShape(Rectangle())
                                            //                                            .onTapGesture {
                                            //                                                print("Нажал - добавить фото")
                                            //                                                PHPhotoLibrary.requestAuthorization { status in
                                            //                                                    DispatchQueue.main.async {
                                            //                                                        switch status {
                                            //                                                        case .authorized, .limited:
                                            //                                                            isPhotoPickerPresented = true
                                            //                                                        case .denied:
                                            //                                                            print("добавь аллерт тут")
                                            //                                                        default:
                                            //                                                            print("Доступ не предоставлен")
                                            //                                                        }
                                            //                                                    }
                                            //                                                }
                                            //                                            }
                                            //                                            .photosPicker(isPresented: $isPhotoPickerPresented,
                                            //                                                          selection: $selectedPhoto,
                                            //                                                          matching: .images)
                                            //                                            .onChange(of: selectedPhoto) { newItem in
                                            //                                                Task {
                                            //                                                    if let image = await loadImage(from: newItem) {
                                            //                                                        // Обработка выбранного изображения
                                            //
                                            //                                                        photoImage = image
                                            //
                                            //                                                    }
                                            //                                                }
                                            //                                            }
                                            //
                                            //                                } else {
                                            //                                    Image("1007")
                                            //                                        .resizable()
                                            //                                        .aspectRatio(contentMode: .fill)
                                            //                                        .frame(width: UIScreen.main.bounds.width - 50, height: 200)
                                            //                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                            //                                        .contentShape(Rectangle())
                                            //                                        .onTapGesture {
                                            //                                            print("Нажал - добавить фото")
                                            //                                            PHPhotoLibrary.requestAuthorization { status in
                                            //                                                DispatchQueue.main.async {
                                            //                                                    switch status {
                                            //                                                    case .authorized, .limited:
                                            //                                                        isPhotoPickerPresented = true
                                            //                                                    case .denied:
                                            //                                                        print("добавь аллерт тут")
                                            //                                                    default:
                                            //                                                        print("Доступ не предоставлен")
                                            //                                                    }
                                            //                                                }
                                            //                                            }
                                            //                                        }
                                            //                                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                            //                                                      selection: $selectedPhoto,
                                            //                                                      matching: .images)
                                            //                                        .onChange(of: selectedPhoto) { newItem in
                                            //                                            Task {
                                            //                                                if let image = await loadImage(from: newItem) {
                                            //                                                    // Обработка выбранного изображения
                                            //
                                            //                                                    self.photoImage = image
                                            //
                                            //                                                }
                                            //                                            }
                                            //                                        }
                                            //                                }
                                            //                            }
                                            //
                                            
                                            HStack(spacing: 20) {
                                                Button("Отмена") {
                                                    showAlertReadactCounry = false
                                                }
                                                .frame(maxWidth: .infinity)
                                                .padding()
                                                .background(Color.clear)
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                                .cornerRadius(10)
                                                
                                                Button("Сохранить") {
                                                    
                                                    print("")
                                                    viewModel.udateSearchKeys()
                                                    /// 1 сохранить фото в яндекс
                                                    
                                                    //     storage.uploadImage( self.photoImage ??  UIImage(), userId: viewModel.myidProffile) { result in
                                                    
                                                    //    switch result {
                                                    
                                                    //   case .success(let url):
                                                    DispatchQueue.main.async {
                                                        
                                                        if let index = viewModel.userLocalesInfo.arrayLocateInfo.firstIndex(where: { $0.id == self.idLocate }) {
                                                            // Создаем копию элемента с обновленными данными
                                                            var updatedLocation = viewModel.userLocalesInfo.arrayLocateInfo[index]
                                                            updatedLocation.country = text11
                                                            updatedLocation.comment1 = text22
                                                            
                                                            // Заменяем элемент в массиве
                                                            viewModel.userLocalesInfo.arrayLocateInfo[index] = updatedLocation
                                                            
                                                            // Обновляем данные (если нужно сохранить в базу/хранилище)
                                                            viewModel.updateUserDataLocatesUser {
                                                                print("Данные успешно обновлены")
                                                            }
                                                        } else {
                                                            print("Элемент с id \(self.idLocate) не найден")
                                                        }
                                                        
                                                        ///// обновил внутренние данные / вышел
                                                        
                                                        //     viewModel.updateUserDataLocatesUser { showAlertReadactCounry = false } // обновил внутренние данные / вышел
                                                        
                                                        /// сохранил изменения на fb
                                                        //  viewModel.updateCellAllInfo(completion: { })
                                                        showAlertReadactCounry = false
                                                    }
                                                    
                                                    //                                        case .failure(let error):
                                                    //                                            print("Ошибка загрузки в яндекс: \(error.localizedDescription)")
                                                    //                                        }
                                                    //                                    }
                                                    
                                                }
                                                .frame(maxWidth: .infinity)
                                                .padding()
                                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                                .cornerRadius(10)
                                                .onAppear {
                                                    text11 = textNew11
                                                    text22 = textNew22
                                                    
                                                }
                                            }
                                            .padding(.horizontal)
                                        }
                                        .frame(width: UIScreen.main.bounds.width - 40)
                                        
                                     
                                    }
                                        .padding(.top, -100)
                                }
                                    
                                }
                                .scrollIndicators(.hidden)
                                
                            }
                            .transition(.move(edge: .bottom)) // Плавное появление снизу
                            .zIndex(1)
                            
                        }
     */
            
          
            /// АЛЕРТ -  редактировать страну
            if showAlertReadactCounry {
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
                        .ignoresSafeArea()
                        .cornerRadius(5)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showAlertReadactCounry = false
                            }
                        }
                    
                    ZStack {
                        // Фон алерта
                        Rectangle()
                            .fill(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBackG)
                            .cornerRadius(35)
                            .frame(width: UIScreen.main.bounds.width - 30, height: 700)
                            .shadow(radius: 20)
                        
                        VStack(spacing: 0) {
                            
                            // Заголовок с кнопкой удаления
                            ZStack {
                                HStack {
                                    Text("Редактировать страну \(text11)")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                }
                                
                                HStack {
                                    Spacer()
                                    Button("", systemImage: "trash") {
                                        showAlertReadactCounry = false
                                        tapDeleteCountry = true
                                    }
                                    .foregroundStyle(Color.red)
                                    .font(.system(size: 20))
                                    .padding(.trailing, 15)
                                    .padding(.top, 10)
                                }
                            }
                            .frame(height: 50)
                            .padding(.top, 10)
                            
                            // Контент с возможностью скролла
                            ScrollView(.vertical, showsIndicators: false) {
                                VStack(spacing: 15) {
                                    
                                    // Фото страны
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Фотография страны")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black.opacity(0.7))
                                            .padding(.horizontal, 15)
                                        
                                        ZStack {
                                            if let image = photoImageEditCountry {
                                                Image(uiImage: image)
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                            } else {
                                                // Ищем страну и ее первое место
                                                if let country = viewModel.userLocalesInfo.arrayLocateInfo.first(where: { $0.id == idLocate }),
                                                   let firstPlace = country.place.first {
                                                    
                                                    // Проверяем loadedImages по ID места
                                                    if let existingImage = viewModel.loadedImages[firstPlace.idPlace] {
                                                        Image(uiImage: existingImage)
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fill)
                                                            .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                            .clipShape(RoundedRectangle(cornerRadius: 20))
                                                    } else {
                                                        // Фото еще не загружено
                                                        RoundedRectangle(cornerRadius: 20)
                                                            .fill(Color.gray.opacity(0.1))
                                                            .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                            .overlay(
                                                                Image(systemName: "photo")
                                                                    .font(.system(size: 40))
                                                                    .foregroundColor(.gray.opacity(0.5))
                                                            )
                                                    }
                                                } else {
                                                    // Страна не найдена
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .fill(Color.gray.opacity(0.1))
                                                        .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                        .overlay(
                                                            Image(systemName: "photo")
                                                                .font(.system(size: 40))
                                                                .foregroundColor(.gray.opacity(0.5))
                                                        )
                                                }
                                            }
                                            
                                            // Кнопка изменения фото
                                            VStack {
                                                Spacer()
                                                HStack {
                                                    Spacer()
                                                    Image(systemName: "camera.circle.fill")
                                                        .font(.system(size: 30))
                                                        .foregroundColor(.white)
                                                        .background(Circle().fill(Color.black.opacity(0.6)).frame(width: 40, height: 40))
                                                        .padding(10)
                                                }
                                            }
                                        }
                                        .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            print("Нажал - изменить фото страны")
                                            PHPhotoLibrary.requestAuthorization { status in
                                                DispatchQueue.main.async {
                                                    switch status {
                                                    case .authorized, .limited:
                                                        isPhotoPickerPresented = true
                                                    case .denied:
                                                        showSettingsAlert()
                                                    default:
                                                        print("Доступ не предоставлен")
                                                    }
                                                }
                                            }
                                        }
                                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                                      selection: $selectedPhoto,
                                                      matching: .images)
                                        .onChange(of: selectedPhoto) { newItem in
                                            Task {
                                                if let image = await loadImage(from: newItem) {
                                                    self.photoImageEditCountry = image
                                                }
                                            }
                                        }
                                    }
                                    .padding(.top, 5)
                                    
                                    // Название страны
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Название страны")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black.opacity(0.7))
                                            .padding(.horizontal, 15)
                                        
                                        TextEditor(text: $text11)
                                            .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 80)
                                            .font(.system(size: 18, weight: .bold))
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(12)
                                            .focused($fieldFocuse1)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(fieldFocuse1 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: fieldFocuse1)
                                            .padding(.horizontal, 10)
                                    }
                                    .padding(.top, 5)
                                    
                                    // Комментарий к стране
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Комментарий к стране")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black.opacity(0.7))
                                            .padding(.horizontal, 15)
                                        
                                        TextEditor(text: $text22)
                                            .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 120)
                                            .font(.system(size: 16, weight: .regular))
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(12)
                                            .focused($fieldFocuse1)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(fieldFocuse1 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: fieldFocuse1)
                                            .padding(.horizontal, 10)
                                    }
                                    .padding(.top, 5)
                                    
                                    Spacer(minLength: 20)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .frame(height: 520)
                            
                            // Кнопки внизу
                            HStack(spacing: 15) {
                                Button("Отмена") {
                                    showAlertReadactCounry = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.clear)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete, lineWidth: 1)
                                )
                                
                                Button("Сохранить") {
                                    print("Сохранение данных страны с возможным обновлением фото")
                                    
                                    isLoading = true
                                    
                                    if let imageToUpload = photoImageEditCountry {
                                        // Загружаем новое фото
                                        storage.uploadImage(imageToUpload, userId: viewModel.myidProffile) { result in
                                            DispatchQueue.main.async {
                                                switch result {
                                                case .success(let url):
                                                    // Обновляем данные страны с новым URL фото
                                                    if let index = viewModel.userLocalesInfo.arrayLocateInfo.firstIndex(where: { $0.id == self.idLocate }) {
                                                        var updatedLocation = viewModel.userLocalesInfo.arrayLocateInfo[index]
                                                        updatedLocation.country = text11
                                                        updatedLocation.comment1 = text22
                                                        
                                                        // Обновляем фото первого места
                                                        if !updatedLocation.place.isEmpty {
                                                            updatedLocation.place[0].url1 = url.absoluteString
                                                        }
                                                        
                                                        viewModel.userLocalesInfo.arrayLocateInfo[index] = updatedLocation
                                                        
                                                        viewModel.updateUserDataLocatesUser {
                                                            print("Данные страны с фото успешно обновлены")
                                                            isLoading = false
                                                            showAlertReadactCounry = false
                                                        }
                                                    }
                                                    
                                                case .failure(let error):
                                                    print("Ошибка загрузки фото: \(error.localizedDescription)")
                                                    // Сохраняем без фото
                                                    saveCountryWithoutPhotoUpdate()
                                                }
                                            }
                                        }
                                    } else {
                                        // Сохраняем без изменения фото
                                        saveCountryWithoutPhotoUpdate()
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                .cornerRadius(12)
                                .disabled(isLoading)
                            }
                            .padding(.horizontal, 15)
                            .padding(.bottom, 20)
                            .padding(.top, 5)
                        }
                        .frame(width: UIScreen.main.bounds.width - 40, height: 700)
                        .onAppear {
                            // Заполняем текущие данные страны при открытии алерта
                            if let country = viewModel.userLocalesInfo.arrayLocateInfo.first(where: { $0.id == idLocate }) {
                                text11 = country.country
                                text22 = country.comment1
                                
                                // Пытаемся загрузить текущее фото страны
                                if let firstPlace = country.place.first {
                                    // 1. Проверяем есть ли фото в loadedImages
                                    if let existingImage = viewModel.loadedImages[firstPlace.idPlace] {
                                        photoImageEditCountry = existingImage
                                        print("✅ Фото загружено из loadedImages")
                                    }
                                    // 2. Если фото не загружено, но есть URL
                                    else if !firstPlace.url1.isEmpty {
                                        print("🔄 Начинаю загрузку фото страны: \(firstPlace.url1)")
                                        
                                        // Проверка на дефолтное фото
                                        if firstPlace.url1 == "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/1EEB32E4-2BC3-4A6D-9B73-4FD4869A0E9D.jpg" {
                                            storage.downloadImage(photoUUID: firstPlace.url1, userId: "ShWOosv5KHeuyvGlBnrGInRGzFv2") { result in
                                                DispatchQueue.main.async {
                                                    switch result {
                                                    case .success(let image):
                                                        viewModel.loadedImages[firstPlace.idPlace] = image
                                                        self.photoImageEditCountry = image
                                                        print("✅ Дефолтное фото страны загружено")
                                                    case .failure(let error):
                                                        print("❌ Ошибка загрузки дефолтного фото: \(error.localizedDescription)")
                                                    }
                                                }
                                            }
                                        } else {
                                            storage.downloadImage(photoUUID: firstPlace.url1, userId: viewModel.myidProffile) { result in
                                                DispatchQueue.main.async {
                                                    switch result {
                                                    case .success(let image):
                                                        viewModel.loadedImages[firstPlace.idPlace] = image
                                                        self.photoImageEditCountry = image
                                                        print("✅ Фото страны загружено и сохранено")
                                                    case .failure(let error):
                                                        print("❌ Ошибка загрузки фото страны: \(error.localizedDescription)")
                                                    }
                                                }
                                            }
                                        }
                                    } else {
                                        print("⚠️ У страны нет URL фото")
                                    }
                                } else {
                                    print("⚠️ У страны нет мест")
                                }
                            } else {
                                print("⚠️ Страна не найдена с id: \(idLocate)")
                            }
                        }
                    }
                }
                .transition(.move(edge: .bottom))
                .zIndex(1)
            }

         
            
            /// АЛЕРТ ДОБАВИТЬ СТРАНУ С ЛОКАЦИЕЙ
            if showCustomAlertCountry {
                ZStack{
                    
                    
                    Rectangle()
                        .fill(Color.black.opacity(0.13))
                        .frame(width: UIScreen.main.bounds.width - 10, height: UIScreen.main.bounds.height - 10)
                        .ignoresSafeArea()
                        .cornerRadius(5)
                        .blur(radius: 50)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showCustomAlertCountry = false
                            }
                        }
                    
                    ScrollView(.vertical) {
                        
                        Color.clear
                            .frame(height: 235)
                        
                        VStack(spacing: 20) {
                            Text("Добавить новую страну и место")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            // Страна
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Страна")
                                    .font(.caption)
                                    .foregroundColor(.black)
                                
                                TextField("", text: $text11)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
//                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.black.opacity(0.5), lineWidth: 1)
                                    )
                            }
                            
                            // Комментарий к стране
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Комментарий к стране")
                                    .font(.caption)
                                    .foregroundColor(.black)
                                
                                TextEditor(text: $text22)
                                    .frame(minHeight: 40, maxHeight: 150)
                                    .font(.system(size: 16))
                                    .scrollContentBackground(.hidden)
//                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.black.opacity(0.5), lineWidth: 1)
                                    )
                            }
                            
                            // Место / город
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Место / город")
                                    .font(.caption)
                                    .foregroundColor(.black)
                                
                                TextField("", text: $text33)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
//                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.black.opacity(0.5), lineWidth: 1)
                                    )
                            }
                            
                            // Комментарий к месту
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Комментарий к месту")
                                    .font(.caption)
                                    .foregroundColor(.black)
                                
                                TextEditor(text: $text44)
                                    .frame(minHeight: 40, maxHeight: 150)
                                    .font(.system(size: 16))
                                    .scrollContentBackground(.hidden)
//                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.black.opacity(0.5), lineWidth: 1)
                                    )
                            }
                            
                            Text("Фотография места")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            
                            //MARK: загрузка в облако фото
                            //
                            ZStack{
                                
                                if let image = photoImage {
                                    
                                    Image(uiImage: image)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: UIScreen.main.bounds.width - 50, height: 200)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            print("Нажал - добавить фото")
                                            PHPhotoLibrary.requestAuthorization { status in
                                                DispatchQueue.main.async {
                                                    switch status {
                                                    case .authorized, .limited:
                                                        isPhotoPickerPresented = true
                                                    case .denied:
                                                        print("💄добавь аллерт тут")
                                                        showSettingsAlert()
                                                    default:
                                                        print("Доступ не предоставлен")
                                                    }
                                                }
                                            }
                                        }
                                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                                      selection: $selectedPhoto,
                                                      matching: .images)
                                        .onChange(of: selectedPhoto) { newItem in
                                            Task {
                                                if let image = await loadImage(from: newItem) {
                                                    // Обработка выбранного изображения
                                                    
                                                    photoImage = image
                                                    
                                                }
                                            }
                                        }
                                    
                                } else {
                                    Image("1007") // ← дефолтная картинка
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: (UIScreen.main.bounds.width - 50) - 185, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .onTapGesture {
                                            print("Нажал - добавить фото для страны епта")
                                            PHPhotoLibrary.requestAuthorization { status in
                                                DispatchQueue.main.async {
                                                    switch status {
                                                    case .authorized, .limited:
                                                        isPhotoPickerPresented = true
                                                    case .denied:
                                                        print("👅добавь аллерт тут")
                                                        showSettingsAlert() // !!!
                                                    default:
                                                        print("Доступ не предоставлен")
                                                    }
                                                }
                                            }
                                        }
                                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                                      selection: $selectedPhoto,
                                                      matching: .images)
                                        .onChange(of: selectedPhoto) { newItem in
                                            Task {
                                                if let image = await loadImage(from: newItem) {
                                                    // Обработка выбранного изображения
                                                    
                                                    self.photoImage = image
                                                    
                                                }
                                            }
                                        }
                                }
                            }
                            //
                            
                            HStack(spacing: 20) {
                                Button("Отмена") {
                                    showCustomAlertCountry = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.clear)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                .cornerRadius(10)
                                
                                Button("Сохранить") {
                                    
                                    // 1 сохранить фото в яндекс
                                    
                                    storage.uploadImage( self.photoImage ??  UIImage(), userId: viewModel.myidProffile) { result in
                                        
                                        switch result {
                                            
                                        case .success(let url):
                                            DispatchQueue.main.async {
                                                
                                                ///добавил страну с местом - локально
                                                viewModel.userLocalesInfo.arrayLocateInfo.append(.init(
                                                    country: text11,
                                                    comment1: text22,
                                                    place: [place(place: text33,
                                                                  comment2: text44,
                                                                  url1: url.absoluteString,
                                                                  url2: "",
                                                                  idPlace: UUID().uuidString)],
                                                    
                                                    id: UUID().uuidString))
                                                
                                                
                                                print("🫦🫦🫦🫦вот тот самый url \(url.absoluteString)")
                                                
                                                ///// обновил внутренние данные / вышел
                                                
                                                viewModel.updateUserDataLocatesUser { showCustomAlertCountry = false } // обновил внутренние данные / вышел
                                                
                                                /// сохранил изменения на fb
                                                viewModel.updateCellAllInfo(completion: { })
                                            }
                                            
                                        case .failure(let error):
                                            print("Ошибка загрузки в яндекс: \(error.localizedDescription)")
                                        }
                                    }
                                    viewModel.udateSearchKeys()
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                .cornerRadius(10)
                            }
                            .padding(.horizontal)
                        }
                        .padding()
                        .background(Color.white.opacity(0.995))
                        .cornerRadius(15)
                        .shadow(radius: 10)
                        .frame(width: UIScreen.main.bounds.width - 40)
                        
                        Color.clear
                            .frame(height: 435)
                    }
                    .padding(.top, 0)
                    .onAppear {
                                   // Заполняем текущие данные страны при открытии алерта
                                   if let country = viewModel.userLocalesInfo.arrayLocateInfo.first(where: { $0.id == idLocate }) {
                                       text11 = country.country
                                       text22 = country.comment1
                                       
                                       // Пытаемся загрузить текущее фото страны
                                       if let firstPlace = country.place.first,
                                          let existingImage = viewModel.loadedImages[firstPlace.idPlace] {
                                           // Фото уже в loadedImages - используем его
                                           photoImage = existingImage
                                       } else if let firstPlace = country.place.first,
                                                 !firstPlace.url1.isEmpty {
                                           // Фото не в loadedImages, но есть URL - грузим как в оригинальном коде
                                           // Используем ту же логику, что в FirstScrin
                                           storage.downloadImage(photoUUID: firstPlace.url1, userId: viewModel.myidProffile) { result in
                                               DispatchQueue.main.async {
                                                   switch result {
                                                   case .success(let image):
                                                       // Сохраняем в loadedImages и в photoImage
                                                       viewModel.loadedImages[firstPlace.idPlace] = image
                                                       self.photoImage = image
                                                   case .failure(let error):
                                                       print("Ошибка загрузки фото страны: \(error.localizedDescription)")
                                                   }
                                               }
                                           }
                                       }
                                   }
                               }
                }
                
            }
            
            
            /// если есть сообщение от разработчика - показать алерт с ним
            if !viewModel.alertShowMessageForAllUsers.isEmpty {
                if viewModel.alertShowMessageForAllUsers.count > 1 {
                    
                   
                    
                    let fifteenHoursInSeconds: TimeInterval = 10 * 60 * 60 // выдаю сообщение раз в 10 часов
                    let lastShownTime = UserDefaults.standard.double(forKey: "dateLastShowAlertForAllUsers")
                    
                    // Если алерт никогда не показывался (0) или прошло больше 15 часов
                    if lastShownTime == 0 || lastShownTime < Date().timeIntervalSince1970 - fifteenHoursInSeconds {
                        
                        let appInfo = getAppVersionInfo()
                        
                        
                        if appInfo[0] != viewModel.alertShowMessageForAllUsers[1]  { // поставить != и логика будет - если версия отличается от послежнего релиза - то показать сообщение - алерт
                            // то есть в fire-base всегда нужно следить за втором элментом массива
                            // теперь можно показывать алерт всем пользователям кто не обновлен а также временно показать любой аллерт абсоютно всем юзерам
                            
                            ZStack {
                                // Фон
                                Rectangle()
                                    .fill(Color.black.opacity(0.13))
                                    .frame(width: UIScreen.main.bounds.width - 10, height: UIScreen.main.bounds.height - 10)
                                    .ignoresSafeArea()
                                    .cornerRadius(5)
                                    .blur(radius: 50)
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            viewModel.alertShowMessageForAllUsers = [""]
                                        }
                                    }
                                
                                ScrollView(.vertical) {
                                    Color.clear
                                        .frame(height: 300)
                                    
                                    VStack(spacing: 20) {
                                        // Безопасно берем первый элемент массива (если он есть)
                                        Text(viewModel.alertShowMessageForAllUsers.first ?? "")
                                            .font(.headline)
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                        
                                        HStack(spacing: 20) {
                                            Button("Окей") {
                                                print(" 😝 \(viewModel.alertShowMessageForAllUsers)")
                                                print("☢️Версия: \(appInfo[0]), ☢️Сборка: \(appInfo[1])") // ☢️Версия: 1.1.0, ☢️Сборка: 1
                                                // Сохраняем время последнего показа
                                                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "dateLastShowAlertForAllUsers")
                                                // Очищаем сообщения
                                                viewModel.alertShowMessageForAllUsers = [""]
                                            }
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(Color.clear)
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                            .cornerRadius(10)
                                        }
                                        .padding(.horizontal)
                                    }
                                    .padding()
                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBackG)
                                    .cornerRadius(15)
                                    .shadow(radius: 10)
                                    .frame(width: UIScreen.main.bounds.width - 80)
                                }
                                .padding(.top, 0)
                            }
                        }
                    }
                }
                
            }
                
            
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
                                    
                                    Button("Отправить 🚨") {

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
                       //         print("скрол вниз11")
                                
                                if value.translation.height > 100 {
                    //                print("скрол вниз22")
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            }
                    )
                }
                .animation(.easeInOut(duration: 0.3), value: sendShowComplaint)
            }
                
           
            }
        .onAppear(){
            if countLoad < 1 {
                print(" 1️⃣ раз ! 1️⃣ раз ! 1️⃣ раз ! 1️⃣ раз ! 1️⃣ раз ! 1️⃣ раз ! 1️⃣ раз !  ЗАПУСКАЕМ ПРИ ЗАГРУЗКЕ ПРИЛОЖЕНИЯ ")
                viewModel.launchApp() // одно место в приложении
                countLoad += 1
            }
            
            
            // Проверяем, нужно ли открыть конкретный чат из push
               if let chatId = UserDefaults.standard.string(forKey: "pendingChatUpdate") {
                   print("🚀 Открываем чат из push: \(chatId)")
                   
                   // Логика определения собеседника из chatId
                   let participants = chatId.split(separator: "_").map(String.init)
                   if participants.count == 2 {
                       let otherUserId = participants.first { $0 != viewModel.myidProffile } ?? participants[0]
                       viewModel.idUserhats = otherUserId
                       
                       // Переходим сразу в чат
                      // DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                           router.navigateTo(.Chats)
                      // }
                       
                       // Очищаем флаг
                       UserDefaults.standard.removeObject(forKey: "pendingChatUpdate")
                   }
               }
            
            
            
        }
        
        
        .alert("Нет доступа к галерее", isPresented: $showAlertPhoto) {
            Button("Отмена", role: .cancel) {
                showAlertPhoto = false
            }
                    Button("Настройки") {
                        // Переход в настройки
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                } message: {
                    Text("Разрешите доступ к фото в настройках телефона")
                }
       
 
            .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .ignoresSafeArea()
            .onAppear(){
              
                // Проверяем, запрашивали ли уже разрешения
                   let hasRequested = UserDefaults.standard.bool(forKey: "hasRequestedNotifications")
                   if !hasRequested {
                       // Ждем немного, чтобы пользователь увидел интерфейс
                       DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                           requestNotificationPermissions()
                       }
                   } else {
                       // Если уже запрашивали, просто проверяем текущий статус
                       UNUserNotificationCenter.current().getNotificationSettings { settings in
                           if settings.authorizationStatus == .authorized {
                               // Регистрируем для удаленных уведомлений
                               DispatchQueue.main.async {
                                   UIApplication.shared.registerForRemoteNotifications()
                               }
                           }
                       }
                   }
               
                      
                
            }
            
                
            
          
        
    }
        
    // СБОРКА И ВЕРСИЯ ПРОЕКТА
    func getAppVersionInfo() -> [String] {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return [version, build]
    }
    
    
    
    // Вспомогательная функция для сохранения без изменения фото
    private func saveCountryWithoutPhotoUpdate() {
        if let index = viewModel.userLocalesInfo.arrayLocateInfo.firstIndex(where: { $0.id == self.idLocate }) {
            var updatedLocation = viewModel.userLocalesInfo.arrayLocateInfo[index]
            updatedLocation.country = text11
            updatedLocation.comment1 = text22
            
            viewModel.userLocalesInfo.arrayLocateInfo[index] = updatedLocation
            
            viewModel.updateUserDataLocatesUser {
                print("Данные страны успешно обновлены (без изменения фото)")
                isLoading = false
                showAlertReadactCounry = false
            }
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
    
    /// Запрос разрешения на доступ к галерее
    private func requestPhotoLibraryPermission() {
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    isPhotoPickerPresented = true
                case .denied:
                    showSettingsAlert()
                default:
                    print("Доступ не предоставлен")
                }
            }
        }
    }
    
    /// Загрузка выбранного изображения
    func loadImage(from item: PhotosPickerItem?) async -> UIImage? {
        guard let item = item else { return nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: data)
    }
    
    /// Обработка выбранного фото в пикере
    private func handleSelectedImage(_ image: UIImage, completion: @escaping() -> Void){
        
        if self.showCountry == true {
            print(" нет даных для обновления аватарки ")
            
        } else {
            
            self.avatarImage = image // ложное обновление фото  (локальное)
            
            storage.uploadImage(image, userId: viewModel.myidProffile) { result in
                
                switch result {
                    
                case .success(let url):
                    DispatchQueue.main.async {
                        
                        viewModel.userProfile.avatar = url.absoluteString // обновил данные локально
                        
                        
                        
                        viewModel.updateUserData {                        // обновил данные на F-B
                            print("Фото успешно обновлено")
                            // обновить ui внутри асинк ↓
                            viewModel.seett(yandex_id: UserDefaults.standard.string(forKey: "myUIDprofile") ?? viewModel.myidProffile) {
                                print("данные снова обновлены")
                                
                                /// обновляю ссылки на аватарку в постах юзера
                                Task {
                                    let result1 = await viewModel.upDateLincPostAvatarImage(typeDocument: "postAchivementsData")
                                    print("Результат 1: \(result1)")
                                    
                                    // тут такое дело что в loadedImagesAvatarChats я загружаю фото аватарок и когда загружаю посты целей и когда гружу посты событий, поэтому достаточно поменять ссылку на актуальное фото в постах целей и из-этого же loadedImagesAvatarChats словаря можно пользоваться картинками в постах событий
                                    
                                    
                                 //   let result2 = await viewModel.upDateLincPostAvatarImage(typeDocument: "postActionsData")
                                  //  print("Результат 2: \(result2)")
                                    
                                }
                            }
                        }
                    }
                    
                case .failure(let error):
                    print("Ошибка загрузки: \(error.localizedDescription)")
                }
            }
        }
        completion()
    }
    
    /// Показать алерт с предложением открыть настройки
    func showSettingsAlert() {
        // алерт с переходом в настройки
       // print("🍅🍅🍅нет разрешения на фото!!!")
        showAlertPhoto = true
    }
    
    
    
    //уведомления
    private func requestNotificationPermissions() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .notDetermined:
                    // Показываем запрос
                    self.requestAuthorization()
                case .denied, .ephemeral, .provisional:
                    // Пользователь отказал - можно показать алерт с предложением перейти в настройки
                    self.showNotificationDeniedAlert()
                case .authorized:
                    print("✅ Уведомления уже разрешены")
                    // Можно сразу зарегистрировать для удаленных уведомлений
                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                @unknown default:
                    break
                }
            }
        }
    }

    private func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge, .providesAppNotificationSettings]
        ) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Разрешение на уведомления получено")
                    
                    // Регистрируем для удаленных уведомлений
                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                    
                    // Сохраняем флаг, что запрашивали
                    UserDefaults.standard.set(true, forKey: "hasRequestedNotifications")
                    
                } else if let error = error {
                    print("❌ Ошибка: \(error.localizedDescription)")
                } else {
                    print("⚠️ Пользователь отказался от уведомлений")
                    self.showNotificationDeniedAlert()
                }
            }
        }
    }

    private func showNotificationDeniedAlert() {
        let alert = UIAlertController(
            title: "Уведомления отключены",
            message: "Включите уведомления в настройках, чтобы получать сообщения о новых сообщениях",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Настройки", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        // Показываем алерт
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(alert, animated: true)
        }
    }

    
    // проверка - установлен ли вообще на телефоне пароль на экран блокировки
    func checkScreenLockExists() -> Bool {
        let context = LAContext()
        var error: NSError?
        
        // Проверяем, настроена ли защита экрана (пароль, Face ID, Touch ID)
        return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }
    
  
    
    
    
    
}



struct CustomAlertViewOnboard: View {
    let imageName: String
    let text: String
    let width: CGFloat
    let height: CGFloat
    let onDismiss: (() -> Void)?
    
    var body: some View {
        
        
        ZStack {
            Image(imageName)
                .resizable()
                .frame(width: width, height: height)
                .onTapGesture {
                    onDismiss?()
                }
            
            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 5)
        }
    }
}




