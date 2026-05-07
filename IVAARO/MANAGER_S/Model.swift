//
//  Model.swift
//  AAIVA
//
//  Created by Евгений Черников on 18.03.2025.
//

import Foundation
import SwiftUI



/// ВСЯ ОБЩАЯ ИНФА ЮЗЕРА----------------------------------------------------------------------------------------------------------------------------------------------------
struct UserDataProfile {
    
    var name: String
    var email: String
    var avatar: String
    var  profession: String
    var  country: String
    var  achievements: String
    var  rating: String
    var  registrationDate: String
    var  spamCount: String
    var  language: String
    var  themeColor: String
    var  themeOpacity: String
    var  locatesNumb: String
    var statusUser: String // статус профиля который юзер сам указывает
    var nickName: String
    var placeOfResidence: String
    var secondLanguage: String 
    var ratingAllInfo: [String : String]
    var countActions: Int
    var countComplaint: Int
    var allidComplaintUsers: [String]
   
    var accountstatus: String // enum AccountStatus
    var dateChangeAccountStatus: String
    var dateOfBirth: String
     //.

    init() {
        self.name = "Имя"
        self.email = "email"

        self.avatar = "ссылка на фото"
        self.profession = "Профессия"
        self.country = "Страна проживания"
        self.achievements = "1"
        self.rating = "0"
        self.registrationDate = ""
        self.spamCount = "0"
        self.language = "Ваш основной язык"
        self.themeColor = "cyan"
        self.themeOpacity = "1"
        self.locatesNumb = "1"
        self.statusUser = "Укажите статус"
        self.nickName = ""
        self.placeOfResidence = "Место / город проживания"
        self.secondLanguage = ""
        self.ratingAllInfo = [:]
        self.countActions = 0
        self.countComplaint = 0
        self.allidComplaintUsers = []
        
        self.accountstatus = "active"
        self.dateChangeAccountStatus = "дата" // стоит или дата регистрации или при изменении аккаунта - ставлю новую дату удаления или блокировки - используется для отслеживания хранения даных пользователя в безе данных согласно фз152
        self.dateOfBirth = ""
    }
    
    
}

enum AccountStatus: String, Codable {
    case active = "active"        // - полностью работоспособный и доступный для всех аккаунт
    case deleted = "deleted"      // - пользователь сам удалил свой аккаунт -  и я ставлю ему  deleted и теперь в поиске его аакунт не отображается и на его профиль попасть нельзя = аллерт профиль удален, и через три года если не заходить - то профиль полностью удалится из базы дынных, но если данный яндексID снова зарегается - то он снова попадает в этот свой аккаунт и статусакка поменяю на active
    case block = "block"  // block - значит аакунт блокирется навсегда для доступа к нему + хранится в базе всегда и при попытке зарегать этот яндексID = аллерт - аккаунт заблокирован навсегда из-за нарушения правил сообщества MEETWAY
}

/// РЕГИСТРАЦИЯ----------------------------------------------------------------------------------------------------------------------------------------------------
//struct UserAuth {
//    var name: String
//    var email: String
//    var password: String
//    var nickName: String
//    
//    init(name: String, email: String, password: String, nickName: String) {
//        self.name = name
//        self.email = email
//        self.password = password
//        self.nickName = nickName
//    }
//}


struct UserAuth {
    let name: String
    let email: String
    let password: String
    let nickName: String
    let yandexID: String?
    let yandexToken: String?
  
    
    init(name: String, email: String, password: String, nickName: String, yandexID: String? = nil, yandexToken: String? = nil) {
        self.name = name
        self.email = email
        self.password = password
        self.nickName = nickName
        self.yandexID = yandexID
        self.yandexToken = yandexToken
    }
}

