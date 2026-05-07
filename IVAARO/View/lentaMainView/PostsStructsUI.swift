//
//  PostsStructsUI.swift
//  IVAARO
//
//  Created by Evgeniy on 20.12.2025.
//

import Foundation
import SwiftUI
import PhotosUI

// MARK: - Структура для поста целей и достижений
struct GoalAchievementPostView: View {
    let post: postAchivementsData
    let index: Int
    let isPhoto: Bool
    let storage: ObjectStorageYandex
    
    @Binding var redactCardGoalVSachivements: Bool
    @Binding var idSelectedPost: String
    @Binding var indexSelectedPost: Int
    @Binding var alertDeleteCardGoalVSachivements: Bool
    @Binding var sendShowComplaint: Bool
    @Binding var fullscreenImageId: String?
    @Binding var isPhotoPickerPresented: Bool
    @Binding var selectedPhoto: PhotosPickerItem?
    @Binding var photoImage: UIImage?
    @Binding var postTextMess: String
    @Binding var idUserBADviolator: String
    @Binding var userGOOGpersonSender: String
    @Binding var idDocument: String
    @Binding var typeDocument: String
    @Binding var collection: String
    @Binding var text: String
    
    @ObservedObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    @State private var isLoading = false
    @State private var showAlertPhoto = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Верхняя часть - аватарка + имя + меню
            HStack(alignment: .center, spacing: 12) {
                // АВАТАРКА
                Group {
                    if let avatarImage = viewModel.loadedImagesAvatarChats[post.idAutor] {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            .onTapGesture {
                                guard !(post.nameAutor == "" || post.professionAutor == "Профессия" || post.counrtyAutor == "Страна проживания") else { return }
                                
                                viewModel.idUserhats = post.idAutor
                                isLoading = true
                                viewModel.seett(yandex_id: post.idAutor) {
                                    viewModel.changeColorforBackTopBar.toggle()
                                    router.navigateTo(.FirstScreenUserView)
                                    isLoading = false
                                }
                            }
                            .fullScreenCover(isPresented: Binding(
                                get: { fullscreenImageId == post.idAutor },
                                set: { if !$0 { fullscreenImageId = nil } }
                            )) {
                                if let fullImage = viewModel.loadedImagesAvatarChats[post.idAutor] {
                                    FullscreenImageView(
                                        image: fullImage,
                                        isPresented: Binding(
                                            get: { fullscreenImageId == post.idAutor },
                                            set: { if !$0 { fullscreenImageId = nil } }
                                        )
                                    )
                                }
                            }
                    } else {
                        Circle()
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
                            .frame(width: 40, height: 40)
                            .onAppear {
                                if viewModel.loadedImagesAvatarChats[post.idAutor] == nil {
                                    storage.downloadImage(photoUUID: post.urlImageAutor, userId: post.idAutor) { result in
                                        DispatchQueue.main.async {
                                            if case .success(let image) = result {
                                                viewModel.loadedImagesAvatarChats[post.idAutor] = image
                                            }
                                        }
                                    }
                                }
                            }
                    }
                }
                
                // Имя и местоположение
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(post.nameAutor)
                            .lineLimit(1)
                            .foregroundStyle(.black)
                            .font(.subheadline.weight(.semibold))
                        
                        if post.nameAutor == "" && post.professionAutor == "Профессия" && post.counrtyAutor == "Страна проживания" {
                            Text("• Аккаунт удален")
                                .foregroundStyle(.gray)
                                .font(.caption)
                        } else {
                            Text("• \(post.townAutor)")
                                .foregroundStyle(.gray)
                                .font(.caption)
                        }
                    }
                    
