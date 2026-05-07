////
////  lisAfterSearch.swift
////  IVAARO
////
////  Created by Евгений Черников on 19.05.2025.
////
//
import Foundation
import SwiftUI
//
//struct LisAfterSearch: View {
//
//    @EnvironmentObject var viewModel: ViewModel
//    @EnvironmentObject private var router: NavigationRouter
//
//    @State private var isLoading = false
//    @State private var avatarImage: UIImage? = nil
//    @State  var loadedImagesAvatarSearch: [String: UIImage] = [:]
//
//
//    var body: some View {
//        ZStack {
//
//            VStack(alignment: .leading, spacing: 0) {
//
//
//                Text("Результаты поиска:")
//                    .frame(maxWidth: .infinity, alignment: .center)
//                    .padding(.vertical, 7)
//                    .background(Color(.systemBackground))
//
//
//
//                ScrollView(.vertical, showsIndicators: false) {
//                    VStack(alignment: .leading) {
//                        //MARK: ЛИСТ
//                        ForEach(viewModel.arraySearchRezalt) { person in
//                            HStack(alignment: .top, spacing: 15) {
//
//                                if let avatarImage = loadedImagesAvatarSearch[person.id] {
//                                    Image(uiImage: avatarImage)
//                                        .resizable()
//                                        .scaledToFill()
//                                        .frame(width: 90, height: 90)
//                                        .clipShape(Circle())
//                                } else {
//                                    Circle()
//                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
//                                        .frame(width: 60, height: 60)
//                                        .onAppear {
//                                            /// гружу фото, если оно еще не загружено
//
//                                                let storage = ObjectStorageYandex()
//                                                storage.downloadImage(
//                                                    photoUUID: person.avatarURL,
//                                                    userId: person.id
//                                                ) { result in
//                                                    DispatchQueue.main.async {
//                                                        if case .success(let image) = result {
//                                                            loadedImagesAvatarSearch[person.id] = image
//                                                        }
//                                                    }
//                                                }
//
//                                        }
//                                }
//
//                                VStack(alignment: .leading, spacing: 5) {
//                                    HStack {
//                                        Text(person.name)
//
//                                            .foregroundStyle(.black)
//                                            .font(.headline)
//
//                                        Spacer()
//
//                                        Text(person.profession)
//                                            .foregroundStyle(.black)
//                                            .font(.subheadline)
//                                    }
//
////                                    Text("крайнее сообщение...")
////                                        .foregroundStyle(.gray)
////                                        .font(.caption)
////                                        .padding(.top, 5)
//
//                                    Spacer()
//
//                                    /// полоска совместимости
//                                    VStack(alignment: .leading, spacing: 4) {
//                                        Text("Совместимость интересов  \(person.countRelClear)  из \(viewModel.keysSearch.count)")
//                                            .font(.system(size: 14, weight: .light))
//
//                                        ZStack(alignment: .leading) {
//
//                                            Capsule()
//                                                .frame(width: UIScreen.main.bounds.width * 0.65  , height: 20)
//                                                .foregroundColor(Color.gray.opacity(0.2))
//
//
//                                            let progressWidth = CGFloat( person.countRelevantToMyKeys) * UIScreen.main.bounds.width * 0.65 / 100
//
//                                            let showTextInside = progressWidth > 30
//
//                                            ZStack {
//                                                Capsule()
//                                                    .frame(width: progressWidth, height: 20)
//                                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
//
//                                                if showTextInside {
//                                                    Text("\(person.countRelevantToMyKeys)%")
//                                                        .font(.system(size: 14, weight: .bold))
//                                                        .foregroundColor(.black)
//                                                        .frame(width: progressWidth)
//                                                        .lineLimit(1)
//                                                        .minimumScaleFactor(0.5)
//                                                }
//                                            }
//                                            .animation(.easeInOut, value:  person.countRelevantToMyKeys)
//                                        }
//
//
//                                        if CGFloat(person.countRelevantToMyKeys) * 2 <= 30 {
//                                            Text("\(person.countRelevantToMyKeys)%")
//                                                .font(.system(size: 12, weight: .light))
//                                        }
//                                    }
//
//
//                                }
//                            }
//                            .padding(.horizontal, 20)
//                            .frame(maxWidth: .infinity, alignment: .leading)
//
//
//
//
//                            /// нажал на ячейку пользователя
//                            .onTapGesture {
//                                print("имя пользователя \(person.name)")
//                                viewModel.idUserhats = person.id
//                                print("😛😛😛  id пользователя \(person.id)")
//                                isLoading = true
//
//                                viewModel.seett(uid: person.id) {           // загрузил данные юзера
//
//                                    viewModel.changeColorforBackTopBar.toggle()
//
//
//
//                                        router.navigateTo(.FirstScreenUserView) // его профиль
//
//
//                                    isLoading = false
//
//                                }
//
//                            }
//
//                            Divider() //гориз
//                                .background(Color.gray.opacity(0.8))
//                                .padding(.horizontal, 20)
//                        }
//                    }
//                    .padding(.top, 15)
//                }
//            }
//
//            if isLoading {
//                LoadingOverlay()
//            }
//        }
//        .addSwipeBackGesture {  // свайп
//            router.navigateBack()
//            // dismiss() //закр экран
//        }
//        .navigationBarTitleDisplayMode(.inline)
//        .navigationBarBackButtonHidden(true)
//        .padding(.top, -20)
//
//        .toolbar {
//
//
//                // Кнопка "Назад" слева
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button(action: {
//                        /// Выход
//                        router.navigateBack()
//                    }) {
//                        HStack {
//                            Image(systemName: "chevron.left")
//                            Text("Назад")
//                        }
//                        .foregroundColor(.blue)
//                    }
//                }
//
////            ToolbarItem(placement: .status) {
////                Text("")
////            }
//
//                //  кнопка справа - можно будет тут фильры сделать
////                ToolbarItem(placement: .navigationBarTrailing) {
////                    Button(action: {
////
////                    }) {
////                        Image(systemName: "person.fill")
////                            .foregroundColor(.blue)
////                    }
////                }
//
//
//        }
//        .padding(.top, -20)
//    }
//}
//

struct LisAfterSearch: View {
    
    @EnvironmentObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var avatarImage: UIImage? = nil
    @State var loadedImagesAvatarSearch: [String: UIImage] = [:]
    
    // Константы для пагинации
    private let loadMoreThreshold = 3 // Загружать когда осталось 3 элемента
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Результаты поиска:")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 7)
                    .background(Color(.systemBackground))
                
               
                
                
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(alignment: .leading) { // ЗАМЕНИТЬ НА LazyVStack
                        // MARK: ЛИСТ
                        ForEach(Array(viewModel.arraySearchRezalt.enumerated()), id: \.element.id) { index, person in
                            UserRowView(
                                person: person,
                                loadedImagesAvatarSearch: $loadedImagesAvatarSearch,
                                viewModel: viewModel,
                                onTap: {
                                    handleUserTap(person: person)
                                }
                            )
                            
                            // onAppear будет срабатывать ТОЛЬКО когда элемент появляется на экране
                            .onAppear {
                                checkIfShouldLoadMore(currentIndex: index)
                            }
                            
                            Divider()
                                .background(Color.gray.opacity(0.8))
                                .padding(.horizontal, 20)
                        }
                        
                        // Индикатор загрузки внизу
                        if isLoadingMore {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .scaleEffect(1.2)
                                    .padding()
                                Spacer()
                            }
                        }
                    }
                    .padding(.top, 15)
                }
            }
            
            if isLoading {
                LoadingOverlay2() // индикатор загрузки нужноновый создать сюда
            }
        }
        .addSwipeBackGesture {
            router.navigateBack()
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .padding(.top, -20)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    router.navigateBack()
                }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Назад")
                    }
                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen)
                }
            }
        }
        .padding(.top, -20)
    }
    
    private func checkIfShouldLoadMore(currentIndex: Int) {
        let totalCount = viewModel.arraySearchRezalt.count
        guard totalCount > 0 else { return }
        
        // Если дошли до threshold элемента с конца и не загружаем уже
        if currentIndex >= totalCount - loadMoreThreshold && !isLoadingMore {
            print("всего в массиве \(totalCount) - минус \(loadMoreThreshold) = \(totalCount - loadMoreThreshold)")
            print("currentIndex = \(currentIndex)")
            loadMoreData()
        }
    }
    
    private func loadMoreData() {
        guard !isLoadingMore else { return }
        
        isLoadingMore = true
        
        viewModel.loadMoreUsers(keySearch: viewModel.keysSearch) {
            DispatchQueue.main.async {
                self.isLoadingMore = false
            }
        }
    }
    
    private func handleUserTap(person: YandexDBManager.User2) {
        print("имя пользователя \(person.name)")
        viewModel.idUserhats = person.id
        print("😛😛😛  id пользователя \(person.id)")
        isLoading = true
        print(" 😌😌 передаю id = \(person.id)")
        viewModel.seett(yandex_id: person.id) {
            viewModel.changeColorforBackTopBar.toggle()
            router.navigateTo(.FirstScreenUserView)
            isLoading = false
        }
    }
}

