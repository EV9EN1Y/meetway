//
//  LentaMainView.swift
//  IVAARO
//
//  Created by Evgeniy on 06.08.2025.
//

import Foundation
import SwiftUI
import PhotosUI

struct LentaMainView: View {
    
   
    @Environment(\.dismiss) private var dismiss
    
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    let storage = ObjectStorageYandex()
    
    @State var pypePage = false //  false - значит лента достижений / иначе - события в городе
    @State var textTitle = "Лента целей и достижений"
    
    @State var textFieldPlaceActions: String = ""
    @State var textFieldSearchPlace: String = ""
    
    @State var showError = false
    @State var showTopSearchBar: Bool = false
    
    
    @State private var avatarPostImage: UIImage? = nil
    @State private var avatarImage: UIImage? = nil
    @State private var  photoImage: UIImage? = nil
    
    
    @State private var avatarPostImageAction: UIImage? = nil
    @State private var avatarImageAction: UIImage? = nil
    @State private var  photoImageAction: UIImage? = nil
    
    @State var scopeVSgoal = false
    
    @State var isPhoto = true // поставить в фолс
    
    @State var showCardAction: Bool = false
    @State var showCardGoalVSachivements: Bool = false
    
    @State private var isPhotoPickerPresented = false
    @State private var selectedPhoto: PhotosPickerItem?
    
    
    // Поля для карточки события
    @State private var textPlaceCardAction: String = ""
    @FocusState private var textPlaceCardActionFocus: Bool
    @State private var textPlaceCardActionError: Bool = false
    
    @State private var textTitleCardAction: String = ""
    @FocusState private var textTitleCardActionFocus: Bool
    @State private var textTitleCardActionError: Bool = false
    
    @State private var textDiscriptionCardAction: String = ""
    @FocusState private var textDiscriptionCardActionFocus: Bool
    @State private var textDiscriptionCardActionError: Bool = false
    
    @State private var redactCardAction: Bool = false
    @State private var redactCardGoalVSachivements: Bool = false
                      
    @State private var alertDeleteCardGoalVSachivements: Bool = false
    @State private var alertDeleteCardAction: Bool = false
    
    @State private var idSelectedPost = ""
    @State private var indexSelectedPost = 0
    
    
    @State private var alertDeleteCardActionDelete: Bool = false
    
    @State private var isFullscreenPresented: Bool = false
   // @FocusState private var redactActionsFocused: Bool
  //  @FocusState private var redactGoalAchivementsFocused: Bool
    
    @State private var fullscreenImageId: String? = nil
    
      @State private var isLoading = false
    
    @State private var tapShowAllMyPostsAction = false
    @State private var tapShowAllMyPostsGoalsAndAchivements = false
    
    
   @State private var textComplaint  = ""
    
    @State private var typeSmileReactions: String  = "heart"
    
    @State private var sendShowComplaint = false
    
    @State private var textCamplaint = ""
    @FocusState private var textCamplaintFocus: Bool
    
    @State private var calculatedHeight: CGFloat = 40
    
    
    
    @State private var  postTextMess = ""
    @State private var  idUserBADviolator = ""
    @State  private var  userGOOGpersonSender = ""
    @State private var  idDocument = ""
    @State  private var  typeDocument = ""
    @State  private var  collection = ""
    @State  private var  text = ""
    @State  private var  textComment = ""
    
    @State private var alertShowComplaint: Bool = false
    
    
    // для пагинации
    @State private var isLoadingMore = false
    @State private var scrollViewProxy: ScrollViewProxy?
    @State private var visibleItems: Set<Int> = []
    
    @State var isVisible_4: Bool = true
    @State private var showAlertPhoto: Bool = false
    
    //для пагинации
    private func checkForLoadMore(index: Int) {
        let threshold = 2
        let totalItemsAchiv = viewModel.arrayPostGoalAndAchievement.count
        let totalItemsActions = viewModel.arrayActionsPost.count
        
//        print("""
//        🥶 Проверка загрузки:
//        - Индекс: \(index)
//        - Всего элементов: \(totalItems)
//        - Threshold: \(threshold)
//        - Условие: \(index) >= \(totalItems - threshold) = \(index >= totalItems - threshold)
//        - pypePage: \(pypePage)
//        - isLoadingMore: \(isLoadingMore)
//        - canLoadMorePosts: \(viewModel.canLoadMorePosts)
//        """)
        
        // цели
        if index >= totalItemsAchiv - threshold &&
           !pypePage &&
           !isLoadingMore &&
           viewModel.canLoadMorePosts {
            
            print("🚀🚀🚀 УСЛОВИЕ ВЫПОЛНЕНО! Загружаем еще посты!")
            loadMorePostsIfNeeded()
        }
        
        //cобытия
        if index >= totalItemsActions - threshold &&
            pypePage &&
           !isLoadingMore &&
           viewModel.canLoadMorePosts {
            
            print("🚀🚀🚀 УСЛОВИЕ ВЫПОЛНЕНО! Загружаем еще посты!")
            loadMorePostsIfNeeded()
        }
        
        
        
    }
    
    /// для пагинации - подгрузка постов
    private func loadMorePostsIfNeeded() {
        print("😈😈😈😈😈 вызов функции при скролле")
        
        // Добавляем проверку на canLoadMorePosts
        guard !isLoadingMore && viewModel.canLoadMorePosts else {
            print("⚠️⚠️⚠️⚠️⚠️ Уже загружаем или больше нечего грузить")
            return
        }
        
        isLoadingMore = true
        
        if !pypePage {
            // лента достижений и целей
            viewModel.loadMorePosts(typePostDocument: "postAchivementsData") { newPosts in
                print("🙏🏻🙏🏻🙏🏻вызов loadMorePosts для postAchivementsData")
                print("число в массиве arrayPostGoalAndAchievement до!! = \(viewModel.arrayPostGoalAndAchievement.count)")
                
                DispatchQueue.main.async {
                    print("✅ Загружено \(newPosts.count) новых постов")
                    
                    if !newPosts.isEmpty {
                        viewModel.arrayPostGoalAndAchievement.append(contentsOf: newPosts)
                    }
                    
                    isLoadingMore = false
                    print("число в массиве после \(viewModel.arrayPostGoalAndAchievement.count)")
                    
                    // Если новых постов нет, отмечаем что страницы закончились
                    if newPosts.isEmpty {
                        print("🎯 Все посты загружены для postAchivementsData")
                    }
                }
            }
        } else {
            // лента событий
            viewModel.loadMorePosts(typePostDocument: "postActionsData") { newPosts in
                print("🙏🏻вызов loadMorePosts🙏🏻")
                print("число в массиве до!! \(viewModel.arrayActionsPost.count)")
                
                DispatchQueue.main.async {
                    if !newPosts.isEmpty {
                        viewModel.arrayActionsPost.append(contentsOf: newPosts)
                    }
                    
                    isLoadingMore = false
                    print("число в массиве после \(viewModel.arrayActionsPost.count)")
                    
                    if newPosts.isEmpty {
                        print("🎯 Все посты загружены для postActionsData")
                    }
                }
            }
        }
    }
    