                    if post.nameAutor != "" && post.professionAutor != "Профессия" {
                        Text(post.professionAutor)
                            .lineLimit(1)
                            .foregroundStyle(.gray)
                            .font(.caption)
                    }
                }
                
                Spacer()
                
                // Кнопка меню (три точки)
                if post.idAutor == viewModel.myidProffile {
                    Menu {
                        if !redactCardGoalVSachivements || (redactCardGoalVSachivements && indexSelectedPost != index) {
                            Button {
                                redactCardGoalVSachivements = true
                                idSelectedPost = post.idPost
                                indexSelectedPost = index
                            } label: {
                                Label("Редактировать", systemImage: "pencil")
                            }
                        }
                        
                        Button(role: .destructive) {
                            alertDeleteCardGoalVSachivements = true
                            idSelectedPost = post.idPost
                            indexSelectedPost = index
                        } label: {
                            Label("Удалить пост", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 24, height: 24)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            // Контент поста
            VStack(alignment: .leading, spacing: 8) {
                // Поле "Цель" или "Достижение" (с переключением по тапу)
                HStack(alignment: .center, spacing: 6) {
                    Image(systemName: "target")
                        .font(.caption)
                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                        .frame(width: 16, height: 16)
                    
                    if redactCardGoalVSachivements && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                        // Режим редактирования - переключатель
                        Text(viewModel.arrayPostGoalAndAchievement[index].typePost)
                            .font(.title3.weight(.bold))
                            .foregroundColor(.black)
                            .frame(height: 44)
                            .frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .multilineTextAlignment(.center)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                // Переключаем между "Цель" и "Достижение"
                                let currentType = viewModel.arrayPostGoalAndAchievement[index].typePost
                                viewModel.arrayPostGoalAndAchievement[index].typePost =
                                (currentType == "Цель") ? "Достижение" : "Цель"
                            }
                    } else {
                        // Режим просмотра
                        Text(post.typePost)
                            .font(.title3.weight(.bold))
                            .foregroundColor(.black)
                    }
                }
                .padding(.horizontal, 12)
                
                // Заголовок
                if redactCardGoalVSachivements && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                    TextField("Введите заголовок", text: $viewModel.arrayPostGoalAndAchievement[index].titlePost)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.black)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal, 12)
                } else {
                    Text(post.titlePost)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.black)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                }
                
                // Описание (с фиксированной высотой в режиме редактирования)
                if redactCardGoalVSachivements && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $viewModel.arrayPostGoalAndAchievement[index].descriptionPost)
                            .font(.body)
                            .frame(minHeight: 80, maxHeight: 120)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 8)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .scrollContentBackground(.hidden)
                        
                        if viewModel.arrayPostGoalAndAchievement[index].descriptionPost.isEmpty {
                            Text("Расскажите подробнее...")
                                .font(.body)
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 16)
                                .allowsHitTesting(false)
                        }
                    }
                    .padding(.horizontal, 12)
                } else if !post.descriptionPost.isEmpty {
                    Text(post.descriptionPost)
                        .font(.body)
                        .foregroundColor(.black.opacity(0.8))
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                }
            }
            .padding(.bottom, 8)
            
            // Кнопка "Сохранить" при редактировании
            if redactCardGoalVSachivements && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                HStack {
                    Button("Отменить") {
                        redactCardGoalVSachivements = false
                    }
                    .foregroundColor(.gray)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    
                    Spacer()
                    
                    Button("Сохранить") {
                        // Сохраняем изменения
                        let updatedPost = viewModel.arrayPostGoalAndAchievement[index]
                        YandexDBManager.shared.updatePost(
                            nameCollection: "postAchivementsData",
                            postId: updatedPost.idPost,
                            updatedData: updatedPost,
                            completion: { _ in }
                        )
                        redactCardGoalVSachivements = false
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    .cornerRadius(8)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            
            // Фото поста
            if isPhoto && post.isPhoto == "true" {
                ZStack {
                    if let postImage = viewModel.loadedImagesAvatarChats[post.idPost] {
                        let imageRatio = postImage.size.height / postImage.size.width
                        let maxHeight = UIScreen.main.bounds.height * 0.6
                        let calculatedHeight = min((UIScreen.main.bounds.width - 34) * imageRatio, maxHeight)
                        
                        Image(uiImage: postImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: UIScreen.main.bounds.width - 34, height: calculatedHeight)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .contentShape(RoundedRectangle(cornerRadius: 8))
                            .onTapGesture {
                                fullscreenImageId = post.idPost
                            }
                            .fullScreenCover(isPresented: Binding(
                                get: { fullscreenImageId == post.idPost },
                                set: { if !$0 { fullscreenImageId = nil } }
                            )) {
                                if let fullImage = viewModel.loadedImagesAvatarChats[post.idPost] {
                                    FullscreenImageView(
                                        image: fullImage,
                                        isPresented: Binding(
                                            get: { fullscreenImageId == post.idPost },
                                            set: { if !$0 { fullscreenImageId = nil } }
                                        )
                                    )
                                }
                            }
                        
                    } else {
                        
                        RoundedRectangle(cornerRadius: 8)
                            .foregroundStyle(Color.gray.opacity(0.1))
                            .frame(width: UIScreen.main.bounds.width - 34)
                            .frame(height: (UIScreen.main.bounds.width - 34) * 0.75)
                            .onAppear {
                                if viewModel.loadedImagesAvatarChats[post.idPost] == nil {
                                    storage.downloadImage(photoUUID: post.urlImagePost, userId: post.idPost) { result in
                                        DispatchQueue.main.async {
                                            if case .success(let image) = result {
                                                viewModel.loadedImagesAvatarChats[post.idPost] = image
                                            }
                                        }
                                    }
                                }
                            }
                    }
                    
                    // Кнопка смены фото в режиме редактирования
                    if post.idAutor == viewModel.myidProffile && redactCardGoalVSachivements && indexSelectedPost == index {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Button(action: {
                                    PHPhotoLibrary.requestAuthorization { status in
                                        DispatchQueue.main.async {
                                            switch status {
                                            case .authorized, .limited:
                                                isPhotoPickerPresented = true
                                            case .denied:
                                                showSettingsAlert()
                                            default:
                                                break
                                            }
                                        }
                                    }
                                }) {
                                    Image(systemName: "camera")
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                }
                                .offset(x: -12, y: -12)
                            }
                        }
                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                      selection: $selectedPhoto,
                                      matching: .images)
                        .onChange(of: selectedPhoto) { newItem in
                            Task {
                                if let image = await loadImage(from: newItem) {
                                    photoImage = image
                                    storage.uploadImage(photoImage ?? UIImage(), userId: post.idPost) { result in
                                        DispatchQueue.main.async {
                                            if case .success(let url) = result {
                                                var updatedPost = post
                                                updatedPost.urlImagePost = url.absoluteString
                                                viewModel.loadedImagesAvatarChats[post.idPost] = photoImage
                                                viewModel.arrayPostGoalAndAchievement[index] = updatedPost
                                                YandexDBManager.shared.updatePost(
                                                    nameCollection: "postAchivementsData",
                                                    postId: post.idPost,
                                                    updatedData: updatedPost,
                                                    completion: { _ in }
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            }
            
            // Действия (лайк, жалоба)
            HStack(spacing: 20) {
                // Лайк
                Button(action: {
                    viewModel.setReaction(
                        indexPost: index,
                        typePost: "goal",
                        nameCollection: "postAchivementsData",
                        idPost: post.idPost
                    )
                }) {
                    HStack(spacing: 4) {
                        let isMyReaction = post.reactionsInfo.keys.contains(viewModel.myidProffile)
                        let reactionType = isMyReaction ? (post.reactionsInfo[viewModel.myidProffile] == "true" ? "heart.fill" : "heart") : "heart"
                        
                        Image(systemName: reactionType)
                            .foregroundStyle(isMyReaction ? .red : .gray)
                        
                        if post.countReactions != "0" {
                            Text(post.countReactions)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                // Жалоба
                Button(action: {
                    self.postTextMess = post.titlePost
                    self.idUserBADviolator = post.idAutor
                    self.userGOOGpersonSender = viewModel.myidProffile
                    self.idDocument = post.idPost
                    self.typeDocument = "Лента целей и достижений"
                    self.collection = "postAchivementsData"
                    self.text = post.descriptionPost
                    sendShowComplaint = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "flag")
                            .foregroundColor(.gray)
                        Text("Пожаловаться")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Spacer()
                
                // Время публикации
                if !post.dataCreated.isEmpty {
                    Text(post.dataCreated)
                        .font(.caption2)
                        .foregroundColor(.gray.opacity(0.6))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            
            // Разделитель между постами
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 1)
                .padding(.horizontal, 12)
        }
        .background(Color.white)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal, 8)
       
    }
    
    private func showSettingsAlert() {
        showAlertPhoto = true
    }
    
    func loadImage(from item: PhotosPickerItem?) async -> UIImage? {
        guard let item = item else { return nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: data)
    }
}

// MARK: - Структура для поста событий
struct ActionPostView: View {
    let post: postAchivementsData
    let index: Int
    let isPhoto: Bool
    let storage: ObjectStorageYandex
    
    @Binding var redactCardAction: Bool
    @Binding var idSelectedPost: String
    @Binding var indexSelectedPost: Int
    @Binding var alertDeleteCardActionDelete: Bool
    @Binding var sendShowComplaint: Bool
    @Binding var fullscreenImageId: String?
    @Binding var isPhotoPickerPresented: Bool
    @Binding var selectedPhoto: PhotosPickerItem?
    @Binding var photoImage: UIImage?
    @Binding var postTextMess: String
    @Binding var idUserBADviolator: String
    @Binding var userGOOGpersonSender: String
    @Binding var idDocument: String
    @Binding var typeDocument: String
    @Binding var collection: String
    @Binding var text: String
    @Binding var textComment: String
    
    @ObservedObject var viewModel: ViewModel
    @EnvironmentObject private var router: NavigationRouter
    
    @State private var isLoading = false
    @State private var showAlertPhoto = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Поле типа - город / события (typePost)
            VStack(alignment: .center, spacing: 8) {
                if redactCardAction && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                    // Режим редактирования
                    TextField("Введите город", text: $viewModel.arrayActionsPost[index].typePost)
                        .font(.title2.weight(.bold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal, 12)
                } else {
                    // Режим просмотра
                    Text(post.typePost)
                        .font(.title2.weight(.bold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }
            }
            .padding(.top, 12)
            .padding(.bottom, 8)
            
            // Заголовок
            VStack(alignment: .leading, spacing: 8) {
                if redactCardAction && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                    TextField("Введите заголовок", text: $viewModel.arrayActionsPost[index].titlePost)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.black)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal, 12)
                } else {
                    Text(post.titlePost)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.black)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                }
            }
            .padding(.bottom, 8)
            
            // Описание
            VStack(alignment: .leading, spacing: 8) {
                if redactCardAction && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $viewModel.arrayActionsPost[index].descriptionPost)
                            .font(.body)
                            .frame(minHeight: 80, maxHeight: 120)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 8)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            .scrollContentBackground(.hidden)
                        
                        if viewModel.arrayActionsPost[index].descriptionPost.isEmpty {
                            Text("Расскажите подробнее...")
                                .font(.body)
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 16)
                                .allowsHitTesting(false)
                        }
                    }
                    .padding(.horizontal, 12)
                } else if !post.descriptionPost.isEmpty {
                    Text(post.descriptionPost)
                        .font(.body)
                        .foregroundColor(.black.opacity(0.8))
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                }
            }
            .padding(.bottom, 8)
            
            // Фото поста
            if isPhoto && post.isPhoto == "true" {
                ZStack {
                    if let postImage = viewModel.loadedImagesAvatarChats[post.idPost] {
                        let imageRatio = postImage.size.height / postImage.size.width
                        let maxHeight = UIScreen.main.bounds.height * 0.5
                        let calculatedHeight = min((UIScreen.main.bounds.width - 34) * imageRatio, maxHeight)
                        
                        Image(uiImage: postImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: UIScreen.main.bounds.width - 34, height: calculatedHeight)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .contentShape(RoundedRectangle(cornerRadius: 8))
                            .onTapGesture {
                                fullscreenImageId = post.idPost
                            }
                            .fullScreenCover(isPresented: Binding(
                                get: { fullscreenImageId == post.idPost },
                                set: { if !$0 { fullscreenImageId = nil } }
                            )) {
                                if let fullImage = viewModel.loadedImagesAvatarChats[post.idPost] {
                                    FullscreenImageView(
                                        image: fullImage,
                                        isPresented: Binding(
                                            get: { fullscreenImageId == post.idPost },
                                            set: { if !$0 { fullscreenImageId = nil } }
                                        )
                                    )
                                }
                            }
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .foregroundStyle(Color.gray.opacity(0.1))
                            .frame(width: UIScreen.main.bounds.width - 34)
                            .frame(height: (UIScreen.main.bounds.width - 34) * 0.6)
                            .onAppear {
                                if viewModel.loadedImagesAvatarChats[post.idPost] == nil {
                                    storage.downloadImage(photoUUID: post.urlImagePost, userId: post.idPost) { result in
                                        DispatchQueue.main.async {
                                            if case .success(let image) = result {
                                                viewModel.loadedImagesAvatarChats[post.idPost] = image
                                            }
                                        }
                                    }
                                }
                            }
                    }
                    
                    // Кнопка смены фото в режиме редактирования
                    if post.idAutor == viewModel.myidProffile && redactCardAction && indexSelectedPost == index {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Button(action: {
                                    PHPhotoLibrary.requestAuthorization { status in
                                        DispatchQueue.main.async {
                                            switch status {
                                            case .authorized, .limited:
                                                isPhotoPickerPresented = true
                                            case .denied:
                                                showSettingsAlert()
                                            default:
                                                break
                                            }
                                        }
                                    }
                                }) {
                                    Image(systemName: "camera")
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(Color.black.opacity(0.6))
                                        .clipShape(Circle())
                                }
                                .offset(x: -12, y: -12)
                            }
                        }
                        .photosPicker(isPresented: $isPhotoPickerPresented,
                                      selection: $selectedPhoto,
                                      matching: .images)
                        .onChange(of: selectedPhoto) { newItem in
                            Task {
                                if let image = await loadImage(from: newItem) {
                                    photoImage = image
                                    storage.uploadImage(photoImage ?? UIImage(), userId: post.idPost) { result in
                                        DispatchQueue.main.async {
                                            if case .success(let url) = result {
                                                var updatedPost = post
                                                updatedPost.urlImagePost = url.absoluteString
                                                viewModel.loadedImagesAvatarChats[post.idPost] = photoImage
                                                viewModel.arrayActionsPost[index] = updatedPost
                                                YandexDBManager.shared.updatePost(
                                                    nameCollection: "postActionsData",
                                                    postId: post.idPost,
                                                    updatedData: updatedPost,
                                                    completion: { _ in }
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            
            // Нижний блок - информация о создателе + действия
            HStack(alignment: .center, spacing: 12) {
                // АВАТАРКА
                Group {
                    if let avatarImage = viewModel.loadedImagesAvatarChats[post.idAutor] {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            .onTapGesture {
                                guard !(post.nameAutor == "" || post.professionAutor == "Профессия" || post.counrtyAutor == "Страна проживания") else { return }
                                
                                viewModel.idUserhats = post.idAutor
                                isLoading = true
                                viewModel.seett(yandex_id: post.idAutor) {
                                    viewModel.changeColorforBackTopBar.toggle()
                                    router.navigateTo(.FirstScreenUserView)
                                    isLoading = false
                                }
                            }
                    } else {
                        Circle()
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG)
                            .frame(width: 40, height: 40)
                            .onAppear {
                                if viewModel.loadedImagesAvatarChats[post.idAutor] == nil {
                                    storage.downloadImage(photoUUID: post.urlImageAutor, userId: post.idAutor) { result in
                                        DispatchQueue.main.async {
                                            if case .success(let image) = result {
                                                viewModel.loadedImagesAvatarChats[post.idAutor] = image
                                            }
                                        }
                                    }
                                }
                            }
                    }
                }
                
                // Информация о создателе
                VStack(alignment: .leading, spacing: 2) {
                    if post.nameAutor == "" && post.professionAutor == "Профессия" && post.counrtyAutor == "Страна проживания" {
                        Text("Аккаунт удален")
                            .font(.caption)
                            .foregroundColor(.gray)
                    } else {
                        Text(post.nameAutor)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.black)
                            .lineLimit(1)
                        
                        if post.professionAutor != "Профессия" && !post.professionAutor.isEmpty {
                            Text(post.professionAutor)
                                .font(.caption)
                                .foregroundColor(.gray)
                                .lineLimit(1)
                        }
                    }
                    
                    // Время публикации
                    if !post.dataCreated.isEmpty {
                        Text(post.dataCreated)
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.6))
                    }
                }
                
                Spacer()
                
                // Кнопка меню (три точки) для владельца поста
                if post.idAutor == viewModel.myidProffile {
                    Menu {
                        if !redactCardAction || (redactCardAction && indexSelectedPost != index) {
                            Button {
                                redactCardAction = true
                                idSelectedPost = post.idPost
                                indexSelectedPost = index
                            } label: {
                                Label("Редактировать", systemImage: "pencil")
                            }
                        }
                        
                        Button(role: .destructive) {
                            alertDeleteCardActionDelete = true
                            idSelectedPost = post.idPost
                            indexSelectedPost = index
                        } label: {
                            Label("Удалить пост", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 24, height: 24)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 8)
            
            // Кнопка "Сохранить" при редактировании
            if redactCardAction && post.idAutor == viewModel.myidProffile && indexSelectedPost == index {
                HStack {
                    Button("Отменить") {
                        redactCardAction = false
                    }
                    .foregroundColor(.gray)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    
                    Spacer()
                    
                    Button("Сохранить") {
                        // Сохраняем изменения
                        let updatedPost = viewModel.arrayActionsPost[index]
                        YandexDBManager.shared.updatePost(
                            nameCollection: "postActionsData",
                            postId: updatedPost.idPost,
                            updatedData: updatedPost,
                            completion: { _ in }
                        )
                        redactCardAction = false
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                    .cornerRadius(8)
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            
            // Действия (лайк, жалоба)
            HStack(spacing: 20) {
                // Лайк
                Button(action: {
                    viewModel.setReaction(
                        indexPost: index,
                        typePost: "action",
                        nameCollection: "postActionsData",
                        idPost: post.idPost
                    )
                }) {
                    HStack(spacing: 4) {
                        let isMyReaction = post.reactionsInfo.keys.contains(viewModel.myidProffile)
                        let reactionType = isMyReaction ? (post.reactionsInfo[viewModel.myidProffile] == "true" ? "heart.fill" : "heart") : "heart"
                        
                        Image(systemName: reactionType)
                            .foregroundStyle(isMyReaction ? .red : .gray)
                        
                        if post.countReactions != "0" {
                            Text(post.countReactions)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                // Жалоба
                Button(action: {
                    self.postTextMess = post.titlePost
                    self.idUserBADviolator = post.idAutor
                    self.userGOOGpersonSender = viewModel.myidProffile
                    self.idDocument = post.idPost
                    self.typeDocument = "ЛЕНТА событий в городе"
                    self.collection = "postActionsData"
                    self.text = post.descriptionPost
                    self.textComment = ""
                    sendShowComplaint = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "flag")
                            .foregroundColor(.gray)
                        Text("Пожаловаться")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color.white)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal, 8)
        
    }
    
    private func showSettingsAlert() {
        showAlertPhoto = true
    }
    
    func loadImage(from item: PhotosPickerItem?) async -> UIImage? {
        guard let item = item else { return nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: data)
    }
}
