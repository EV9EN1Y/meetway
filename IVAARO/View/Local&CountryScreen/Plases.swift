//
//  Plases.swift
//  IVAARO
//
//  Created by Евгений Черников on 28.04.2025.
//

import Foundation
import SwiftUI
import PhotosUI

struct Plases: View {
    
    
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
    
    @State var tapDeletePlace: Bool = false
    @State private var text11 = ""
    @State private var text22 = ""
    @State private var text33 = ""
    @State private var text44 = ""
    
    @State private var textCounty = ""
    @State private var textDiscription = ""
    
    // let columns = [GridItem(.fixed(200)), GridItem(.fixed(200))]
    let columns = [
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible(), spacing: 5)
    ]
    
    @EnvironmentObject private var router: NavigationRouter
    let storage = ObjectStorageYandex()
    
    //@State private var loadedImages: [String: UIImage] = [:]
    
    @State var nameCountry = ""
    
    @State private var photoImage: UIImage? = nil
    // @State private var avatarImage: UIImage? = nil
    @State private var isFullscreenPresented = false
    
    @State private var showAlertReadactTownPlace = false
    
    
    
    @State private var isPhotoPickerPresented = false
    @State private var selectedPhoto: PhotosPickerItem?
    
    @State private var idPlace: String = ""
    @State private var namePlace: String = ""
    @State private var descriptionPlace: String = ""
    @State private var countryPlace: String = ""
    
    @State private var indexCountry = 0
    @State private var indexPlace = 0
    
    @FocusState private var fieldFocuse1: Bool
    @FocusState private var fieldFocuse2: Bool
    
    @State private var isLoadingCreatedNewCountry = false
    @State private var showAlertPhoto: Bool = false
    
    /// Показать алерт с предложением открыть настройки
    private func showSettingsAlert() {
        // алерт с переходом в настройки
       // print("🍅🍅🍅нет разрешения на фото!!!")
        showAlertPhoto = true
    }
    
    var body: some View {
        
        ZStack{
            
            /// loading view alert
            if isLoadingCreatedNewCountry {
                
                Color.black.opacity(0.52)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                LoadingOverlay2()
                
            }
            
            VStack{
                
                /// ВЕРХ ПАНЕЛЬ АВАТАРА
                HStack(alignment: .top, spacing: 15) {
                    
                    if let image = viewModel.myAvatarImage {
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
                        Text(viewModel.userProfile.name)
                            .font(.system(size: 25, weight: .black))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(viewModel.userProfile.profession)
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(viewModel.userProfile.country)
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
                            
                            Spacer()
                            
                            Text("\(viewModel.nameCoutryPlace)")
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                .font(.system(size: 22, weight: .black))
                            
                            Spacer()
                            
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
                            
                            if let selectedLocation = viewModel.userLocalesInfo.arrayLocateInfo.first(where: { $0.id == viewModel.idPlase }) {
                                
                                
                                
                                ForEach(selectedLocation.place, id: \.idPlace) { place in
                                    
                                    ZStack {
                                        VStack{
                                            VStack(){
                                                Text(place.place)
                                                    .font(.system(size: 22, weight: .bold))
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                                
                                                Text(place.comment2)
                                                    .font(.system(size: 18, weight: .regular))
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.leading, 35)
                                            
                                            /// ФОТО
                                            
                                            ZStack {
                                                if let image = viewModel.loadedImages[place.idPlace] {
                                                    Image(uiImage: image)
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                        .frame(width: UIScreen.main.bounds.width - 40, height: 200)
                                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                                    
                                                        .onTapGesture {
                                                            isFullscreenPresented = true
                                                        }
                                                        .fullScreenCover(isPresented: $isFullscreenPresented) {
                                                            FullscreenImageView(image: image, isPresented: $isFullscreenPresented)
                                                        }
                                                    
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
                                                                
                                                                storage.downloadImage(photoUUID: place.url1, userId: viewModel.myidProffile) { result in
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
                                                
                                                Image(systemName: "gearshape.fill")
                                                    .resizable()
                                                    .scaledToFit()
                                                    .frame(height: 22)
                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
                                                    .offset(x: UIScreen.main.bounds.width / 2 - 60, y: -120)
                                                    .onTapGesture{
                                                        print("нажал редактир страну")
                                                        print("😍😍начало= \(viewModel.myidProffile)")
                                                        
                                                        idPlace = place.idPlace
                                                        
                                                        countryPlace = selectedLocation.country
                                                        
                                                        namePlace = place.place
                                                        descriptionPlace = place.comment2
                                                        
                                                        if let countryIndex = viewModel.userLocalesInfo.arrayLocateInfo.firstIndex(where: { $0.id == viewModel.idPlase }) {
                                                            
                                                            // Находим индекс места внутри страны
                                                            if let placeIndex = viewModel.userLocalesInfo.arrayLocateInfo[countryIndex].place.firstIndex(where: { $0.idPlace == idPlace }) {
                                                                
                                                                //сохранил индексы страны и места
                                                                indexCountry = countryIndex
                                                                indexPlace = placeIndex
                                                                
                                                            }
                                                        }
                                                        
                                                        
                                                        print("ID места: \(place.idPlace)")
                                                        print("Название места: \(place.place)")
                                                        print("Страна: \(selectedLocation.country)")
                                                        
                                                        // tapDeletePlace = true
                                                        showAlertReadactTownPlace = true
                                                        print("😍😍конец= \(viewModel.myidProffile)")
                                                    }
                                                
                                                
                                                
                                                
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
                                    
                                    .alert("Удалить место \(namePlace) в стране \(countryPlace) ?  ", isPresented: $tapDeletePlace) {
                                        
                                        Button("Отмена", role: .cancel) {
                                            
                                            
                                            
                                            
                                            print("2222ID места: \(idPlace)")
                                            print("2222Название места: \(namePlace)")
                                            print("2222Страна: \(countryPlace)")
                                            
                                        }
                                        
                                        Button("Удалить навсегда", role: .destructive) {
                                            
                                            print("tap on место = \(namePlace)")  // название места
                                            
                                            //локально удалил место в стране
                                            viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place.remove(at: indexPlace)
                                            
                                            // обновил на F_B
                                            viewModel.updateUserDataLocatesUser {
                                                print("место в стране \(place.place) удалено")
                                                tapDeletePlace = false
                                                showAlertReadactTownPlace = false
                                            }
                                            
                                            //обновлояю ключи
                                            viewModel.udateSearchKeys()
                                            
                                            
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
                                    viewModel.seett(yandex_id: UserDefaults.standard.string(forKey: "myUIDprofile") ?? viewModel.myidProffile) {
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
                                viewModel.tapBar(sizeFrame: 30,size: 25, iconS: "list.bullet.rectangle.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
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
                                    
                                    
                                    photoImage = UIImage(named: "1007") ?? UIImage()
                                    text44 = ""
                                    text33 = ""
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
            
            /// АЛЕРТ ДОБАВИТЬ  (место в этой стране)
           
            if showCustomAlert {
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
                            Text("Добавить новое место")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            // Место / город
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Место / город")
                                    .font(.caption)
                                    .foregroundColor(.black)
                                
                                TextField("", text: $text33)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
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
                                    
                                    ZStack {
                                        
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(Color.gray.opacity(0.1))
                                            .frame(width: UIScreen.main.bounds.width - 50, height: 200)
                                            .contentShape(Rectangle())
                                        
                                        if let image = photoImage {
                                            Image(uiImage: image) // ← ИСПРАВЛЕНО: используем выбранное фото
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: UIScreen.main.bounds.width - 50, height: 200)
                                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                        } else {
                                            Image("1007") // ← Дефолтная картинка
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: (UIScreen.main.bounds.width - 50) - 185, height: 150)
                                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                        }
                                    }
                                    
                                    .onTapGesture {
                                        print("Нажал - добавить фото")
                                        PHPhotoLibrary.requestAuthorization { status in
                                            DispatchQueue.main.async {
                                                switch status {
                                                case .authorized, .limited:
                                                    isPhotoPickerPresented = true
                                                case .denied:
                                                    print(" 🎃🎃🎃добавь аллерт тут")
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
                                    
                                    // этот ниже код в else - не нужен вообще ? - это то что будет если без фото сохранить новое место
                                    Image("1007")

                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: (UIScreen.main.bounds.width - 50) - 185, height: 150)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                        .onTapGesture {
                                            print("Нажал - добавить фото")
                                            PHPhotoLibrary.requestAuthorization { status in
                                                DispatchQueue.main.async {
                                                    switch status {
                                                    case .authorized, .limited:
                                                        isPhotoPickerPresented = true
                                                    case .denied:
                                                        print("добавь аллерт тут")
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
                                
                                
                                Button("Сохранить") { // вот эта кнопка срабатывает дважды при одном касании
                                    print("🦷🦷🦷 запуск функции")
                                    
                                    isLoadingCreatedNewCountry = true
                                    
                                    showCustomAlert = false
                                    
                                    storage.uploadImage( self.photoImage ??  UIImage(), userId: viewModel.myidProffile) { result in
                                        print("------------- 1 проверка первый раз вызов  ================")
                                        
                                        switch result {
                                            
                                        case .success(let url):
                                            
                                            ///добавил   место - локально - почемуто - срабатывает дважды - да
                                            viewModel.addPlaseInArrayAllLocates(id: viewModel.idPlase,
                                                                                namePlace: text33,
                                                                                commentPlace: text44,
                                                                                url1: url.absoluteString,
                                                                                url2: "",
                                                                                idPlace: UUID().uuidString)
                                            
                                            DispatchQueue.main.async {
                                                print("---🥶🥶🥶🥶🥶🥶🥶🥶🥶🥶🥶---------- 2 проверка ================")
                                                
                                                print("----🤒🤑🤑🤑--------- url1: url.absoluteString, ========\(url.absoluteString)========")
                                                ///// обновил внутренние данные / вышел
                                                
                                                viewModel.updateUserDataLocatesUser { // тут уже идут двойные данные на проверку
                                                    print("------------- 3 проверка ================")
                                                } // обновил внутренние данные / вышел
                                                
                                                /// сохранил изменения на fb
                                                viewModel.updateCellAllInfo(completion: { print("------------- 4 проверка ================") })
                                                
                                                showCustomAlert = false
                                                isLoadingCreatedNewCountry = false
                                                
                                            }
                                            
                                        case .failure(let error):
                                            print("Ошибка загрузки в яндекс и добавления поста с новой страной тоже 📛📛📛📛📛📛: \(error.localizedDescription)")
                                            showCustomAlert = false
                                            isLoadingCreatedNewCountry = false
                                        }
                                        
                                    }
                                    print("------------- 5 проверка конец  выполняется сразу================")
                                }
                                .disabled(isLoadingCreatedNewCountry)  // блокировка кнопки при загрузке
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                               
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
                    
                    
                }//
            }
            
            
            
            /// АЛЕРТ -  редактировать город в стране (место) экран plases
           /* if showAlertReadactTownPlace {
                ZStack{
                    
                    
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
                        .ignoresSafeArea()
                        .cornerRadius(5)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showAlertReadactTownPlace = false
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
                                    .frame(width: UIScreen.main.bounds.width - 30, height: 365)
                                
                                
                                VStack(spacing: 20) {
                                    
                                    
                                    ZStack{
                                        HStack{
                                            Text("Редактировать ")
                                                .font(.headline)
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                        }
                                        HStack{
                                            
                                            Spacer()
                                            
                                            Button("",  systemImage: "trash") {
                                                tapDeletePlace = true
                                            }
                                            .foregroundStyle(Color.red)
                                            .font(.system(size: 20))
                                            .padding(8)
                                            
                                        }
                                    }
                                    
                                    
                                    VStack {
                                        TextEditor(text: $namePlace)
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
                                        TextEditor(text: $descriptionPlace)
                                            .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                            .font(.system(size: 18, weight: .heavy))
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
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.horizontal, 10)
                                    .padding(.top, 20)
                                    
                                    
                               

                                    HStack(spacing: 20) {
                                        Button("Отмена") {
                                            print("🥶ID места: \(idPlace)")
                                            print("🥶Название места: \(namePlace)")
                                            print("🥶Страна: \(countryPlace)")
                                            print("🥶id страны: \(viewModel.idPlase)")
                                            
                                            print("🥶общий весь массив: \(viewModel.userLocalesInfo.arrayLocateInfo)")
                                            
                                            showAlertReadactTownPlace = false
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.clear)
                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                        .cornerRadius(10)
                                        
                                        
                                        Button("Сохранить") {
                                            
                                            isLoadingCreatedNewCountry = true
                                            
                                            showAlertReadactTownPlace = false
                                            print("")
                                            
                                            //меняю локально данные
                                            viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].comment2 = descriptionPlace
                                            viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].place = namePlace
                                            // меня на f-b данные ключей
                                            viewModel.udateSearchKeys()
                                            
                                            //сохраняю данные на f-b
                                            viewModel.updateUserDataLocatesUser {
                                                print("Данные локации успешно обновлены")
                                                isLoadingCreatedNewCountry = false
                                            }
                                            
                                            
                                          
                                            
                                            
                                            
                                        }
                                        .disabled(isLoadingCreatedNewCountry)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                        .cornerRadius(10)
                                        .onAppear {
                                            // textCounty = textNew11
                                            // textDiscription = textNew22
                                            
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
            /// АЛЕРТ - редактировать город в стране (место)
            if showAlertReadactTownPlace {
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
                        .ignoresSafeArea()
                        .cornerRadius(5)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showAlertReadactTownPlace = false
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
                                    Text("Редактировать место:" + "\(namePlace)")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                }
                                
                                HStack {
                                    Spacer()
                                    Button("", systemImage: "trash") {
                                        tapDeletePlace = true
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
                                    
                                    // Фото места
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Фотография места")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black.opacity(0.7))
                                            .padding(.horizontal, 15)
                                        
                                        ZStack {
                                            if let newPhoto = photoImage {
                                                // Новое выбранное фото
                                                Image(uiImage: newPhoto)
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                            } else if let existingImage = viewModel.loadedImages[idPlace] {
                                                // Существующее фото места
                                                Image(uiImage: existingImage)
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                            } else {
                                                RoundedRectangle(cornerRadius: 20)
                                                    .fill(Color.gray.opacity(0.1))
                                                    .frame(width: UIScreen.main.bounds.width - 60, height: 200)
                                                    .overlay(
                                                        Image(systemName: "photo")
                                                            .font(.system(size: 40))
                                                            .foregroundColor(.gray.opacity(0.5))
                                                    )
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
                                            print("Нажал - изменить фото места")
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
                                                    self.photoImage = image
                                                }
                                            }
                                        }
                                    }
                                    .padding(.top, 5)
                                    
                                    // Название места
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Название места")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black.opacity(0.7))
                                            .padding(.horizontal, 15)
                                        
                                        TextEditor(text: $namePlace)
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
                                    
                                    // Описание места
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Комментарий к месту")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black.opacity(0.7))
                                            .padding(.horizontal, 15)
                                        
                                        TextEditor(text: $descriptionPlace)
                                            .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 120)
                                            .font(.system(size: 16, weight: .regular))
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(12)
                                            .focused($fieldFocuse2)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(fieldFocuse2 ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: fieldFocuse2)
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
                                    showAlertReadactTownPlace = false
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
                                    isLoadingCreatedNewCountry = true
                                    showAlertReadactTownPlace = false
                                    
                                    if let imageToUpload = photoImage {
                                        // Загружаем новое фото места
                                        storage.uploadImage(imageToUpload, userId: viewModel.myidProffile) { result in
                                            DispatchQueue.main.async {
                                                switch result {
                                                case .success(let url):
                                                    // Обновляем данные места с новым фото
                                                    viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].comment2 = descriptionPlace
                                                    viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].place = namePlace
                                                    viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].url1 = url.absoluteString
                                                    
                                                    viewModel.udateSearchKeys()
                                                    
                                                    viewModel.updateUserDataLocatesUser {
                                                        print("Данные места с фото успешно обновлены")
                                                        isLoadingCreatedNewCountry = false
                                                        showAlertReadactTownPlace = false
                                                    }
                                                    
                                                case .failure(let error):
                                                    print("Ошибка загрузки фото места: \(error.localizedDescription)")
                                                    // Сохраняем без фото
                                                    savePlaceWithoutPhotoUpdate()
                                                }
                                            }
                                        }
                                    } else {
                                        // Сохраняем без изменения фото
                                        savePlaceWithoutPhotoUpdate()
                                    }
                                }
                                .disabled(isLoadingCreatedNewCountry)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                .cornerRadius(12)
                            }
                            .padding(.horizontal, 15)
                            .padding(.bottom, 20)
                            .padding(.top, 5)
                        }
                        .frame(width: UIScreen.main.bounds.width - 40, height: 700)
                    }
                }
                .transition(.move(edge: .bottom))
                .zIndex(1)
            }

           
            
            
            
            
        }
        .addSwipeBackGesture {  // свайп
            router.navigateBack()
            // dismiss() //закр экран
        }
        .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .ignoresSafeArea()
        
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
        
    }
    
    /// Загрузка выбранного изображения
    func loadImage(from item: PhotosPickerItem?) async -> UIImage? {
        guard let item = item else { return nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: data)
    }
    
    // Вспомогательная функция для сохранения без изменения фото
    private func savePlaceWithoutPhotoUpdate() {
        viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].comment2 = descriptionPlace
        viewModel.userLocalesInfo.arrayLocateInfo[indexCountry].place[indexPlace].place = namePlace
        
        viewModel.udateSearchKeys()
        
        viewModel.updateUserDataLocatesUser {
            print("Данные места успешно обновлены (без изменения фото)")
            isLoadingCreatedNewCountry = false
            showAlertReadactTownPlace = false
        }
    }
    
    
    
}

struct LoadingOverlay2: View {
    var body: some View {
        ZStack {
            Color.gray.opacity(0.12)
                .ignoresSafeArea()
            ProgressView()
                .scaleEffect(2.5)
        }
        .zIndex(3000)
        .padding(.top, -100)
    }
}


















