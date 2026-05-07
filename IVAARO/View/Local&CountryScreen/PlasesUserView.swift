//
//  PlasesUserView.swift
//  IVAARO
//
//  Created by Evgeniy on 05.07.2025.
//

import Foundation
import SwiftUI

struct PlasesUserView: View {
  
    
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
    let storage = ObjectStorageYandex()
    
    @State  var  cellID: String
    @State var mainCell_value: Double = 0.2
    @State private var localOpacity: Double = 0.95
    
    @State var tapDeletePlace: Bool = false
    @State private var text11 = ""
    @State private var text22 = ""
    @State private var text33 = ""
    @State private var text44 = ""
    @State var nameCountry = ""
    @State private var idPlace: String = ""
    @State private var namePlace: String = ""
    @State private var countryPlace: String = ""
    // let columns = [GridItem(.fixed(200)), GridItem(.fixed(200))]
    let columns = [
        GridItem(.flexible(), spacing: 5), // Уменьшите spacing здесь
        GridItem(.flexible(), spacing: 5)
    ]
    
    @EnvironmentObject private var router: NavigationRouter
    @State private var showAlertPhoto: Bool = false
    
    var body: some View {
        
        ZStack{
            
            VStack{
            
                /// ВЕРХ ПАНЕЛЬ АВАТАРА
                HStack(alignment: .top, spacing: 15) {

                    if let image = viewModel.AlienAvatarImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .padding(.leading, 10)
                            .padding(.top, 35)
                    } else {
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 100, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 30))
                            .padding(.leading, 10)
                            .padding(.top, 35)
                    }
                    
                    // Текстовые поля - справа от аватарки
                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewModel.userProfileAlien.name)
                            .font(.system(size: 25, weight: .black))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(viewModel.userProfileAlien.profession)
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(viewModel.userProfileAlien.country)
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.top, 35)
                    .padding(.trailing, 10)
                }
                .frame(height: 130)
                .padding(.top, -40)
                
        
                
                /// ПАНЕЛЬ КНОПКИ НАЗАД
                HStack{
                    ZStack {
                        // Градиентный фон
                
                        Rectangle()
                            .cornerRadius(16)
                        
                            .frame(width: UIScreen.main.bounds.width - 20)
                            .frame(height: 50)
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barFont)
                        
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke((viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnBigEmptyBorder), lineWidth: 1)
                            )
                   
                        
                        
                        HStack(alignment: .center) {
                            Button(action: {
                                //MARK: кнопка назад
                                print("tap 1")
                                //MARK: кнопка назад
                                    print("tap 1")
                                router.navigateBack()
                                    
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 17, weight: .semibold))
                                    Text("Назад")
                                        .font(.system(size: 17))
                                }
                                .foregroundColor(.black)
                            }
                            .padding(.leading, 16)
                            
                            Spacer() // Это оттолкнет следующий элемент к центру
                            
                            Text("\(viewModel.nameCoutryPlace)")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textBlackForeAll)
                                .font(.system(size: 22, weight: .black))
                            
                            Spacer() // Это обеспечит симметричное пространство с обеих сторон текста
                            
                            // для баланса либо через zstack делать
                            Button(action: {}) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 17, weight: .semibold))
                                        .opacity(0)
                                    Text("Назад")
                                        .font(.system(size: 17))
                                        .opacity(0)
                                }
                            }
                            .padding(.trailing, 16)
                        }
                       // .padding(.top, 16)
                    }
                    .frame(width: .infinity, height: 40, alignment: .center)
                   
                }
                    .padding(.top, 10)
                    .zIndex(2)
                
                Spacer()
                
                /// КАРТОЧКИ  plases   ________________________________________________
                ZStack {
             
                    ScrollView(.vertical, showsIndicators: false) {
                        
                        Color.clear
                            .frame(height: 50)
                        
                        VStack(spacing: 10) {
                            
                            if let selectedLocation = viewModel.userLocalesInfoAlien.arrayLocateInfo.first(where: { $0.id == viewModel.idPlase }) {
                                
                                //ForEach(viewModel.userLocalesInfo.arrayLocateInfo, id: \.id) { location in
                                
                                ForEach(selectedLocation.place, id: \.idPlace) { place in
                                    //   ForEach(location.place, id: \.place) { place in
                                    
                                    
                                    
                                    
                                    //  if location.id == viewModel.idPlase {
                                    
                                    
                                    
                                    ZStack {
                                        VStack{
                                            VStack(){
                                                Text(place.place)
                                                    .font(.system(size: 22, weight: .bold))
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textBlackForeAll)
                                                
                                                Text(place.comment2)
                                                    .font(.system(size: 18, weight: .regular))
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textBlackForeAll)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.leading, 35)
                                            
                                            
                                            
                                            ZStack {
                                                if let image = viewModel.loadedImages[place.idPlace] {
                                                    Image(uiImage: image)
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                        .frame(width: UIScreen.main.bounds.width - 40, height: 200)
                                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                                } else {
                                                    ProgressView()
                                                        .onAppear {
                                                            print("Загрузка изображения для места ID: \(place.idPlace)")
                                                            print("Загрузка изображения для места ID: =\(place)=")
                                                            
                                                            
                                                            
                                                            if place.url1 == "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/1EEB32E4-2BC3-4A6D-9B73-4FD4869A0E9D.jpg" {
                                                                //заглушка
                                                                storage.downloadImage(photoUUID: place.url1, userId: "ShWOosv5KHeuyvGlBnrGInRGzFv2") { result in
                                                                    DispatchQueue.main.async {
                                                                        switch result {
                                                                        case .success(let image):
                                                                            viewModel.loadedImages[place.idPlace] = image
                                                                        case .failure(let error):
                                                                            print("Ошибка загрузки: \(error.localizedDescription)")
                                                                        }
                                                                    }
                                                                }
                                                                
                                                                
                                                            } else {
                                                                
                                                                
                                                                
                                                                
                                                                storage.downloadImage(photoUUID: place.url1, userId: viewModel.AlienidProffile) { result in  /// ?? alien?
                                                                    DispatchQueue.main.async {
                                                                        switch result {
                                                                        case .success(let image):
                                                                            viewModel.loadedImages[place.idPlace] = image
                                                                        case .failure(let error):
                                                                            print("Ошибка загрузки: \(error.localizedDescription)")
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                }
                                                //
                                                //                                                Image(systemName: "ellipsis")
                                                //                                                    .resizable()
                                                //                                                    .scaledToFit()
                                                //                                                    .frame(height: 15)
                                                //                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).bigCardJobScope)
                                                //                                                    .offset(x: UIScreen.main.bounds.width / 2 - 60, y: -120)
                                                //                                                    .onTapGesture{
                                                //                                                        print("нажал редактир страну")
                                                //                                                        idPlace = place.idPlace
                                                //                                                        namePlace = place.place
                                                //                                                        countryPlace = selectedLocation.country
                                                //
                                                //                                                        print("ID места: \(place.idPlace)")
                                                //                                                        print("Название места: \(place.place)")
                                                //                                                        print("Страна: \(selectedLocation.country)")
                                                //
                                                //                                                        tapDeletePlace = true
                                                //                                                    }
                                                
                                                
                                            }
                                            .frame(width: UIScreen.main.bounds.width - 40, height: 180)
                                            .shadow(radius: 5)
                                            .onTapGesture {
                                                
                                                idPlace = place.idPlace
                                                namePlace = place.place
                                                countryPlace = selectedLocation.country
                                                
                                                print("ID места: \(place.idPlace)")
                                                print("Название места: \(place.place)")
                                                print("Страна: \(selectedLocation.country)")
                                            }
                                        }
                                        .padding(.vertical, 25)
                                    }
                                    .frame(width: UIScreen.main.bounds.width - 20)
                                    .background(Color.white.opacity(0.7))
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.black.opacity(0.3), lineWidth: 1)
                                    )
                                    
                                    .onLongPressGesture(minimumDuration: 0.2) {
                                        
                                        idPlace = place.idPlace
                                        namePlace = place.place
                                        countryPlace = selectedLocation.country
                                        
                                        print("tap on место = \(place.place)")
                                        
                                        
                                    }
                                    
                                    /// ЧТО ЭТО ДЕЛАЕТ В ФАЙЛЕ ПРОМОТРА ЧУЖОЙ СТРАНИЦЫ
                                    .alert("Удалить место \(namePlace) в стране \(countryPlace) ?  ", isPresented: $tapDeletePlace) {
                                        
                                        Button("Отмена", role: .cancel) {
                                            
                                            print("2222ID места: \(idPlace)")
                                            print("2222Название места: \(namePlace)")
                                            print("2222Страна: \(countryPlace)")
                                            
                                        }
                                        
                                        Button("Удалить навсегда", role: .destructive) {
                                            
                                            print("tap on место = \(namePlace)")  // название места
                                            
                                            if let index = viewModel.userLocalesInfo.arrayLocateInfo.firstIndex(where: { $0.id == viewModel.idPlaseForRemove }) {
                                                if let placeIndex = viewModel.userLocalesInfo.arrayLocateInfo[index].place.firstIndex(where: { $0.place == place.place }) {
                                                    viewModel.userLocalesInfo.arrayLocateInfo[index].place.remove(at: placeIndex)
                                                }
                                            }
                                            
                                            viewModel.updateUserDataLocatesUser {
                                                print("место в стране \(place.place) удалено")
                                                tapDeletePlace = false
                                            }
                                        }
                                        
                                    }
                                    
                                }
                            }
                            
                            
                        }
                        Color.clear
                            .frame(height: 55)
                    }
                   // .padding(.horizontal)
                    
                    
                }
                .padding(.bottom, -80)
                .padding(.top, -50)
                .zIndex(1)
                
                Spacer()
                
                /// НИЖНИЙ ТАП БАР    ________________________________________________
                ZStack {
                    //                    Color.purple
                    
                    Rectangle()
                    
                        .cornerRadius(30)
                    //
                        .frame(width: UIScreen.main.bounds.width - 20)
                        .frame(height: 70)
                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barFont)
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
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "person.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG, collorBack: .clear) {
                                    print("tap 1")
                                    viewModel.seett(yandex_id: UserDefaults.standard.string(forKey: "myUIDprofile") ?? viewModel.AlienidProffile) {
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
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "list.bullet.rectangle.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG, collorBack: .clear) {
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
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG)
                                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barSelectBackG)
                                        .cornerRadius(100)
                                }
                                .offset(y: -10)
                                Spacer()
                                
                            }
                            .frame(maxWidth: .infinity)
                            
                            // 4. Поиск
                            VStack(alignment: .center) {
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "magnifyingglass", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG, collorBack: .clear) {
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
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "gearshape.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).barIconForeG, collorBack: .clear) {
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
                .zIndex(3)
                
                //                Spacer()
            } .ignoresSafeArea()
                .padding(.top, 65)
            
            
            /// АЛЕРТ ДОБАВИТЬ СТРАНУ С ЛОКАЦИЕЙ   ________________________________
     /*       if showCustomAlert {
                ZStack{
                    
                    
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
                            Text("Добавить новое место")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)

                            TextField("Место / город", text: $text33)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            TextField("Комментарий к месту", text: $text44)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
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
                                                            print("добавь аллерт тут")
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
                                    Image("1007")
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
                                                        print("добавь аллерт тут")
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
                            
                            HStack(spacing: 20) {
                                Button("Отмена") {
                                    showCustomAlert = false
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                .cornerRadius(10)
                                
             
                                
                                Button("Сохранить") {
                                    
                                    storage.uploadImage( self.photoImage ??  UIImage(), userId: viewModel.myidProffile) { result in
                                       // print("------------- 1 проверка ================")
                                        switch result {
                                            
                                        case .success(let url):
                                            DispatchQueue.main.async {
                                                print("------------- 2 проверка ================")
                                                ///добавил страну с местом - локально - почемуто - срабатывает дважды
                                                viewModel.addPlaseInArrayAllLocates(id: viewModel.idPlase,
                                                                                    namePlace: text33,
                                                                                    commentPlace: text44,
                                                                                    url1: url.absoluteString,
                                                                                    url2: "",
                                                                                    idPlace: UUID().uuidString)
                                                print("------------- url1: url.absoluteString, ========\(url.absoluteString)========")
                                                ///// обновил внутренние данные / вышел
                                                
                                                viewModel.updateUserDataLocatesUser { showCustomAlert = false
                                                    print("------------- 3 проверка ================")} // обновил внутренние данные / вышел
                                                
                                                /// сохранил изменения на fb
                                                viewModel.updateCellAllInfo(completion: {print("------------- 4 проверка ================") })
                                            }
                                            
                                        case .failure(let error):
                                            print("Ошибка загрузки в яндекс: \(error.localizedDescription)")
                                        }
                                    }
                                    print("------------- 5 проверка ================")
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
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(15)
                        .shadow(radius: 10)
                        .frame(width: 340)
                    
                        Color.clear
                            .frame(height: 370)
                        
                    }
                    .padding(.top, 0)
                    
                    
                }//.offset(y: -UIScreen.main.bounds.height / 1.8 )
                
                
                
            } */
            
        }   .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .ignoresSafeArea()
        
        
        
        
        
    }
}

    
    