/// ВСЕ ЦЕЛИ И ДОСТИЖЕНИЯ----------------------------------------------------------------------------------------------------------------------------------------------------
struct UserDataCellsInfo {
    var arrayAllCellsInfo: [[[GoalCell]]]
    init() {
        self.arrayAllCellsInfo = [
            [
                [GoalCell(title: "Архитектор", description: "Мой путь к профессии", progress: "85", color: "cyan", opacity: "0.9", url: "1", url2: "2", imd: UUID().uuidString, numbWin: 0, numbGoal: 0, identType: "job")],
                
                [GoalCell(title: "МГУ", description: "Красный диплом", progress: "100", color: "cyan", opacity: "0.9", url: "", url2: "ссылка на фото", imd: "5", numbWin: 0, numbGoal: 1, identType: "")],
                
                [GoalCell(title: "6 лет", description: "опыт работы более 6 лет", progress: "98", color: "cyan", opacity: "0.8", url: "ссылка на фото", url2: "", imd: "6", numbWin: 0, numbGoal: 1, identType: "")],
        
                [GoalCell(title: "курсы", description: "Прохожу регулярно профессиональные курсы", progress: "71", color: "cyan", opacity: "0.9", url: "ссылка на фото", url2: "", imd: "7", numbWin: 0, numbGoal: 1, identType: "")]
        

            ],
            [
                [GoalCell(title: "Ваш навык..", description: "Названия таких карточек позволяют найти Вас через поиск", progress: "43", color: "cyan", opacity: "0.9", url: "1", url2: "2", imd: UUID().uuidString, numbWin: 0, numbGoal: 1, identType: "job")],
                
                [GoalCell(title: "шаг 1", description: "Расскажите о пути к цели", progress: "22", color: "cyan", opacity: "0.9", url: "", url2: "ссылка на фото", imd: "5", numbWin: 0, numbGoal: 1, identType: "")],
                
                [GoalCell(title: "Все иконки можно изменять", description: "", progress: "25", color: "cyan", opacity: "0.8", url: "ссылка на фото", url2: "", imd: "6", numbWin: 0, numbGoal: 1, identType: "")],
        
                [GoalCell(title: "Шаг на пути к цели", description: "", progress: "29", color: "cyan", opacity: "0.9", url: "ссылка на фото", url2: "", imd: "7", numbWin: 0, numbGoal: 1, identType: "" )]
        

            ],
            [
                [GoalCell(title: "Бег 👟", description: "Люблю бегать в свободное время", progress: "43", color: "cyan", opacity: "0.9", url: "1", url2: "2", imd: UUID().uuidString, numbWin: 0, numbGoal: 1, identType: "hobbi")],
                
                [GoalCell(title: "25 км", description: "масимальяная пройденная дистанция", progress: "100", color: "cyan", opacity: "0.9", url: "", url2: "ссылка на фото", imd: "5", numbWin: 0, numbGoal: 1, identType: "")],
                
                [GoalCell(title: "01.01.25", description: "пробежал 10км", progress: "100", color: "cyan", opacity: "0.8", url: "ссылка на фото", url2: "", imd: "6", numbWin: 0, numbGoal: 1, identType: "")],
        
                [GoalCell(title: "Цель", description: "Пробежать сверхмарафон 100км", progress: "25", color: "cyan", opacity: "0.9", url: "ссылка на фото", url2: "", imd: "7", numbWin: 0, numbGoal: 1, identType: "" )]
        

            ]
        ]
    }
}

struct GoalCell: Codable {
    var title: String
    var description: String
    var progress: String
    var color: String
    var opacity: String
    var url: String
    var url2: String
    var imd: String
    
    var numbWin: Int
    var numbGoal: Int
    var identType: String
}

/// ВСЕ МЕСТА----------------------------------------------------------------------------------------------------------------------------------------------------
struct LocatesUser: Codable {
    var arrayLocateInfo: [ LocationInfo ]
    
    init() {
        self.arrayLocateInfo = [
             
            LocationInfo(country: "Россия", comment1: "Моя родина ❤️", place:
                            
                            [place(place: "Санкт-Петербург", comment2: "Удивительный город 😇", url1: "https://storage.yandexcloud.net/baket-ivaaro/users/ShWOosv5KHeuyvGlBnrGInRGzFv2/1EEB32E4-2BC3-4A6D-9B73-4FD4869A0E9D.jpg", url2: "", idPlace: UUID().uuidString)
                             
                            ],
                         
                         id: UUID().uuidString)
                
     
            
            
        ]
    }
}

struct LocationInfo: Codable {
    var country: String
    var comment1: String
    var place: [ place ]
    var id: String
 
}

struct place: Codable, Hashable {
    var place: String
    var comment2: String
    var url1: String
    var url2: String
    var idPlace: String
}

///чаты-----------------------------------------------------------------------------------------------------------------------------------------------------------------------



/// view элемент
struct CustomRoundedRectangle: Shape {
    var corners: UIRectCorner
    var radius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect,
                                byRoundingCorners: corners,
                                cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

/// для view элемента при создании ячеек роад мапа
struct Item: Identifiable, Hashable {
    let title: String
    var collor: String
    let progress: String
    let description: String
    let opacity: String
    let url: String
    let url2: String
    let id: String
}


// СТРУКТУРЫ ДЛЯ ПАГИНАЦИИ чатов !
    struct ChatWithPreview {
        let chat: Chat
        var messages: [Chats.Message] // Только 10 последних
        var hasMoreMessages: Bool
        var isLoadingMore: Bool = false
        var lastOffset: Int = 0
    }



extension GoalCell: Identifiable {
    var id: String { imd } // Используем imd как уникальный идентификатор
}


   

extension GoalCell: Hashable {
    static func == (lhs: GoalCell, rhs: GoalCell) -> Bool {
        lhs.imd == rhs.imd
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(imd)
    }
}






/// cтурктурa DATA для лент (достижений и целей) и событий
struct postAchivementsData: Codable {
    
