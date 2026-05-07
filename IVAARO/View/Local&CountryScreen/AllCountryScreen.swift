//
//  AllCountryScreen.swift
//  IVAARO
//
//  Created by Евгений Черников on 28.04.2025.
//

import Foundation
import SwiftUI
import PhotosUI

struct AllCountryScreen: View {
    
    @State private var isPressedChangePhoto = false
    @State private var scrollOffset: CGFloat = 70
    
    @State private var text1 = ""
    @State private var text2 = ""
    let typeCard = "job"
    @State private var showCustomAlert = false
    @State private var showAlertReadactCounry = false
    
    
    @State private var textNew11 = ""
    @State private var textNew22 = ""
    @State private var textNew33 = ""
    @State private var textNew44 = ""
    
    @State private var idLocate = ""
    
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
    
    @State private var photoImage: UIImage? = nil
   // @State private var avatarImage: UIImage? = nil
    @State private var isFullscreenPresented = false
    let storage = ObjectStorageYandex()
    @State private var isPhotoPickerPresented = false
    @State private var selectedPhoto: PhotosPickerItem?
     
    
   // @State private var loadedImages: [String: UIImage] = [:]
    
    var body: some View {
        
        ZStack{
            Text("экран к удалению")
            /*
            VStack{
                
                
                /// ВЕРХ ПАНЕЛЬ АВАТАРА
                ZStack(alignment: .leading) {
                    // Color.pink.opacity(0.1)
                    
                    HStack(alignment: .top){
                        Image("avatar")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 70, height: 70)
                            .clipShape(RoundedRectangle(cornerRadius: 30))
                            .padding(.top, 0)
                            .padding(.leading, 35)
                    }.padding(.top, -30)
                    
                    // Иконка редактирования
                    Image(systemName: "rectangle.and.pencil.and.ellipsis.rtl")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                        .padding(8)
                        .background(isPressedChangePhoto ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG.opacity(0.3) : Color.white.opacity(1))
                        .clipShape(Circle())
                        .foregroundColor(.gray)
                        .offset(x: 100, y: -30)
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
                        .offset(x: 200, y: -30)
                    
                    ZStack{ // весь правый столбец
                        
                        Text(viewModel.userProfile.name )
                            .font(.system(size: 25, weight: .black))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -50)
                        
                        Text(viewModel.userProfile.profession )
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, -15)
                        
                        Text(viewModel.userProfile.country )
                            .font(.system(size: 18, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, 20)
                            .padding(.top, 20)
                        //
                        //                        ///--------------------------------------------------------
                        //                        Text("Мест" /*нужно создать функц для вычисления*/ )
                        //                            .font(.system(size: 16, weight: .regular))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 80)
                        //                            .padding(.top, -20)
                        //
                        //                        Image(systemName:  "location.fill")
                        //                            .foregroundStyle(.yellow)
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 50)
                        //                            .padding(.top, -20)
                        //
                        //                        Text("10" /*нужно создать функц для вычисления*/ )
                        //                            .font(.system(size: 16, weight: .bold))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 20)
                        //                            .padding(.top, -20)
                        //                        ///-------------------------------------------------------
                        //
                        //
                        //
                        //                        Text("Достижений"  )
                        //                            .font(.system(size: 16, weight: .regular))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 80)
                        //                            .padding(.top, 20)
                        //
                        //                        Image(systemName:  "trophy.fill")
                        //                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).winIconTop)
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 50)
                        //                            .padding(.top, 20)
                        //
                        //                        Text( viewModel.rezaltWinAll)
                        //                            .font(.system(size: 16, weight: .bold))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 20)
                        //                            .padding(.top, 20)
                        //
                        //                        ///--------------------------------------------------------
                        //
                        //
                        //                        Text("Целей"  )
                        //                            .font(.system(size: 16, weight: .regular))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 80)
                        //                            .padding(.top, 60)
                        //
                        //                        Image(systemName:  "scope")
                        //                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).goalconTop)
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 50)
                        //                            .padding(.top, 60)
                        //
                        //                        Text(viewModel.rezaltGoalAll)
                        //                            .font(.system(size: 16, weight: .bold))
                        //                            .frame(maxWidth: .infinity, alignment: .trailing)
                        //                            .padding(.trailing, 20)
                        //                            .padding(.top, 60)
                        //                        ///--------------------------------------------------------
                        //
                        //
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
                        //                        ///--------------------------------------------------------
                    }.offset(y: 0)
                }
                .frame(height: 90)
                .padding(.top, -15)
                
                /// НАВИГАЦ БАР ВЕРХ     ________________________________________________
                ZStack {
                    // Color.green.opacity(0.2)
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
                    
                    
                    HStack(spacing: 0) { // Ряд кнопок
                        // Кнопка 1
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: false, size: 25, iconS: "bag") {
                                print("tap 1")
                                router.navigateTo(.FirstScrin)
                            }
                            Text("Работа")
                                .font(.system(size: 12))
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Кнопка 2
                        VStack(spacing: 4) {
                            viewModel.fbtnutn(focuse: true, size: 25, iconS: "airplane.circle") {
                                print("tap 3")
                                // router.navigateTo(.AllCountryScreen)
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
                    }
                    
                }  .frame(height: 80)
                
                    .padding(.top, -20)
                    .zIndex(2)
                
                Spacer()
                
               
                /*        ZStack {
                 
                 VStack(spacing: 30) {
                 Text("Стран посещено  \(viewModel.userLocalesInfo.arrayLocateInfo.count) ")
                 .font(.system(size: 20, weight: .bold))
                 .padding(.top, 0)
                 
                 ScrollView(.vertical, showsIndicators: false) {
                 
                 //                        Color.clear
                 //                            .frame(height: 0)
                 
                 //MARK: - fore each --------------------------------------------------------------------------------------
                 
                 ForEach(viewModel.userLocalesInfo.arrayLocateInfo, id: \.id) { locat in
                 ZStack{
                 ZStack(alignment: .top) {
                 
                 // Фон карточки
                 RoundedRectangle(cornerRadius: 20)
                 .fill(Color.white.opacity(0.7))
                 .overlay(
                 RoundedRectangle(cornerRadius: 20)
                 .stroke(.black.opacity(0.3), lineWidth: 1)
                 )
                 .allowsHitTesting(false)
                 
                 VStack(alignment: .leading, spacing: 8) {
                 // Верхняя часть с текстом и кнопкой
                 HStack(alignment: .top) {
                 VStack(alignment: .leading, spacing: 8) {
                 Text(locat.country)
                 .font(.system(size: 23, weight: .bold))
                 .foregroundColor(.black)
                 
                 Text(locat.comment1)
                 .foregroundColor(.black)
                 .font(.system(size: 18, weight: .regular))
                 .fixedSize(horizontal: false, vertical: true) // Позволяет тексту переноситься на несколько строк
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
                 router.navigateTo(.Plases)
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
                 
                 storage.downloadImage(photoUUID: firstPlace.url1, userId: viewModel.myidProffile) { result in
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
                 
                 // Количество посещенных мест
                 Text("Посещено мест в этой стране: \(viewModel.allCountPlace(country: locat.country))")
                 .font(.system(size: 18, weight: .regular))
                 .foregroundColor(.white)
                 .padding(.horizontal, 8)
                 .padding(.vertical, 6)
                 .background(
                 Color.black.opacity(0.6)
                 .cornerRadius(10)
                 )
                 .frame(maxWidth: .infinity, alignment: .leading)
                 .padding(.leading, 0)
                 .padding(.bottom, -170)
                 .allowsHitTesting(false)
                 }
                 .padding(.horizontal, 10)
                 .padding(.bottom, 15)
                 .onTapGesture {
                 print("увеличить фото")
                 }
                 }
                 }
                 .allowsHitTesting(false)
                 
                 VStack(alignment: .trailing){
                 Image(systemName: "ellipsis")
                 .resizable()
                 .scaledToFit()
                 .frame(height: 9)
                 .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
                 .contentShape(Rectangle()) // Важно для области касания
                 
                 }
                 .offset(x: 50, y: -100)
                 .onTapGesture {
                 print("нажал редактир страну")
                 tapDeleteCountry = true
                 }
                 
                 }
                 .frame(width: UIScreen.main.bounds.width - 20)
                 .padding(.vertical, 15)
                 
                 //MARK: обработка нажатий ---------------------============----------
                 
                 
                 //                                .onLongPressGesture(minimumDuration: 0.2) {
                 //                                    viewModel.idPlaseForRemove = locat.id
                 //                                    // print("tap on country = \(locat.id)")
                 //                                    tapDeleteCountry = true
                 //
                 //                                }
                 .alert("Удалить страну со всеми локациями внутри этой страны?", isPresented: $tapDeleteCountry) {
                 Button("Отмена", role: .cancel) { /*print("\(viewModel.userLocalesInfo.arrayLocateInfo)")*/
                 
                 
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
                 Color.clear
                 .frame(height: 100)
                 }
                 }
                 
                 } */
                /// КАРТОЧКИ  allcountry   ________________________________________________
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
                                                    //    viewModel.arrayLocalPoint(idLocal: locat.id) {
                                                    viewModel.idPlase = locat.id
                                                    router.navigateTo(.Plases)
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
                                                
                                                storage.downloadImage(photoUUID: firstPlace.url1, userId: viewModel.myidProffile) { result in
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
         
                                        ZStack{
                                        // Количество посещенных мест
                                        Text("Посещено мест в этой стране: \(viewModel.allCountPlace(country: locat.country))")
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
                                        Image(systemName: "ellipsis") // "ellipsis"   xmark
                                            .resizable()
                                            .scaledToFit()
                                            .frame(height: 15)
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).bigCardJobScope)
                                            .padding(12) // Увеличиваем область нажатия
                                            .contentShape(Rectangle())
                                            .onTapGesture {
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
                                .padding(.top, 8)
                                .padding(.trailing, 8)
                            }
                            .frame(width: UIScreen.main.bounds.width - 20)
                            .padding(.vertical, 15)
                            .alert("Удалить страну со всеми локациями внутри этой страны?", isPresented: $tapDeleteCountry) {
                                Button("Отмена", role: .cancel) { /*print("\(viewModel.userLocalesInfo.arrayLocateInfo)")*/
                                    
                                    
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
                        Color.clear
                            .frame(height: 100)
                        }
                        .offset(x: 0, y: -10)
                }
            }


                   
                .padding(.bottom, -80)
                .padding(.top, 0)
                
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
                                viewModel.tapBar(size: 25, iconS: "person.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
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
                                viewModel.tapBar(size: 25, iconS: "list.bullet.rectangle.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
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
                                viewModel.tapBar(size: 25, iconS: "magnifyingglass", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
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
                                viewModel.tapBar(size: 25, iconS: "gearshape.fill", collorFront: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG, collorBack: .clear) {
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
                 
                //                Spacer()
            } .ignoresSafeArea()
                .padding(.top, 65)
            
            /// АЛЕРТ ДОБАВИТЬ СТРАНУ С ЛОКАЦИЕЙ   ________________________________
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
                        .frame(height: 235)
                        
                        VStack(spacing: 20) {
                            //      Color.orange.opacity(0.6)
                            Text("Добавить новую страну и место")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            TextField("Страна", text: $text11)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            TextField("Комментарий к стране", text: $text22)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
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
                           //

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
                                                
                                                ///// обновил внутренние данные / вышел
                                                
                                                viewModel.updateUserDataLocatesUser { showCustomAlert = false } // обновил внутренние данные / вышел
                                                
                                                /// сохранил изменения на fb
                                                viewModel.updateCellAllInfo(completion: { })
                                            }
                                            
                                        case .failure(let error):
                                            print("Ошибка загрузки в яндекс: \(error.localizedDescription)")
                                        }
                                    }
                                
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
                        .frame(height: 435)
                    }
                    .padding(.top, 0)
                      
                } //.offset(y: -UIScreen.main.bounds.height / 1.8 )

            }
            
            
            /// АЛЕРТ -  редактировать страну
           if showAlertReadactCounry {
                ZStack{
                    
                   
                    Rectangle()
                        .fill(Color.black.opacity(0.13))
                        .frame(width: UIScreen.main.bounds.width - 10, height: UIScreen.main.bounds.height - 10)
                        .ignoresSafeArea()
                        .cornerRadius(5)
                        .blur(radius: 50)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showAlertReadactCounry = false
                            }
                        }
                    
                    ScrollView(.vertical) {
                        
                        Color.clear
                        .frame(height: 235)
                        
                        VStack(spacing: 20) {
                            //      Color.orange.opacity(0.6)
                            Text("Редактировать описание")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            TextField("Страна", text: $text11)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            TextField("Комментарий к стране", text: $text22)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
//                            TextField("Место / город", text: $text33)
//                                .textFieldStyle(RoundedBorderTextFieldStyle())
//                            
//                            TextField("Комментарий к месту", text: $text44)
//                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            Text("Фотография места")
                                .font(.headline)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                            
                            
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
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(15)
                        .shadow(radius: 10)
                        .frame(width: 340)
                        
                        Color.clear
                        .frame(height: 435)
                    }
                    .padding(.top, 0)
                      
                }
                
            }
           */
            
            
        }   .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .ignoresSafeArea()

    }
    /// Загрузка выбранного изображения
//     func loadImage(from item: PhotosPickerItem?) async -> UIImage? {
//        guard let item = item else { return nil }
//        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
//        return UIImage(data: data)
//    }
//    
   
    
}