// Выносим ячейку пользователя в отдельную структуру для чистоты
struct UserRowView: View {
    let person: YandexDBManager.User2
    @Binding var loadedImagesAvatarSearch: [String: UIImage]
    let viewModel: ViewModel
    let onTap: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            if let avatarImage = loadedImagesAvatarSearch[person.id] {
                Image(uiImage: avatarImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 90, height: 90)
                    .clipShape(Circle())
            } else {
                Circle()
                    .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
                    .frame(width: 60, height: 60)
                    .onAppear {
                        loadAvatarImage()
                    }
            }
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(person.name)
                        .foregroundStyle(.black)
                        .font(.headline)
                    
                    Spacer()
                    
                    Text(person.profession)
                        .foregroundStyle(.black)
                        .font(.subheadline)
                }
                
                Spacer()
                
                // Полоска совместимости
                CompatibilityBar(
                    countRelClear: person.countRelClear,
                    countRelevantToMyKeys: person.countRelevantToMyKeys,
                    totalKeys: viewModel.keysSearch.count,
                    themeColor: viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG
                )
            }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onTapGesture(perform: onTap)
    }
    
    private func loadAvatarImage() {
        let storage = ObjectStorageYandex()
        storage.downloadImage(
            photoUUID: person.avatarURL,
            userId: person.id
        ) { result in
            DispatchQueue.main.async {
                if case .success(let image) = result {
                    loadedImagesAvatarSearch[person.id] = image
                }
            }
        }
    }
}

// Выносим полоску совместимости в отдельную структуру
struct CompatibilityBar: View {
    let countRelClear: Int
    let countRelevantToMyKeys: Int
    let totalKeys: Int
    let themeColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Совместимость интересов  \(countRelClear)  из \(totalKeys)")
                .font(.system(size: 14, weight: .light))
            
            ZStack(alignment: .leading) {
                Capsule()
                    .frame(width: UIScreen.main.bounds.width * 0.65, height: 20)
                    .foregroundColor(Color.gray.opacity(0.2))
                
                let progressWidth = CGFloat(countRelevantToMyKeys) * UIScreen.main.bounds.width * 0.65 / 100
                let showTextInside = progressWidth > 30
                
                ZStack {
                    Capsule()
                        .frame(width: progressWidth, height: 20)
                        .foregroundColor(themeColor)
                    
                    if showTextInside {
                        Text("\(countRelevantToMyKeys)%")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: progressWidth)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                }
                .animation(.easeInOut, value: countRelevantToMyKeys)
            }
            
            if CGFloat(countRelevantToMyKeys) * 2 <= 30 {
                Text("\(countRelevantToMyKeys)%")
                    .font(.system(size: 12, weight: .light))
            }
        }
    }
}