    var nameAutor: String
    var idAutor: String
    
    var urlImageAutor: String
    var professionAutor: String
    var townAutor: String
    var counrtyAutor: String
    var ratingAutor: String
    
    var typePost: String
    var titlePost: String
    var descriptionPost: String
    var urlImagePost: String
    var isPhoto: String

    var reactionsInfo: [String : String]
    var countReactions: String
    
    var idPost: String
    var dataCreated: String
    
    
    init(
        nameAutor: String,
        idAutor: String,
        urlImageAutor: String,
        professionAutor: String,
        townAutor: String,
        counrtyAutor: String,
        ratingAutor: String,
        typePost: String,
        titlePost: String,
        descriptionPost: String,
        urlImagePost: String,
        isPhoto: String,
        reactionsInfo: [String: String],
        countReactions: String,
        idPost: String,
        dataCreated: String
    ) {
        //  переданные значения, а не константы
        self.nameAutor = nameAutor
        self.idAutor = idAutor  
        self.urlImageAutor = urlImageAutor
        self.professionAutor = professionAutor
        self.counrtyAutor = counrtyAutor
        self.townAutor = townAutor
        self.ratingAutor = ratingAutor
        self.typePost = typePost
        self.titlePost = titlePost
        self.descriptionPost = descriptionPost
        self.urlImagePost = urlImagePost
        self.isPhoto = isPhoto
        self.reactionsInfo = reactionsInfo
        self.countReactions = countReactions
        self.idPost = idPost
        self.dataCreated = dataCreated
    }
}


// для текст - эдитора
struct DynamicHeightTextEditor: View {
    @Binding var text: String
    var minHeight: CGFloat
    var maxHeight: CGFloat
    var lineLimit: Int? = nil
    
    @State private var textEditorHeight: CGFloat = 100
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Невидимый текст для расчета высоты
            Text(text.isEmpty ? " " : text)
                .font(.body)
                .lineLimit(lineLimit) // Учитываем ограничение строк
                .background(GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            textEditorHeight = max(minHeight, min(geometry.size.height + 16, maxHeight))
                        }
                        .onChange(of: text) { _ in
                            textEditorHeight = max(minHeight, min(geometry.size.height + 16, maxHeight))
                        }
                })
                .hidden()
            
            // Сам TextEditor
            TextEditor(text: $text)
                .font(.body)
                .frame(height: textEditorHeight)
                .scrollDisabled(textEditorHeight < maxHeight)
                .lineLimit(lineLimit)
        }
    }
}









struct DynamicUITextView: UIViewRepresentable {
    @Binding var text: String
    @Binding var height: CGFloat
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.isScrollEnabled = false
        textView.delegate = context.coordinator
        textView.font = UIFont.systemFont(ofSize: 17)
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.text = text
        recalculateHeight(uiView)
    }
    
    private func recalculateHeight(_ textView: UITextView) {
        let newHeight = textView.sizeThatFits(CGSize(width: textView.bounds.width, height: .infinity)).height
        DispatchQueue.main.async {
            height = newHeight
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: DynamicUITextView
        
        init(_ parent: DynamicUITextView) {
            self.parent = parent
        }
        
        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
            parent.recalculateHeight(textView)
        }
    }
}








/// ДЛЯ НАСТРОЙКИ ЦВЕТОВ ПРИЛОЖЕНИЯ
public struct setColor {
    
    var barFont: Color                   //MARK: тап бар фон
    var barIconBackG: Color              //MARK: тап бар иконки фон
    var barIconForeG: Color              //MARK: тап бар иконки цвет
    var barText: Color                   //MARK: тап бар текст на баре
    var barSelectBackG: Color            //MARK: тап бар выбранный объект
    
    var btnTopBackScreen: Color          //MARK: кнопки назад на страницах
    var btnBigBackG: Color               //MARK: больш кнопки фон
    var btnBigForeG: Color               //MARK: больш кнопки текст
    var btnBigBorder: Color              //MARK: больш кнопки границы
    
    var btnBigEmptyBack: Color           //MARK: больш пустые кнопки фон
    var btnBigEmptyFore: Color           //MARK: больш пустые кнопки текст
    var btnBigEmptyBorder: Color         //MARK: больш пустые кнопки границы
    
    var textFieldBackG: Color            //MARK: текст поля фон
    var textFieldForeG: Color            //MARK: текст поля текст
    var textFieldForeBorder: Color       //MARK: текст поля гран
    