    /// Показать алерт с предложением открыть настройки
    private  func showSettingsAlert() {
        // алерт с переходом в настройки
       // print("🍅🍅🍅нет разрешения на фото!!!")
        showAlertPhoto = true
    }
   
    
    var body: some View {
        ZStack {
            
            
            
            VStack(alignment: .center) {
                
//                                ///  TITLE  top
//                                HStack {
//                                    Text(textTitle)
//                                }
                
                /// топ бар строка с поиском по нужныи городам для страницы с событиями
                if showTopSearchBar == true {
                    HStack(spacing: 0) {
                        TextField("Москва", text: $textFieldPlaceActions, onCommit: {
                            print("поиск по месту событий")
                            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        })
                        .font(.system(size: 16, weight: .bold))
                        .padding(.vertical, 9)
                        .padding(.horizontal, 8)
                        .background(Color.gray.opacity(0.5))
                        .cornerRadius(10)
                        .foregroundStyle(.black)
                        .submitLabel(.done)
                        .frame(height: 30)
                        .frame(maxWidth: .infinity)
                        .padding(.leading, 0)
                        .multilineTextAlignment(.center)
//                        .onChange(of: textFieldPlaceActions) {
//                            //showError = !viewModel.checkWord(text: textFieldPlaceActions)
//                        }
                        .foregroundStyle(showError ? .red.opacity(0.6) : .blue)
                        .animation(.easeInOut, value: showError)
                        
                        
                        Spacer()
                        
                        
                        Button(action: {
                            
                            isLoading = true
                            print("Кнопка поиска нажата - поиск в \(textFieldPlaceActions)")
                            
                            YandexDBManager.shared.searchPostsByType(typePost: textFieldPlaceActions) { rezaltPosts in
                                switch rezaltPosts {
                                    
                                case .success(let allPosts):

                                    print("🫣чило постов : \(allPosts.count)")
                                    viewModel.arrayActionsPost = allPosts
                                    
                                    tapShowAllMyPostsAction = true // для тул бара - чтобы кнопка назад загрузила снова все посты
                                    
                                case .failure(let error):
                                    
                                    print("Ошибка при загрузке постов: \(error.localizedDescription)")
                                }

                                isLoading = false
                            }
                            

                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 16))
                                
                                Text("Искать")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(10)
                        }
                        
                        
                        
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 35)
                }
                
                Spacer() //----------------------------------------------------------------------------
                
                

                /// лента достижений и целей
                if !pypePage {
                    ZStack {
                        ScrollViewReader { proxy in
                            ScrollView(.vertical, showsIndicators: false) {
                                LazyVStack(spacing: 8) {
                                    Color.clear
                                        .frame(height: 10)
                                    
                                    ForEach(viewModel.arrayPostGoalAndAchievement.indices, id: \.self) { index in
                                        let post = viewModel.arrayPostGoalAndAchievement[index]
                                        
                                        GoalAchievementPostView(
                                            post: post,
                                            index: index,
                                            isPhoto: isPhoto,
                                            storage: storage,
                                            redactCardGoalVSachivements: $redactCardGoalVSachivements,
                                            idSelectedPost: $idSelectedPost,
                                            indexSelectedPost: $indexSelectedPost,
                                            alertDeleteCardGoalVSachivements: $alertDeleteCardGoalVSachivements,
                                            sendShowComplaint: $sendShowComplaint,
                                            fullscreenImageId: $fullscreenImageId,
                                            isPhotoPickerPresented: $isPhotoPickerPresented,
                                            selectedPhoto: $selectedPhoto,
                                            photoImage: $photoImage,
                                            postTextMess: $postTextMess,
                                            idUserBADviolator: $idUserBADviolator,
                                            userGOOGpersonSender: $userGOOGpersonSender,
                                            idDocument: $idDocument,
                                            typeDocument: $typeDocument,
                                            collection: $collection,
                                            text: $text,
                                            viewModel: viewModel
                                        )
                                        .id(index)
                                        .onAppear {
                                            visibleItems.insert(index)
                                            checkForLoadMore(index: index)
                                        }
                                        .onDisappear {
                                            visibleItems.remove(index)
                                        }
                                    }
                                
                                    
                                    if isLoadingMore {
                                        ProgressView()
                                            .padding()
                                            .frame(height: 50)
                                    }
                                    
                                    Color.clear
                                        .frame(height: 10)
                                }
                               
                            }
                           
                            .onAppear {
                                scrollViewProxy = proxy
                            }
                        }
                      
                        .simultaneousGesture(
                            DragGesture()
                                .onChanged { value in
                                    if value.translation.height > 150 {
                                        redactCardGoalVSachivements = false
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    }
                                }
                        )
                    }
                   
                    .animation(.easeInOut(duration: 0.3), value: pypePage)
                    .padding(.bottom, 0)
                }
       
                
   
                /// лента событий
                if pypePage {
                    ZStack {
                        ScrollViewReader { proxy in
                            ScrollView(.vertical, showsIndicators: false) {
                                LazyVStack(spacing: 8) {
                                    Color.clear
                                        .frame(height: 10)
                                    
                                    ForEach(viewModel.arrayActionsPost.indices, id: \.self) { index in
                                        let post = viewModel.arrayActionsPost[index]
                                        
                                        ActionPostView(
                                            post: post,
                                            index: index,
                                            isPhoto: isPhoto,
                                            storage: storage,
                                            redactCardAction: $redactCardAction,
                                            idSelectedPost: $idSelectedPost,
                                            indexSelectedPost: $indexSelectedPost,
                                            alertDeleteCardActionDelete: $alertDeleteCardActionDelete,
                                            sendShowComplaint: $sendShowComplaint,
                                            fullscreenImageId: $fullscreenImageId,
                                            isPhotoPickerPresented: $isPhotoPickerPresented,
                                            selectedPhoto: $selectedPhoto,
                                            photoImage: $photoImage,
                                            postTextMess: $postTextMess,
                                            idUserBADviolator: $idUserBADviolator,
                                            userGOOGpersonSender: $userGOOGpersonSender,
                                            idDocument: $idDocument,
                                            typeDocument: $typeDocument,
                                            collection: $collection,
                                            text: $text,
                                            textComment: $textComment,
                                            viewModel: viewModel
                                        )
                                        .id(index)
                                        .onAppear {
                                            visibleItems.insert(index)
                                            checkForLoadMore(index: index)
                                        }
                                        .onDisappear {
                                            visibleItems.remove(index)
                                        }
                                    }
                                    
                                    
                                    if isLoadingMore {
                                        ProgressView()
                                            .padding()
                                            .frame(height: 50)
                                    }
                                    
                                    Color.clear
                                        .frame(height: 10)
                                }
                            }
                            .onAppear {
                                scrollViewProxy = proxy
                            }
                        }
                        .simultaneousGesture(
                            DragGesture()
                                .onChanged { value in
                                    if value.translation.height > 150 {
                                        redactCardAction = false
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    }
                                }
                        )
                    }
                    .animation(.easeInOut(duration: 0.3), value: pypePage)
                    .padding(.bottom, 0)
                }
         
                
               // Spacer()
                
            
                /// BOTTON tap-bar
                HStack {
                    ZStack {
                        
//                        Rectangle()
//                            .cornerRadius(30)
//                            .frame(width: UIScreen.main.bounds.width - 20)
//                            .frame(height: 60)
//                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barFont)
//                            .blur(radius: 3)
//
//                            .overlay(
//                                RoundedRectangle(cornerRadius: 30)
//                                    .stroke(.white.opacity(0.3), lineWidth: 1)
//                            )
//                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        
                        // кнопки
                        HStack {
                            
                            /// 1. левая -  лента достижений
                            VStack(alignment: .center) {
                                Button(action: {
                                    print("тап лента достижений")
                                    
                                    
                                    pypePage = false
                                    textTitle = "Лента целей и достижений"
                                    showTopSearchBar = false
                                    
                                }) {
                                    
                                    Text("Лента")
                                        .padding(5)
                                        .frame(width: UIScreen.main.bounds.width / 2 - 60)
                                    //                        .background(Color.green)
                                        .cornerRadius(10)
                                       // .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                    
                                        .background( pypePage ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG.opacity(0.2) : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG )
                                    
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                        .cornerRadius(15)
                                    
                                }
                                //  .buttonStyle(AuthButtonStyle())
                                
                            }
                            .frame(maxWidth: .infinity)
                            
                            
                            /// 2. Центральная кнопка =================
                            VStack(alignment: .center) {
                                Button(action: {
                                    
                                    if pypePage {
                                        print("добавить событие ")
                                        showCardAction = true
                                    } else {
                                        print("добавить достижение")
                                        showCardGoalVSachivements = true
                                    }

                                }) {
                                    Image(systemName: "plus.circle")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 40, height: 40)
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG)
                                        .background(  viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG )
                                        .cornerRadius(100)
                                }
                                .offset(y: 0)
                                
                            }
                            .frame(maxWidth: .infinity)
                            
                            /// 3. правая кнопка ======================
                            VStack(alignment: .center) {
                                Button(action: {
                                    print("нажал события в городе")
                                    
                                    pypePage = true
                                    textTitle = "Cобытия / помощь в городе:"
                                    showTopSearchBar = true
                                    
                                    
                                }) {
                                    
                                    Text("события")
                                        .padding(5)
                                        .frame(width: UIScreen.main.bounds.width / 2 - 60)
                                    //                        .background(Color.green)
                                        .cornerRadius(10)
                                        .background( pypePage ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG : viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG.opacity(0.2) )
                                    
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                        .cornerRadius(15)
                                }
                            
                                
                            }
                            .frame(maxWidth: .infinity)
                            //==========================================
                        }
                        .padding(.leading, 35)
                        .padding(.trailing, 35)
                        .background(Color.clear)
                        
                    }
                    .frame(width: UIScreen.main.bounds.width - 40)
                    .frame(height: 40)
                    .padding(.bottom, 5)
                    .zIndex(1)
                    .background(Color.clear)
                    .cornerRadius(30)
                }
                .padding(.bottom, 0)
            
 
 
            }


            /// добавить событие
            if showCardAction {
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.7))
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height + 20)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                print("скрыть showCardAction")
                                showCardAction = false
                            }
                        }
                    
                    
                    
                    
                    ScrollView(.vertical) {
                        Color.clear
                            .frame(height: 100)
                        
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
                                
                                
                                
                                Text("Создать событие")
                                    .font(.title2).fontWeight(.bold)
                                
                                
                                VStack{
                                    Text("Место проведения (город)")
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 20)
                                    /// часть с типом
                                    HStack {
                                        DynamicHeightTextEditor(text: $textPlaceCardAction, minHeight: 35, maxHeight: 40, lineLimit: 1)
                                            .font(.title2)
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(10)
                                            .focused($textPlaceCardActionFocus)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10) // Убрал дублирующий overlay
                                                    .stroke(textPlaceCardActionFocus ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textPlaceCardActionFocus)
                                            .padding(.horizontal, 10)
                                            .multilineTextAlignment(.center)
                                            .onAppear {
                                                textPlaceCardAction = ""
                                            }
                                            .submitLabel(.done)
                                            .onChange(of: textPlaceCardAction) {  newValue in
                                                // Удаляем переносы строк
                                                if newValue.contains("\n") {
                                                    textPlaceCardAction = newValue.replacingOccurrences(of: "\n", with: "")
                                                }
                                                
                                                if textPlaceCardAction != "" {
                                                    if viewModel.checkWord(text: newValue) {
                                                        print("успешная проверка на плохие слова")
                                                    } else {
                                                        textPlaceCardActionError = true
                                                        textPlaceCardAction = ""
                                                    }
                                                }
                                            }
                                            .onSubmit {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            .alert("Ошибка", isPresented: $textPlaceCardActionError) {
                                                Button("OK", role: .cancel) {
                                                    textPlaceCardActionError = false
                                                    textPlaceCardAction = "Оренбург"
                                                }
                                            } message: {
                                                Text(textPlaceCardAction)
                                            }
                                    }
                                    .padding(.horizontal, 0)
                                }.padding(.top, 15)
                                
                                
                                VStack{
                                    Text("Заголовок")
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 20)
                                    /// часть с заголовок
                                    HStack {
                                        
                                        
                                        DynamicHeightTextEditor(text: $textTitleCardAction, minHeight: 60, maxHeight: 100, lineLimit: 3)
                                            .font(.title2)
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(10)
                                            .focused($textTitleCardActionFocus)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(textTitleCardActionFocus ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textTitleCardActionFocus)
                                            .padding(.horizontal, 10)
                                            .multilineTextAlignment(.center)
                                            .onAppear {
                                                textTitleCardAction = ""
                                            }
                                            .submitLabel(.done)
                                            .onChange(of: textTitleCardAction) {  newValue in
                                                if !viewModel.checkWord(text: newValue) {
                                                    textTitleCardActionError = true
                                                    textTitleCardAction = ""
                                                }
                                            }
                                            .onSubmit {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            .alert("Ошибка", isPresented: $textTitleCardActionError) {
                                                Button("OK", role: .cancel) {
                                                    textTitleCardActionError = false
                                                }
                                            } message: {
                                                Text(textTitleCardAction)
                                            }
                                    }
                                    .padding(.horizontal, 0)
                                }.padding(.top, -5)
                                
                                
                                VStack{
                                    Text("Расскажите подробнее")
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                        .padding(.leading, 20)
                                    /// часть с описанием
                                    HStack {
                                        
                                        
                                        
                                        DynamicHeightTextEditor(text: $textDiscriptionCardAction, minHeight: 120, maxHeight: 450, lineLimit: 150)
                                            .font(.callout)
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(10)
                                            .focused($textDiscriptionCardActionFocus)
                                           
                                            .animation(.easeInOut(duration: 0.2), value: textDiscriptionCardActionFocus)
                                            .padding(.horizontal, 10)
                                            .multilineTextAlignment(.leading)
                                        
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 11)
                                                    .stroke(textDiscriptionCardActionFocus ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textDiscriptionCardActionFocus)
                                            .onAppear {
                                                textDiscriptionCardAction = ""
                                            }
                                            .submitLabel(.done)
                                            .onChange(of: textDiscriptionCardAction) {   newValue in
                                                if  !viewModel.checkWord(text: newValue) {
                                                    textDiscriptionCardActionError = true
                                                    textDiscriptionCardAction = ""
                                                }
                                            }
                                            .onSubmit {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            .alert("Ошибка", isPresented: $textDiscriptionCardActionError) {
                                                Button("OK", role: .cancel) {
                                                    textDiscriptionCardActionError = false
                                                }
                                            } message: {
                                                Text(textDiscriptionCardAction)
                                            }
                                    }
                                    .padding(.horizontal, 0)
                                }.padding(.top, -5)
                                
                                
                                Divider()
                                    .padding(.horizontal, 20)
                                
                                /// загрузка в облако фото
                                ZStack {
                                    if let image = photoImageAction {
                                        Image(uiImage: image)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: UIScreen.main.bounds.width - 40, height: UIScreen.main.bounds.width / 2 + 40)
                                            .clipShape(RoundedRectangle(cornerRadius: 25))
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
                                                        photoImageAction = image
                                                    }
                                                }
                                            }
                                    } else {
                                        Image("1007")
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: UIScreen.main.bounds.width - 40, height: UIScreen.main.bounds.width / 2 + 40)
                                            .clipShape(RoundedRectangle(cornerRadius: 25))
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
                                                        self.photoImageAction = image
                                                    }
                                                }
                                            }
                                    }
                                }
                                .padding(.horizontal, 20)
                                
                                
                                
                                /// Кнопки внизу
                                HStack(spacing: 20) {
                                    Button("Отмена") {
                                        showCardAction = false
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                    .cornerRadius(10)
                                    
                                    Button("Опубликовать") {
                                     
                                        
                                        var newidPost = UUID().uuidString
                                        
                                        let formatter = DateFormatter()
                                        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                                        let dateString = formatter.string(from: Date())
                                        
                                        storage.uploadImage( self.photoImageAction ??  UIImage(), userId: newidPost) { result in
                                            
                                            switch result {
                                                
                                            case .success(let url):
                                                
                                                let newPost = postAchivementsData(
                                                    nameAutor: self.viewModel.userProfile.name  ,
                                                    idAutor: self.viewModel.myidProffile ,  // мой родной id
                                                    urlImageAutor: self.viewModel.userProfile.avatar ,
                                                    professionAutor: self.viewModel.userProfile.profession ,
                                                    townAutor: self.viewModel.userProfile.placeOfResidence ,
                                                    counrtyAutor: self.viewModel.userProfile.country ,
                                                    ratingAutor: self.viewModel.userProfile.rating ,
                                                    
                                                    typePost: self.textPlaceCardAction ,
                                                    titlePost: self.textTitleCardAction ,
                                                    descriptionPost: self.textDiscriptionCardAction ,
                                                    urlImagePost: url.absoluteString ,
                                                    isPhoto: "true",
                                                    reactionsInfo: [:],
                                                    countReactions: "0",
                                                    idPost: newidPost ,                 // id поста
                                                    dataCreated: dateString)
                                                
                                                // сохраняю пост локально
                                                DispatchQueue.main.async {
                                                    //viewModel.arrayActionsPost.append(newPost)
                                                    viewModel.arrayActionsPost.insert(newPost, at: 0)
                                                }

                                                DispatchQueue.main.async {
                                                    //сохранить на f-b
                                                    viewModel.addPost(newPost: newPost, typePostDocument: "postActionsData" )
                                                    
                                                    
//                                                    Task {
//                                                        do{
//                                                            try await
                                                            YandexDBManager.shared.updateCountActions(countСountActions: viewModel.userProfile.countActions, uidUSER: viewModel.myidProffile)
                                                            
                                                            viewModel.userProfile.countActions += 1
//                                                        } catch {
//                                                            print("ошибка (в добавлении поста целей) при обновлении числа моей активности ")
//                                                        }
//                                                    }
                                                    
                                                   
                                                }
                                                
                                            case .failure(let error):
                                                print("Ошибка загрузки в яндекс фото поста: \(error.localizedDescription)")
                                            }
                                        }
                                        
                                        showCardAction = false
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                    .cornerRadius(10)
                                }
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
                            //    print("скрол вниз11")
                                
                                if value.translation.height > 100 {
                           //         print("скрол вниз22")
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            }
                    )
                }
                .animation(.easeInOut(duration: 0.3), value: showCardAction)
            }
                
            
            /// добавить цель - достижение
            if showCardGoalVSachivements {
                
                ZStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.7))
                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height + 20)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                print("скрыть showCardAction")
                                showCardGoalVSachivements = false
                            }
                        }

                    ScrollView(.vertical) {
                        Color.clear
                            .frame(height: 100)
                        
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
                                
                                
                                
                                Text("Добавиль цель или достижение")
                                    .font(.title2).fontWeight(.bold)
                                
                                
                                VStack{
                                    Text("Укажите, это достижение или цель?")
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 20)
                                    
                                    /// часть с типом
                                    HStack {
                                        DynamicHeightTextEditor(text: $textPlaceCardAction, minHeight: 35, maxHeight: 40, lineLimit: 1)
                                            .font(.title2)
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(10)
                                            .focused($textPlaceCardActionFocus)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10) // Убрал дублирующий overlay
                                                    .stroke(textPlaceCardActionFocus ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textPlaceCardActionFocus)
                                            .padding(.horizontal, 10)
                                            .multilineTextAlignment(.center)
                                            .onAppear {
                                                textPlaceCardAction = "Цель"
                                            }
                                            .disabled(true) // Блокирует ввод
                                            .contentShape(Rectangle()) //область
                                            .onTapGesture {
                                                if textPlaceCardAction == "Цель" {
                                                    textPlaceCardAction = "Достижение"
                                                } else {
                                                    textPlaceCardAction = "Цель"
                                                }
                                            }
                                        
                                        
                                    }
                                    .padding(.horizontal, 0)
                                }.padding(.top, 15)
                                
                                
                                VStack{
                                    Text("Заголовок")
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.leading, 20)
                                    /// часть с заголовок
                                    HStack {
                                        
                                        
                                        DynamicHeightTextEditor(text: $textTitleCardAction, minHeight: 60, maxHeight: 100, lineLimit: 3)
                                            .font(.title2)
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(10)
                                            .focused($textTitleCardActionFocus)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(textTitleCardActionFocus ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textTitleCardActionFocus)
                                            .padding(.horizontal, 10)
                                            .multilineTextAlignment(.center)
                                            .onAppear {
                                                textTitleCardAction = ""
                                            }
                                            .submitLabel(.done)
                                            .onChange(of: textTitleCardAction) {  newValue in
                                                if !viewModel.checkWord(text: newValue) {
                                                    textTitleCardActionError = true
                                                    textTitleCardAction = ""
                                                }
                                            }
                                            .onSubmit {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            .alert("Ошибка", isPresented: $textTitleCardActionError) {
                                                Button("OK", role: .cancel) {
                                                    textTitleCardActionError = false
                                                }
                                            } message: {
                                                Text(textTitleCardAction)
                                            }
                                    }
                                    .padding(.horizontal, 0)
                                }.padding(.top, -5)
                                
                                
                                VStack{
                                    Text("Расскажите подробнее")
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                        .padding(.leading, 20)
                                    /// часть с описанием
                                    HStack {
                                        
                                        
                                        
                                        DynamicHeightTextEditor(text: $textDiscriptionCardAction, minHeight: 120, maxHeight: 450, lineLimit: 150)
                                            .font(.callout)
                                            .scrollContentBackground(.hidden)
                                            .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG.opacity(0.5))
                                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                            .cornerRadius(10)
                                            .focused($textDiscriptionCardActionFocus)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 20)
                                                    .stroke(textDiscriptionCardActionFocus ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                            )
                                            .animation(.easeInOut(duration: 0.2), value: textDiscriptionCardActionFocus)
                                            .padding(.horizontal, 10)
                                            .multilineTextAlignment(.leading)
                                        
                                        
                                           
                                            .animation(.easeInOut(duration: 0.2), value: textDiscriptionCardActionFocus)
                                            .onAppear {
                                                textDiscriptionCardAction = ""
                                            }
                                            .submitLabel(.done)
                                            .onChange(of: textDiscriptionCardAction) {   newValue in
                                                if  !viewModel.checkWord(text: newValue) {
                                                    textDiscriptionCardActionError = true
                                                    textDiscriptionCardAction = ""
                                                }
                                            }
                                            .onSubmit {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            .alert("Ошибка", isPresented: $textDiscriptionCardActionError) {
                                                Button("OK", role: .cancel) {
                                                    textDiscriptionCardActionError = false
                                                }
                                            } message: {
                                                Text(textDiscriptionCardAction)
                                            }
                                    }
                                    .padding(.horizontal, 0)
                                }.padding(.top, -5)
                                
                                
                                Divider()
                                    .padding(.horizontal, 20)
                                
                                /// загрузка в облако фото
                                ZStack {
                                    if let image = photoImage {
                                        // Вычисляем соотношение сторон
                                        let imageRatio = image.size.height / image.size.width
                                        // Вычисляем динамическую высоту
                                        let dynamicHeight = (UIScreen.main.bounds.width - 40) * imageRatio
                                        
                                        Image(uiImage: image)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: UIScreen.main.bounds.width - 40, height: dynamicHeight)
                                            .clipShape(RoundedRectangle(cornerRadius: 25))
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
                                                            showSettingsAlert()
                                                        default:
                                                            print("Доступ не предоставлен")
                                                        }
                                                    }
                                                }
                                            }
                                    } else {
                                        
                                        Image("1007")
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: UIScreen.main.bounds.width - 40, height: UIScreen.main.bounds.width / 2 + 40)
                                            .clipShape(RoundedRectangle(cornerRadius: 25))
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
                                                            showSettingsAlert()
                                                        default:
                                                            print("Доступ не предоставлен")
                                                        }
                                                    }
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
                                            photoImage = image
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                                
                                /// Кнопки внизу
                                HStack(spacing: 20) {
                                    Button("Отмена") {
                                        showCardGoalVSachivements = false
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeDelete)
                                    .cornerRadius(10)
                                    
                                    Button("Опубликовать") {
                                        
                                        var newidPost = UUID().uuidString
                                        
                                        let formatter = DateFormatter()
                                        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                                        let dateString = formatter.string(from: Date())
                                        
                                        
                                        
                                        storage.uploadImage( self.photoImage ??  UIImage(), userId: newidPost) { result in
                                            
                                            switch result {
                                                
                                            case .success(let url):
                                                
                                                let newPost = postAchivementsData(
                                                    nameAutor: self.viewModel.userProfile.name  ,
                                                    idAutor: self.viewModel.myidProffile ,  // мой родной id
                                                    urlImageAutor: self.viewModel.userProfile.avatar , // avat phot
                                                    professionAutor: self.viewModel.userProfile.profession ,
                                                    townAutor: self.viewModel.userProfile.placeOfResidence ,
                                                    counrtyAutor: self.viewModel.userProfile.country ,
                                                    ratingAutor: self.viewModel.userProfile.rating ,
                                                    typePost: self.textPlaceCardAction ,
                                                    titlePost: self.textTitleCardAction ,
                                                    descriptionPost: self.textDiscriptionCardAction ,
                                                    urlImagePost: url.absoluteString ,
                                                    isPhoto: "true",
                                                    reactionsInfo: [:],
                                                    countReactions: "0",
                                                    idPost: newidPost ,                 // id поста
                                                    dataCreated: dateString)
                                                
                                                DispatchQueue.main.async {
                                                    // сохраняю пост локально
                                                    //viewModel.arrayPostGoalAndAchievement.append(newPost) // но нужно и обновить экран
                                                   
                                                        //viewModel.arrayActionsPost.append(newPost)
                                                        viewModel.arrayPostGoalAndAchievement.insert(newPost, at: 0)
                                                    
                                                }
                                                
                                                DispatchQueue.main.async {
                                                    //сохранить на f-b
                                                    viewModel.addPost(newPost: newPost, typePostDocument: "postAchivementsData" )
                                                    
                                                    //обновление числа активностей
//                                                    Task {
//                                                        do{
//                                                            try await
                                                            YandexDBManager.shared.updateCountActions(countСountActions: viewModel.userProfile.countActions, uidUSER: viewModel.myidProffile)
                                                            
                                                            viewModel.userProfile.countActions += 1
//                                                        } catch {
//                                                            print("ошибка (в добавлении поста целей) при обновлении числа моей активности ")
//                                                        }
//                                                    }
                                                    
                                                }
                                                
                                            case .failure(let error):
                                                print("Ошибка загрузки в яндекс фото поста: \(error.localizedDescription)")
                                            }
                                        }

                                        showCardGoalVSachivements = false
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                    .cornerRadius(10)
                                }
                                .padding(.horizontal, 20)
                                .padding(.bottom, 20)
                            }
                            .padding(.vertical, 20)
                        }
                        .padding(.horizontal, 10)
                        
                        Color.clear
                            .frame(height: 380)
                     }
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                           //     print("скрол вниз11")
                                
                                if value.translation.height > 100 {
                         //           print("скрол вниз22")
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            }
                    )
                }
                .animation(.easeInOut(duration: 0.3), value: showCardGoalVSachivements)
                
            }
              
            
            /// ФОРМА ЖАЛОБЫ НА ПОСТ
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
                                     
                                        /// 1  сразу отправка жалобы модераторам на пост
                                        
                                        YandexDBManager.shared.sendComplaintAllBaseData(
                                            postTextMess: self.postTextMess,
                                            idUserBADviolator: self.idUserBADviolator,
                                            userGOOGpersonSender: self.userGOOGpersonSender,
                                            idDocument: self.idDocument,
                                            typeDocument: self.typeDocument,
                                            collection: self.collection,
                                            text: "жалоба на пост в ленте",
                                            textComment: self.textCamplaint
                                        ) { result in
                                            
                                            switch result {
                                            case .success:
                                                print("✅✅😎😎😎✅✅ жалоба успешно сохранена")
                                                DispatchQueue.main.async {
                                                    alertShowComplaint = true
                                                }
                                                
                                            case .failure(let error):
                                                print("❌ ошибка отправки жалобы: \(error.localizedDescription)")
                                                // Обработка ошибки
                                            }
                                        }
                                        
                                        /// 2     получаю данные юзера
                                        YandexDBManager.shared.getUserInfo(uid: self.idUserBADviolator) { name, profession, profileUserData in
                                            // print("😎😎😎😎✅✅✅😎😎😎😎😎че пришло \(profileUserData)")
                                            viewModel.allUsersInfo = profileUserData
                                        }
                                        
                                        let complaints = viewModel.allUsersInfo
                                        
                                        
                                        
                                        /// 3       обновляю число жалоб самого юзера
                                        //проверка наличия в allidComplaintUsers моего id (ставил ли я уже ему жалобу или нет)
                                        if complaints.allidComplaintUsers.contains(viewModel.myidProffile)  {
                                            // если  уже ставил - то ничего не делать
                                        } else {
                                            // если не ставил - то обновить два поля этого пользователя чере зфункцию (число жалоб + добавить в массив мой id )
                                            
                                            
                                            YandexDBManager.shared.updateCountComplaint(
                                                countComplaintUser: complaints.countComplaint,
                                                uidUSER: self.idUserBADviolator,
                                                dataUsers: complaints.allidComplaintUsers,
                                                myId: viewModel.myidProffile) { success, errorrrr in
                                                    
                                                    DispatchQueue.main.async {
                                                        if success {
                                                            print("✅ Данные успешно отправлены на обновление  ОБНОВЛЕНИЕ ПОЛЯ countComplaint НУЖНОГО ЮЗЕРА + ДОБАВЛЕНИЕ ЖАЛОБЫ")
                                                        } else {
                                                            print("❌ Ошибка обновления:  ОБНОВЛЕНИЕ ПОЛЯ countComplaint НУЖНОГО ЮЗЕРА + ДОБАВЛЕНИЕ ЖАЛОБЫ\(errorrrr ?? "unknown")")
                                                        }
                                                        
                                                    }
                                                }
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
                         //       print("скрол вниз11")
                                
                                if value.translation.height > 100 {
                         //           print("скрол вниз22")
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                }
                            }
                    )
                }
                .animation(.easeInOut(duration: 0.3), value: showCardAction)
            }
            
   
            if isLoading {
                Color.black.opacity(0.1)
                           .ignoresSafeArea()
                           .allowsHitTesting(false) // Блокировка нажатий
                LoadingOverlay2()
            }
            
            
            //  onBoadr_Alert 4
            if let alerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
               alerts.count > 4,
               alerts[4] == false {

                CustomAlertViewOnboard(
                    imageName: "RectangleBotttomCenter",
                    text: "\nЛента целей - поделись целями\nи найди единомышленников!\n\nСобытия - находи и создавай\nмероприятия в нужном городе!\n\n",
                    width: 255,
                    height: 150,
                    onDismiss: {
                        isVisible_4 = false
//
//                        // Получаю, изменяю и сохраняю массив
                                   if var updatedAlerts = UserDefaults.standard.array(forKey: "key_1_enter") as? [Bool],
                                          updatedAlerts.count > 0 {
                                          updatedAlerts[4] = true
                  UserDefaults.standard.set(updatedAlerts, forKey: "key_1_enter")
                                   }
//
                        print("тап по алерту 3")
                    })
                .zIndex(2001)
                .opacity(isVisible_4 ? 1 : 0)
                .animation(.easeInOut(duration: 0.2), value: isVisible_4)
                .offset(x: 0, y: 300)
            }
            
            
         }
        .ignoresSafeArea(.container, edges: .bottom)
     
        
        
        .addSwipeBackGesture {  // свайп
 
            
            
            router.navigateBack()
            // dismiss() //закр экран
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .padding(.top, -20)
        
        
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
        
        //MARK: =   алерт при успехе отправки жалобы на пост
        .alert("Отлично!", isPresented: $alertShowComplaint) {
            Button("OK", role: .cancel) {
                alertShowComplaint = false
            }
        } message: {
            Text("Жалоба передана администраторам, спасибо за помощь!")
        }
        
        
        
        //MARK:  алерт удаления поста целей   postAchivementsData
   //     idSelectedPost = post.idPost
    //    indexSelectedPost = index
        .alert("Подтверждение удаления", isPresented: $alertDeleteCardGoalVSachivements) {
            Button("Отмена", role: .cancel) {
                alertDeleteCardGoalVSachivements = false
            }
            Button("Удалить пост", role: .destructive) {
                                                                   
                YandexDBManager.shared.deletePost(typePostDocument: "postAchivementsData" , idPost: idSelectedPost) { _ in }
                
                redactCardAction.toggle()
                
                //удаляю локально пост
                if let index = viewModel.arrayPostGoalAndAchievement.firstIndex(where: { $0.idPost == idSelectedPost }) {
                    viewModel.arrayPostGoalAndAchievement.remove(at: index)
                }
                alertDeleteCardGoalVSachivements = false
            }
            
        } message: {
            Text("Вы уверены, что хотите удалить пост?")
        }
        
        
        
        //MARK:  алерт удаления поста целей   postActionsData
        .alert("Подтверждение удаления", isPresented: $alertDeleteCardActionDelete) {
            Button("Отмена", role: .cancel) {
                alertDeleteCardActionDelete = false
            }
            Button("Удалить пост", role: .destructive) {
                                                                   
                YandexDBManager.shared.deletePost(typePostDocument: "postActionsData" , idPost: idSelectedPost) { _ in }
                
                redactCardAction.toggle()
                
                //удаляю локально пост
                if let index = viewModel.arrayActionsPost.firstIndex(where: { $0.idPost == idSelectedPost }) {
                    viewModel.arrayActionsPost.remove(at: index)
                }
                alertDeleteCardActionDelete = false
            }
        } message: {
            Text("Вы уверены, что хотите удалить пост?")
        }
        
        
        
        
        
        
        
      /*  .toolbar { // Ambiguous use of 'toolbar(content:)'
            
            /// верхняя навиг панель
            if !showCardGoalVSachivements && !showCardAction {
                
                // Кнопка "Назад" слева
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        /// Выход
                      
                        
                        if tapShowAllMyPostsAction { // если нахожусь в своих постах событий
                            isLoading = true
                            
                            //MARK: посты событий в городе - загрузка
                            
                            viewModel.getAllPosts(typePostDocument: "postActionsData") { allPosts, lastDocument in
                                print("Всего постов: \(allPosts.count)")
                                
                                viewModel.arrayActionsPost = allPosts
                                
                                isLoading = false
                                for post in allPosts {
                                    print("Заголовок: \(post.titlePost)")
                                }
                                
                                // ✅ ИСПРАВЛЕНО: убрано .documentID
                                if let lastDoc = lastDocument {
                                    print("Последний документ для пагинации: \(lastDoc)") // просто lastDoc
                                }
                                
                                tapShowAllMyPostsAction = false
                            }
                            
                        }

                        if tapShowAllMyPostsGoalsAndAchivements { // если нахожусь в своих постах целей и достиж
                            isLoading = true
                            //MARK: посты цели и достижения загрузка
                            
                            viewModel.getAllPosts(typePostDocument: "postAchivementsData") { allPosts, lastDocument in
                                print("Всего постов: \(allPosts.count)")
                                
                                viewModel.arrayPostGoalAndAchievement = allPosts

                                isLoading = false
                                for post in allPosts {
                                    print("Заголовок: \(post.titlePost)")
                                }
                                
                                // ✅ ИСПРАВЛЕНО: убрано .documentID
                                if let lastDoc = lastDocument {
                                    print("Последний документ для пагинации: \(lastDoc)") // просто lastDoc
                                }
                                
                                tapShowAllMyPostsGoalsAndAchivements = false
                            }
                            
                        }
                        
                        
                        if !tapShowAllMyPostsAction && !tapShowAllMyPostsGoalsAndAchivements {
                            router.navigateBack()
                        }
                       
                        
                        
                        
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                        }
                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    }
                }
                
                
                
                
                
                ToolbarItem(placement: .principal) {
                    ///  TITLE  top
                    HStack {

                        if   !tapShowAllMyPostsAction && !tapShowAllMyPostsGoalsAndAchivements {
                            
                            Text(textTitle)
                                .font(.system(size: 20, weight: .black, design: .default))
                                .lineLimit(2)
                            
                        } else {
                            
                            Text(textTitle + "\nМои посты")
                                .font(.system(size: 20, weight: .black, design: .default))
                                .lineLimit(2)
                            
                            Text("Мои посты")
                                .font(.system(size: 20, weight: .black, design: .default))
                                .lineLimit(2)
                            
                        }
                    }
                }

                //  кнопка справа
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        print(pypePage ? "нажал - показать мом события" : "нажал - показать мом цели и достижения")
                        
                        
                        // события
                        if pypePage {
                            print(" события показать мои посты")
                            isLoading = true
                            
                            tapShowAllMyPostsAction = true
                            
                            YandexDBManager.shared.findPostsByAuthor(idUser: viewModel.myidProffile, typeDocument: "postActionsData") { Result in
                                
                            
                                switch Result {
                                case .success(let allMyPosts):
                                    
                                    print("🫣чило постов : \(allMyPosts.count)")
                                    viewModel.arrayActionsPost = allMyPosts
                                    
                                case .failure(let error):
                                    
                                    print("Ошибка при загрузке постов: \(error.localizedDescription)")
                                    
                                }
                                isLoading = false
                            }
                           
                        }
                        
                        
                        // цели - достижения
                        if !pypePage {
                            isLoading = true
                            print(" достижения показать мои посты")
                            tapShowAllMyPostsGoalsAndAchivements = true
                            YandexDBManager.shared.findPostsByAuthor(idUser: viewModel.myidProffile, typeDocument: "postAchivementsData") { Result in
                                switch Result {
                                case .success(let allMyPosts):
                                    
                                    print("🫣чило постов : \(allMyPosts.count)")
                                    viewModel.arrayPostGoalAndAchievement = allMyPosts
                                    
                                case .failure(let error):
                                    
                                    print("Ошибка при загрузке постов: \(error.localizedDescription)")
                                    
                                }
                                isLoading = false
                            }
                        }
                        
                        
                        
                        
                    }) {
                        Image(systemName: "person.fill")
                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    }
                }
                
            }
            
            /// для клавиатуры
            ToolbarItemGroup(placement: .keyboard) {
                
                if redactCardGoalVSachivements || redactCardAction {
                    
                    Button("Отменить") {
                        if redactCardGoalVSachivements {
                            redactCardGoalVSachivements = false
                        }
                        
                        
                        if redactCardAction {
                            redactCardAction = false
                        }
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    
                    Spacer()
                    
                    Button("Сохранить") { //обновить данные поста
                        
                        // редактировать пост - цели и достижения
                        if redactCardGoalVSachivements {
                            redactCardGoalVSachivements = false
                            print("id поста для редактирования цели и достижений: \(idSelectedPost)")
                            
                         //   viewModel.arrayPostGoalAndAchievement[index].typePost
                            
                        print("все данные 🤬🤬🤬🤬🤬🤬🤬\(viewModel.arrayPostGoalAndAchievement)")
                            print("id = 🤬🤬🤬🤬🤬🤬🤬\(indexSelectedPost)")
                            
                            let newPost: postAchivementsData = postAchivementsData(
                                nameAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].nameAutor,
                                idAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].idAutor,
                                urlImageAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].urlImageAutor,
                                professionAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].professionAutor,
                                townAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].townAutor,
                                counrtyAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].counrtyAutor,
                                ratingAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].ratingAutor,
                                typePost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].typePost,
                                titlePost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].titlePost,
                                descriptionPost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].descriptionPost,
                                urlImagePost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].urlImagePost,
                                isPhoto: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].isPhoto,
                                reactionsInfo: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].reactionsInfo,
                                countReactions: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].countReactions,
                                idPost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].idPost,
                                dataCreated: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].dataCreated)
                            
                            viewModel.arrayPostGoalAndAchievement[indexSelectedPost] = newPost
                            YandexDBManager.shared.updatePost( nameCollection: "postAchivementsData", postId: idSelectedPost, updatedData: newPost, completion: { (error) in  })
                        }
                        
                        
                        // редактировать пост - события --------------------------------------
                        if redactCardAction {
                            redactCardAction = false
                            print("id поста для редактирования события: \(idSelectedPost)")
                            
                            print("все данные 🤬🤬🤬🤬🤬🤬🤬\(viewModel.arrayActionsPost)")
                                print("id = 🤬🤬🤬🤬🤬🤬🤬\(indexSelectedPost)")
                         
            
                            let newPost: postAchivementsData = postAchivementsData(
                                nameAutor: viewModel.arrayActionsPost[indexSelectedPost].nameAutor,
                                idAutor: viewModel.arrayActionsPost[indexSelectedPost].idAutor,
                                urlImageAutor: viewModel.arrayActionsPost[indexSelectedPost].urlImageAutor,
                                professionAutor: viewModel.arrayActionsPost[indexSelectedPost].professionAutor,
                                townAutor: viewModel.arrayActionsPost[indexSelectedPost].townAutor,
                                counrtyAutor: viewModel.arrayActionsPost[indexSelectedPost].counrtyAutor,
                                ratingAutor: viewModel.arrayActionsPost[indexSelectedPost].ratingAutor,
                                typePost: viewModel.arrayActionsPost[indexSelectedPost].typePost,
                                titlePost: viewModel.arrayActionsPost[indexSelectedPost].titlePost,
                                descriptionPost: viewModel.arrayActionsPost[indexSelectedPost].descriptionPost,
                                urlImagePost: viewModel.arrayActionsPost[indexSelectedPost].urlImagePost,
                                isPhoto: viewModel.arrayActionsPost[indexSelectedPost].isPhoto,
                                reactionsInfo: viewModel.arrayActionsPost[indexSelectedPost].reactionsInfo,
                                countReactions: viewModel.arrayActionsPost[indexSelectedPost].countReactions, // Thread 1: Fatal error: Index out of range
                                idPost: viewModel.arrayActionsPost[indexSelectedPost].idPost,
                                dataCreated: viewModel.arrayActionsPost[indexSelectedPost].dataCreated)
                            
                       //     viewModel.arrayActionsPost[indexSelectedPost]
                            
                            viewModel.arrayActionsPost[indexSelectedPost] = newPost
                            YandexDBManager.shared.updatePost( nameCollection: "postActionsData", postId: idSelectedPost, updatedData: newPost, completion: { (error) in  })
                        }
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    
                    
                }
            }

        }
      */
        
        .toolbar {
            // Для клавиатуры всегда показываем (или скрываем через opacity/disabled)
            ToolbarItemGroup(placement: .keyboard) {
                if redactCardGoalVSachivements || redactCardAction {
                    Button("Отменить") {
                        if redactCardGoalVSachivements {
                            redactCardGoalVSachivements = false
                        }
                        if redactCardAction {
                            redactCardAction = false
                        }
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    
                    Spacer()
                    
                    Button("Сохранить") {
                        if redactCardGoalVSachivements {
                            redactCardGoalVSachivements = false
                            print("id поста для редактирования цели и достижений: \(idSelectedPost)")
                            print("все данные 🤬🤬🤬🤬🤬🤬🤬\(viewModel.arrayPostGoalAndAchievement)")
                            print("id = 🤬🤬🤬🤬🤬🤬🤬\(indexSelectedPost)")
                            
                            let newPost: postAchivementsData = postAchivementsData(
                                nameAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].nameAutor,
                                idAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].idAutor,
                                urlImageAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].urlImageAutor,
                                professionAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].professionAutor,
                                townAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].townAutor,
                                counrtyAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].counrtyAutor,
                                ratingAutor: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].ratingAutor,
                                typePost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].typePost,
                                titlePost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].titlePost,
                                descriptionPost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].descriptionPost,
                                urlImagePost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].urlImagePost,
                                isPhoto: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].isPhoto,
                                reactionsInfo: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].reactionsInfo,
                                countReactions: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].countReactions,
                                idPost: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].idPost,
                                dataCreated: viewModel.arrayPostGoalAndAchievement[indexSelectedPost].dataCreated)
                            
                            viewModel.arrayPostGoalAndAchievement[indexSelectedPost] = newPost
                            YandexDBManager.shared.updatePost(nameCollection: "postAchivementsData", postId: idSelectedPost, updatedData: newPost, completion: { (error) in })
                        }
                        
                        if redactCardAction {
                            redactCardAction = false
                            print("id поста для редактирования события: \(idSelectedPost)")
                            print("все данные 🤬🤬🤬🤬🤬🤬🤬\(viewModel.arrayActionsPost)")
                            print("id = 🤬🤬🤬🤬🤬🤬🤬\(indexSelectedPost)")
                            
                            let newPost: postAchivementsData = postAchivementsData(
                                nameAutor: viewModel.arrayActionsPost[indexSelectedPost].nameAutor,
                                idAutor: viewModel.arrayActionsPost[indexSelectedPost].idAutor,
                                urlImageAutor: viewModel.arrayActionsPost[indexSelectedPost].urlImageAutor,
                                professionAutor: viewModel.arrayActionsPost[indexSelectedPost].professionAutor,
                                townAutor: viewModel.arrayActionsPost[indexSelectedPost].townAutor,
                                counrtyAutor: viewModel.arrayActionsPost[indexSelectedPost].counrtyAutor,
                                ratingAutor: viewModel.arrayActionsPost[indexSelectedPost].ratingAutor,
                                typePost: viewModel.arrayActionsPost[indexSelectedPost].typePost,
                                titlePost: viewModel.arrayActionsPost[indexSelectedPost].titlePost,
                                descriptionPost: viewModel.arrayActionsPost[indexSelectedPost].descriptionPost,
                                urlImagePost: viewModel.arrayActionsPost[indexSelectedPost].urlImagePost,
                                isPhoto: viewModel.arrayActionsPost[indexSelectedPost].isPhoto,
                                reactionsInfo: viewModel.arrayActionsPost[indexSelectedPost].reactionsInfo,
                                countReactions: viewModel.arrayActionsPost[indexSelectedPost].countReactions,
                                idPost: viewModel.arrayActionsPost[indexSelectedPost].idPost,
                                dataCreated: viewModel.arrayActionsPost[indexSelectedPost].dataCreated)
                            
                            viewModel.arrayActionsPost[indexSelectedPost] = newPost
                            YandexDBManager.shared.updatePost(nameCollection: "postActionsData", postId: idSelectedPost, updatedData: newPost, completion: { (error) in })
                        }
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                }
            }
            
            // Кнопка "Назад" слева - показываем только когда нужно
            ToolbarItem(placement: .navigationBarLeading) {
                if !showCardGoalVSachivements && !showCardAction {
                    Button(action: {
                        if tapShowAllMyPostsAction {
                            isLoading = true
                            viewModel.getAllPosts(typePostDocument: "postActionsData") { allPosts, lastDocument in
                                print("Всего постов: \(allPosts.count)")
                                viewModel.arrayActionsPost = allPosts
                                isLoading = false
                                for post in allPosts {
                                    print("Заголовок: \(post.titlePost)")
                                }
                                if let lastDoc = lastDocument {
                                    print("Последний документ для пагинации: \(lastDoc)")
                                }
                                tapShowAllMyPostsAction = false
                            }
                        }

                        if tapShowAllMyPostsGoalsAndAchivements {
                            isLoading = true
                            viewModel.getAllPosts(typePostDocument: "postAchivementsData") { allPosts, lastDocument in
                                print("Всего постов: \(allPosts.count)")
                                viewModel.arrayPostGoalAndAchievement = allPosts
                                isLoading = false
                                for post in allPosts {
                                    print("Заголовок: \(post.titlePost)")
                                }
                                if let lastDoc = lastDocument {
                                    print("Последний документ для пагинации: \(lastDoc)")
                                }
                                tapShowAllMyPostsGoalsAndAchivements = false
                            }
                        }
                        
                        if !tapShowAllMyPostsAction && !tapShowAllMyPostsGoalsAndAchivements {
                            router.navigateBack()
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    }
                }
            }
            
            // Title по центру
            ToolbarItem(placement: .principal) {
                if !showCardGoalVSachivements && !showCardAction {
                    if !tapShowAllMyPostsAction && !tapShowAllMyPostsGoalsAndAchivements {
                        Text(textTitle)
                            .font(.system(size: 20, weight: .black, design: .default))
                            .lineLimit(2)
                    } else {
                        Text(textTitle + "\nМои посты")
                            .font(.system(size: 20, weight: .black, design: .default))
                            .lineLimit(2)
                    }
                }
            }
            
            // Кнопка справа
            ToolbarItem(placement: .navigationBarTrailing) {
                if !showCardGoalVSachivements && !showCardAction {
                    Button(action: {
                        print(pypePage ? "нажал - показать мом события" : "нажал - показать мом цели и достижения")
                        
                        if pypePage {
                            print(" события показать мои посты")
                            isLoading = true
                            tapShowAllMyPostsAction = true
                            YandexDBManager.shared.findPostsByAuthor(idUser: viewModel.myidProffile, typeDocument: "postActionsData") { Result in
                                switch Result {
                                case .success(let allMyPosts):
                                    print("🫣чило постов : \(allMyPosts.count)")
                                    viewModel.arrayActionsPost = allMyPosts
                                case .failure(let error):
                                    print("Ошибка при загрузке постов: \(error.localizedDescription)")
                                }
                                isLoading = false
                            }
                        }
                        
                        if !pypePage {
                            isLoading = true
                            print(" достижения показать мои посты")
                            tapShowAllMyPostsGoalsAndAchivements = true
                            YandexDBManager.shared.findPostsByAuthor(idUser: viewModel.myidProffile, typeDocument: "postAchivementsData") { Result in
                                switch Result {
                                case .success(let allMyPosts):
                                    print("🫣чило постов : \(allMyPosts.count)")
                                    viewModel.arrayPostGoalAndAchievement = allMyPosts
                                case .failure(let error):
                                    print("Ошибка при загрузке постов: \(error.localizedDescription)")
                                }
                                isLoading = false
                            }
                        }
                    }) {
                        Image(systemName: "person.fill")
                            .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    }
                }
            }
        }
        
        
        
        .padding(.top, -15)
    }
    
    
    
    /// Загрузка выбранного изображения PhotosPickerItem
    func loadImage(from item: PhotosPickerItem?) async -> UIImage? {
        guard let item = item else { return nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: data)
    }
    
    
}




//#Preview {
//    LentaMainView()
//}