    var roadMapBaseCellBackG: Color      //MARK: дефолт роад мап карты фон
    var roadMapBaseCellForeG: Color      //MARK: дефолт роад мап карты текст
    
    var alertBackG: Color                //MARK: алерт общий фон
    var alertForeG: Color                //MARK: алерт текст на общем фоне
    var alertSliderFull: Color           //MARK: алерт слайдер заполнен
    var alertSliderNull: Color           //MARK: алерт слайдер пустой
    var alertForeDelete: Color           //MARK: алерт кнопка удалить
    var alertBtnBackG: Color             //MARK: алерт кнопка фон
    var alertBtnForeG: Color             //MARK: алерт кнопка текст
    
    var winIconBigCard: Color            //MARK:
    var goalconBigCard: Color            //MARK:
    var winIconTop: Color                //MARK:
    var goalconTop: Color                //MARK:
    
    var progressRoadMapCardBackG: Color                   //MARK:
    var progressRoadMapCardForeG: Color                   //MARK:
    
    var textBlackForeAll: Color                   //MARK:
    
    var bigCardJobForeTopG: Color                   //MARK:
    var bigCardJobForeDownG: Color                   //MARK:
    var bigCardJobWin: Color                   //MARK:
    var bigCardJobScope: Color                   //MARK:
    var bigCardJobIconBackG: Color                   //MARK:
    var bigCardJobIconText: Color                   //MARK:
//        var : Color                   //MARK:
}








/// ТАК КАК ВЕЛИКАЯ ЭППЛ НЕ СОЗДАЛА МОДИФИКАТОР ДЛЯ ВЫРАВНИВАНИЯ ТЕКСТА ПО ШИРИНЕ (ЛЕВО+ПРАВО ОДНОВРЕМЕННО) - ТО ПРИХОДИТСЯ ДЕЛАТЬ ВОТ ТАКИЕ ОБЕРТКИ
struct LabelAlignment: UIViewRepresentable {
    var text: String
    var textAlignmentStyle: TextAlignmentStyle
    var width: CGFloat

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.textAlignment = NSTextAlignment(rawValue: textAlignmentStyle.rawValue)!
        label.numberOfLines = 0  // Многострочный текст
        label.preferredMaxLayoutWidth = width  // Максимальная ширина
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .vertical)
        return label
    }

    func updateUIView(_ uiView: UILabel, context: Context) {
        uiView.text = text
    }
}

enum TextAlignmentStyle: Int {
    case left = 0, center = 1, right = 2, justified = 3, natural = 4
}



/// для открытия на весь экраен фото
struct FullscreenImageView: View {
    let image: UIImage
    @Binding var isPresented: Bool
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // Масштабируемое изображение
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .scaleEffect(scale)
                .offset(offset)
                .gesture(
                    MagnificationGesture()
                        .onChanged { value in
                            let delta = value / lastScale
                            lastScale = value
                            scale *= delta
                        }
                        .onEnded { _ in
                            lastScale = 1.0
                            withAnimation {
                                if scale < 1.0 {
                                    scale = 1.0
                                    offset = .zero
                                }
                            }
                        }
                )
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { gesture in
                            offset = CGSize(
                                width: lastOffset.width + gesture.translation.width,
                                height: lastOffset.height + gesture.translation.height
                            )
                        }
                        .onEnded { _ in
                            lastOffset = offset
                        }
                )
                .simultaneousGesture(
                    TapGesture(count: 2)
                        .onEnded {
                            withAnimation {
                                if scale > 1.0 {
                                    scale = 1.0
                                    offset = .zero
                                    lastOffset = .zero
                                } else {
                                    scale = 3.0
                                }
                            }
                        }
                )
            
            // Кнопка закрытия
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .padding(20)
                    }
                }
                Spacer()
            }
        }
        .statusBarHidden()
        .onDisappear {
            // Сброс параметров при закрытии
            scale = 1.0
            offset = .zero
            lastOffset = .zero
            lastScale = 1.0
        }
    }
}



struct jkg {
    let x = UserDefaults.standard.string(forKey: "kkr15") ?? "" 
    let uu = "vkewjrbg@#$%$**)(_&^%4257(&^&^$%&^**_ch35ha56ht_encryp56ti6534yon_safhd457_202346hy5_4h4v3_ertb356uiu563h__"
}



//копия
//
//
//struct jkg {
//    let x = UserDefaults.standard.string(forKey: "kkr15") ?? "" // кусок ш - фра
//    let uu = "vkewjrbg@#$%$**)(_&^%4257(&^&^$%&^**_ch35ha56ht_encryp56ti6534yon_safhd457_202346hy5_4h4v3_ertb356uiu563h__"
//}
