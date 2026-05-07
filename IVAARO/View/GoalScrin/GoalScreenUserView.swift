//
//  GoalScreenUserView.swift
//  IVAARO
//
//  Created by Евгений Черников on 20.05.2025.
//

import Foundation
import SwiftUI


struct GoalScreenUserView: View {
@State private var isPressedChangePhoto = false
@State private var scrollOffset: CGFloat = 70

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

// let columns = [GridItem(.fixed(200)), GridItem(.fixed(200))]
let columns = [
GridItem(.flexible(), spacing: 5), // Уменьшите spacing здесь
GridItem(.flexible(), spacing: 5)
]

@EnvironmentObject private var router: NavigationRouter

var body: some View {
    Text("экран к удалению")
/* ZStack{
    
    VStack{
        
        /// ВЕРХНЯЯ НАВИГАЦИОННАЯ ПАНЕЛЬ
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
                    .padding(.trailing, 10)
                    .padding(.top, -110)
                
                Text(viewModel.userProfile.profession )
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 10)
                    .padding(.top, -75)
                
                Text(viewModel.userProfile.country )
                    .font(.system(size: 18, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 10)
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
                    .padding(.trailing, 80)
                    .padding(.top, 100)
                
                Text(viewModel.userProfile.registrationDate )
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 20)
                    .padding(.top, 100)
                ///--------------------------------------------------------
            }.offset(y: 20)
        }
        .frame(height: 200)
        
        /// НАВИГАЦИОННАЯ ПАНЕЛЬ ______________
        ZStack {
            // Color.green.opacity(0.2)
            Rectangle()
                .cornerRadius(30)
//
                .frame(width: UIScreen.main.bounds.width - 20)
                .frame(height: 70)
                .foregroundStyle(Color.gray.opacity(0.2))
                .blur(radius: 3)
                .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .stroke(.white.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
       
            
            HStack(spacing: 0) { // Ряд кнопок
                // Кнопка 1
                VStack(spacing: 4) {
                    viewModel.fbtnutn(focuse: false, size: 25, iconS: "bag", idWhose:  viewModel.AlienidProffile) {
                        print("tap 1")
                        router.navigateTo(.FirstScreenUserView)
                    }
                    Text("Работа")
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity)
                
                // Кнопка 2
                VStack(spacing: 4) {
                    viewModel.fbtnutn(focuse: false, size: 25, iconS: "airplane.circle", idWhose:  viewModel.AlienidProffile) {
                        print("tap 3")
                        router.navigateTo(.AllCountryScreenUserView)
                    }
                    Text("Путещевствия")
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity)
                
                // Кнопка 3
                VStack(spacing: 4) {
                    viewModel.fbtnutn(focuse: true, size: 25, iconS: "paintpalette", idWhose:  viewModel.AlienidProffile) {
                        print("tap 2")
                    //    router.navigateTo(.GoalScrinUserView)
                    }
                    Text("Хобби")
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity)
                
                // Кнопка 4
                VStack(spacing: 2) {
                    viewModel.fbtnutn(focuse: false, size: 25, iconS: "paperplane.circle", idWhose:  viewModel.AlienidProffile) {
                        print("tap 4")
                        router.navigateTo(.Chats)
                    }
                    Text("Чат")
                        .font(.system(size: 12))
                }
                .frame(maxWidth: .infinity)
            }
            
        }  .frame(height: 80)
            //.padding(.top, -618)
            .zIndex(1)

        
        /// ПАНЕЛЬ КАРТОЧЕК
        ZStack {
            //Color.yellow.opacity(0.2)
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
                        
                        if mainCell.identType == "hobbi" { // только карточки хобби
                            
                            ZStack {
                                // Основной контент (текст)
                                VStack(alignment: .leading) {
                                    Text(mainCell.title)
                                        .padding(.top, 10)
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white.opacity(0.9))
                                    Text(mainCell.description)
                                        .padding(.top, 0)
                                        .foregroundColor(.black)
                                    Spacer()
                                }
                                
                                // Трофей в правом нижнем углу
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
                                                .foregroundColor(.yellow)
                                            
                                            RoundedRectangle(cornerRadius: 100)
                                                .fill(Color.white.opacity(0.8))
                                                .frame(width: 20, height: 20)
                                                .offset(x: 6, y: 6) // Смещаем кружок вниз и вправо
                                            
                                            // Rank number
                                            Text("\(mainCell.numbWin)")
                                                .font(.system(size: 10, weight: .medium))
                                                .foregroundColor(.black.opacity(0.9))
                                                .offset(x: 6, y: 6) // То же смещение для текста
                                        }
                                        .offset(x: -15, y: -10)
                                        
                                        /// цели
                                        ZStack {
                                            Image(systemName: "scope")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(height: 27)
                                                .foregroundColor(.black)
                                            
                                            RoundedRectangle(cornerRadius: 100)
                                                .fill(Color.white.opacity(0.8))
                                                .frame(width: 20, height: 20)
                                                .offset(x: 6, y: 6) // Смещаем кружок вниз и вправо
                                            
                                            // Rank number
                                            Text("\(mainCell.numbGoal)")
                                                .font(.system(size: 15, weight: .medium))
                                                .foregroundColor(.black.opacity(0.9))
                                                .offset(x: 6, y: 6) // То же смещение для текста
                                        }
                                        .offset(x: -10, y: -10)
                                    }
                                }
                            }
                            .frame(width: UIScreen.main.bounds.width / 2 - 20, height: 130)
                            
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        First().getColor(for: mainCell).opacity( Double(mainCell.opacity) ?? 1.0  ),
                                        Color.black.opacity(0.6)
                                    ]),
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                                .cornerRadius(20)
                            )
                            .padding(.leading, 15)
                            .padding(.trailing, 15)
                            
//                            .scaleEffect(tappedIndex == i ? 1 :
//                                            (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 1.0 : 1.0)
//                            .shadow(color: .black.opacity(tappedIndex == i ? 0.5 :
//                                                            (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 0.4 : 0.2),
//                                    
//                                    radius: tappedIndex == i ? 10 :
//                                        (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 15 : 5,
//                                    x: 0, y: tappedIndex == i ? 5 :
//                                        (draggingItem2 != nil && draggingItem2?.imd != mainCell.imd) ? 8 : 2)
//                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: tappedIndex)
//                            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: draggingItem2)
//                            .zIndex(draggingItem2?.imd == mainCell.imd ? 1 : 0)
//                            
                            
                            /// ОБРАБОТКА КАСАНИЙ -------------------------------------------------------------------------------
                            .onTapGesture {
                                tappedIndex = i
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    tappedIndex = nil
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    guard !tap22 else { return }
                                    print("Касание: \(mainCell.title) =id= \(mainCell.imd)") // Wed Design =id= AB636A15-8B83-4AF0-A85E-24BEB03E2B04
                                    cellDataLocal2 = [mainCell.title, mainCell.imd]
                                    
                                    mainCell_value = Double(mainCell.opacity) ?? 0.2
                                    cellID = mainCell.imd
                                    // вызвать функцию из vm которая принимет id ищет по id нужный массив присваивает его новому свойству которое находится в vm и после завершения работы функции вызывается переход на другой экран
                                    //
                                    viewModel.extractCellRoadMap(id: mainCell.imd) {
                                        router.navigateTo(.RoadMap)
                                    } // выделяет нужный массив из большого массива и потом переход на экран - с этого момента там в массиве уже есть инфа
                                }
                            }
                            
//                            .simultaneousGesture(
//                                TapGesture(count: 2).onEnded {
//                                    tap22 = true
//                                    print("Двойное касание: \(mainCell.title) =id= \(mainCell.imd)") // English leval C2 =id= 9CA62A0D-4FBD-4BB4-9887-854812DAF0C7
//                                    cellDataLocal2 = [mainCell.title, mainCell.imd]
//                                    
//                                    mainCell_value = Double(mainCell.opacity) ?? 0.2
//                                    //  print("=========    значение для слайдера показать = \(mainCell_value)") // =========    значение для слайдера показать = 0.9
//                                    cellID = mainCell.imd
//                                    withAnimation(.easeInOut(duration: 0.3)) {
//                                        showSETCollorView2.toggle()
//                                    }
//                                    
//                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
//                                        tap22 = false
//                                    }
//                                }
//                            )
                            /// --------------------------------------------------------------
//                            .onDrag {
//                                print("Начало перетаскивания: \(mainCell.title)")
//                                self.draggingItem2 = mainCell
//                                return NSItemProvider(object: mainCell.imd as NSString)
//                            }
//                            .onDrop(
//                                of: [.text],
//                                delegate: DragRelocateDelegate(
//                                    item: mainCell,
//                                    items: $viewModel.cellAllInfo,
//                                    draggingItem: $draggingItem2
//                                )
//                            )
                        }
                    }//
                }
                
                
                
            }
            
//            .onAppear {
//                UIScrollView.appearance().contentOffset.y = 70
//            }
            
        }
        .padding(.bottom, -80)
        .padding(.top, -80)
        
 
        Spacer()
        
        /// НИЖНИЙ ТАП-БАР
        ZStack {
            //  Color.purple.opacity(0.9)
            Spacer()
            TapBar2(typeCard: "hobbi") /// ну очень проблемный тап бар !!!!!
        }
        .frame(height: 0)
        
        
    }
    
    ///_______ ЭКРАН ЦВЕТ ЯЧЕЙКИ ____________
//    .overlay(
//        Group {
//                if showSETCollorView2 {
//                ZStack{
//                    
//                    Rectangle()
//                        .fill(Color.gray.opacity(0.2))
//                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
//                        .ignoresSafeArea()
//                        .cornerRadius(5)
//                        .onTapGesture {
//                            generator2.prepare()
//                            generator2.impactOccurred()
//                            withAnimation(.easeInOut(duration: 3)) {
//                                showSETCollorView2 = false
//                            }
//                        }
//                    
//                    ScrollView{
//                        
//                        ZStack{
//                            Rectangle()
//                                .fill(Color.white.opacity(0))
//                                .ignoresSafeArea()
//                                .cornerRadius(35)
//                                .frame(width: UIScreen.main.bounds.width - 35, height: UIScreen.main.bounds.height * 1.5)
//                            
//                            ZStack{
//                                
//                                Rectangle()
//                                    .fill(Color.white.opacity(0.4))
//                                    .cornerRadius(35)
//                                    .frame(width: UIScreen.main.bounds.width - 30, height: 200)
//                                
//                                VStack{
//                                    ZStack{
//                                        Rectangle()
//                                            .fill(Color.gray.opacity(0.7))
//                                            .cornerRadius(35)
//                                            .frame(width: UIScreen.main.bounds.width - 40, height: 40)
//                                        
//                                        let w: CGFloat = 25
//                                        
//                                        HStack{
//                                            Rectangle().fill(Color.red).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - red")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "red", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.orange).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - orange")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "orange", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.yellow).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - yellow")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "yellow", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.green).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - green")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "green", id: cellID)
//                                                
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.blue).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - blue")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "blue", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.purple).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - purple")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "purple", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.pink).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - pink")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "pink", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.gray).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - gray")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "gray", id: cellID)
//                                            }
//                                            Spacer()
//                                            Rectangle().fill(Color.white).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - white")
//                                                self.viewModel.redactCellColorFirstScreen(newcollor: "white", id: cellID)
//                                            }
//                                            
//                                        }
//                                        .padding(.horizontal, 5)
//                                    }
//                                    
//                                    
//                                    
//                                    Slider(
//                                        value: $localOpacity,
//                                        in: 0.1...1.0,
//                                        step: 0.01,
//                                        onEditingChanged: { editing in
//                                            
//                                            viewModel.redactCellOpacitiFirstScreen(newOpacity: localOpacity, id: cellID)
//                                        }
//                                    )
//                                    .frame(width: UIScreen.main.bounds.width - 50)
//                                    .onAppear {
//                                        
//                                        localOpacity = mainCell_value
//                                    }
//                                    .onChange(of: localOpacity) { newValue in
//                                        
//                                        viewModel.redactCellOpacitiFirstScreen(newOpacity: localOpacity, id: cellID)
//                                    }
//                                    // слайдер---------------------------------------------------------
//                                    
//                                    
//                                    HStack{
//                                        Button(action: {
//                                            print("нажал - Удалить ячейку")
//                                            
//                                            viewModel.removeCell(id: cellDataLocal2[1])
//                                            showSETCollorView2.toggle()
//                                            viewModel.updateCellAllInfo(completion: { }) // сохранил изменения на fb
//                                            
//                                        }, label: {
//                                            Text("Удалить ячейку")
//                                                .frame(height: 35)
//                                                .font(.system(size: 16, weight: .bold, design: .default))
//                                                .background(Color.clear)
//                                                .foregroundStyle(.red)
//                                                .cornerRadius(15)
//                                            
//                                        })
//                                        .padding()
//                                        
//                                        Spacer()
//                                        
//                                        Button(action: {
//                                            print("нажал - OK ячейку")
//                                            viewModel.updateCellAllInfo(completion: { })
//                                            showSETCollorView2.toggle()
//                                            
//                                        }, label: {
//                                            Text("Сохранить")
//                                                .frame(width: 60, height: 35)
//                                                .font(.system(size: 16, weight: .bold, design: .default))
//                                                .background(Color.blue.opacity(0.5))
//                                                .foregroundStyle(.black)
//                                                .cornerRadius(15)
//                                        })
//                                        .padding()
//                                    }
//                                }
//                                .frame(width: UIScreen.main.bounds.width - 40)
//                            }
//                            .padding(.top, -100)
//                        }
//                    }.scrollIndicators(.hidden)
//                }
//                .transition(.move(edge: .bottom)) // Плавное появление снизу
//                .zIndex(1) // Убедитесь, что меню поверх всего
//                
//            }
//        }
//    )
    
} .navigationBarBackButtonHidden(true)
    .navigationBarHidden(true)

*/
}
}

///старый дизайн
//struct GoalScreenUserView: View {
//    
//    // @State private var toFirstScrin = false
//    @State  var toCell: Bool = false
//    @State var tap22: Bool = false
//    private let generator2 = UIImpactFeedbackGenerator(style: .medium)
//    @EnvironmentObject var viewModel: ViewModel // Берём существующую
//    
//    @State var nameSpecialiti2 = "WEB designer"
//    @State var discrSpecialiti2 = "my way fo professions"
//    
//    @State private var showSETCollorView2 = false
//    @EnvironmentObject private var router: NavigationRouter
//    @State private var draggingItem2: GoalCell?
//    @State private var cellDataLocal2 = [String]()
//    @State private var isEditing2: Bool = false
//    @State private var draggingItem: Item?
//    
//    @State  var  cellID: String
//    @State var mainCell_value: Double = 0.2
//    @State private var localOpacity: Double = 0.95
//    
//    let columns2 = [GridItem(.fixed(200)), GridItem(.fixed(200))]
//    
//    var body: some View {
//        ZStack{
//            VStack {
//                HStack {
//                    
//                    ZStack{
//                        Image("avatar")
//                            .resizable()
//                            .aspectRatio(contentMode: .fill)
//                            .frame(width: 100, height: 100)
//                            .clipShape(RoundedRectangle(cornerRadius: 20))
//                            .padding(.top, 0)
//                        
//                        
//                    }
//                    
//                    VStack{
//                        Text(viewModel.userProfile.profession)
//                            .multilineTextAlignment(.leading)
//                            .font(.system(size: 15, weight: .black))
//                            .padding(.leading, 0)
//                        Spacer()
//                        
//                        
//                        Text(viewModel.userProfile.name)
//                            .multilineTextAlignment(.leading)
//                            .font(.system(size: 15, weight: .black))
//                            .padding(.leading, 0)
//                    }
//                    Spacer()
//                    
//                    
//                    VStack(alignment: .leading) {
//                        Text("Достижений")
//                            .font(.system(size: 15, weight: .medium))
//                        Text("Рейтинг")
//                            .font(.system(size: 15, weight: .medium))
//                        Text("Спам")
//                            .font(.system(size: 15, weight: .medium))
//                        Text("Мест")
//                            .font(.system(size: 15, weight: .medium))
//                        Text("Профиль от")
//                            .font(.system(size: 15, weight: .medium))
//                        Spacer()
//                    }
//                    Spacer()
//                    
//                    VStack(alignment: .leading) {
//                        Text(viewModel.userProfile.achievements ) // Достижений
//                            .font(.system(size: 15, weight: .bold))
//                        Text(viewModel.userProfile.rating) // Рейтинг
//                            .font(.system(size: 15, weight: .bold))
//                        Text(viewModel.userProfile.spamCount)  // Спам
//                            .font(.system(size: 15, weight: .bold))
//                        Text(viewModel.userProfile.locatesNumb)  // мест
//                            .font(.system(size: 15, weight: .bold))
//                        Text(viewModel.userProfile.registrationDate)  // дата регистрац
//                            .font(.system(size: 15, weight: .bold))
//                        Spacer()
//                    }
//                    Spacer()
//                    
//                    
//                }
//                .frame(width: .infinity, height: 100)
//                .padding()
//                
//                Spacer()
//                
//                VStack {
//                    
//
//                    ZStack { // Навигационная панель
//                        Color.gray
//                            .edgesIgnoringSafeArea(.all)
//                        
//                        VStack(spacing: 4) { // Основной контейнер
//                            HStack(spacing: 0) { // Ряд кнопок
//                                // Кнопка 1
//                                VStack(spacing: 2) {
//                                    FactButt().fbtnutn(focuse: false, size: 25, iconS: "crown.fill") {
//                                        print("tap 1")
//                                        router.navigateTo(.FirstScrin)
//                                    }
//                                    Text("Работа")
//                                        .font(.system(size: 12))
//                                }
//                                .frame(maxWidth: .infinity)
//                                
//                            
//                                
//                                // Кнопка 2
//                                VStack(spacing: 2) {
//                                    FactButt().fbtnutn(focuse: false, size: 25, iconS: "photo") {
//                                        print("tap 3")
//                                        router.navigateTo(.AllCountryScreen)
//                                    }
//                                    Text("Путещевствия")
//                                        .font(.system(size: 12))
//                                }
//                                .frame(maxWidth: .infinity)
//                                
//                                // Кнопка 3
//                                VStack(spacing: 2) {
//                                    FactButt().fbtnutn(focuse: false, size: 25, iconS: "star.fill") {
//                                        print("tap 2")
//                                       // router.navigateTo(.GoalScrin)
//                                    }
//                                    Text("Хобби")
//                                        .font(.system(size: 12))
//                                }
//                                .frame(maxWidth: .infinity)
//                                
//                                // Кнопка 4
//                                VStack(spacing: 2) {
//                                    FactButt().fbtnutn(focuse: false, size: 25, iconS: "paperplane.circle") {
//                                        print("tap 4")
//                                        router.navigateTo(.Chats)
//                                    }
//                                    Text("Чат")
//                                        .font(.system(size: 12))
//                                }
//                                .frame(maxWidth: .infinity)
//                                
//                                
//                            }
//                            .padding(.horizontal, 8)
//                        }
//                        .frame(height: 55)
//                    }
//                    .padding(.top, 0)
//                    .frame(height: 55)
//                    
//                    .navigationBarBackButtonHidden(true)
//                    .navigationBarHidden(true)
//                    
//                    Spacer()
//                    
//                    ScrollView {
//                        
//                        LazyVGrid(columns: columns2, spacing: 20) {
//                            ForEach(viewModel.cellAllInfo.indices, id: \.self) { i in
//                                // Берем первый элемент каждого подмассива верхнего уровня
//                                let mainCell = viewModel.cellAllInfo[i].first?.first ?? GoalCell(
//                                    title: "Default Job",
//                                    description: "",
//                                    progress: "",
//                                    color: "",
//                                    opacity: "",
//                                    url: "",
//                                    url2: "",
//                                    imd: UUID().uuidString,
//                                    numbWin: 0,
//                                    numbGoal: 0,
//                                    identType: ""
//                                )
//                                
//                                if mainCell.identType == "hobbi" {
//                                
//                                VStack {
//                                    Text("\(mainCell.title)")
//                                        .padding(.top, 20)
//                                        .font(.system(size: 20, weight: .bold))
//                                        .foregroundColor(.white.opacity(0.9))
//                                    Text("\(mainCell.description)")
//                                        .padding(.top, 10)
//                                        .foregroundColor(.black)
//                                    Spacer()
//                                    
//                       
//                                }
//                                .frame(width: UIScreen.main.bounds.width / 2 - 20, height: 130)
//                                
//                                .background(
//                                    LinearGradient(
//                                        gradient: Gradient(colors: [First().getColor(for: mainCell).opacity( Double(mainCell.opacity) ?? 1.0  ),
//                                                                    Color.black.opacity(0.6)]),
//                                        startPoint: .bottom,
//                                        endPoint: .top
//                                    )
//                                    .cornerRadius(20)
//                                )
//                                .padding(.leading, 15)
//                                .padding(.trailing, 15)
//                                
//                                /// КАСАНИЯ
//                                //---------------------------------------------------------------------------------------------------------------
//                                .onTapGesture {
//                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                                        guard !tap22 else { return }
//                                        print("касание быстрое \(mainCell.title) =id= \(mainCell.imd)")
//                                        cellDataLocal2.removeAll()
//                                        cellDataLocal2 = [mainCell.title, mainCell.imd]
//                                        mainCell_value = Double(mainCell.opacity) ?? 0.2
//                                        cellID = mainCell.imd
//                                        // вызвать функцию из vm которая принимет id ищет по id нужный массив присваивает его новому свойству которое находится в vm и после завершения работы функции вызывается переход на другой экран
//                                        //
//                                        viewModel.extractCellRoadMap(id: mainCell.imd) {
//                                            router.navigateTo(.RoadMapsUserView)
//                                        }
//                                        
//                                    }
//                                }
//
//                            }//
//                        }
//                        }
//                        .padding()
//                        
//                        
//                    }
//                    Spacer()
//                    
//                    ZStack {
//                        TapBar2(typeCard: "hobbi")
//                    }
//                    .frame(maxWidth: .infinity, maxHeight: 100)
//                }
//                .edgesIgnoringSafeArea(.bottom)
//                .navigationBarBackButtonHidden(true)
//                .navigationBarHidden(true)
//                
//            }
//            ///_______ ЭКРАН ЦВЕТ ЯЧЕЙКИ _______________________________
////            if showSETCollorView2 {
////                ZStack{ // вот это представление проблемное - кторое мелькает при переходе на следуюзий экран RoadMap()
////                    
////                    Rectangle()
////                        .fill(Color.black.opacity(0.2))
////                        .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
////                        .ignoresSafeArea()
////                        .cornerRadius(5)
////                        .onTapGesture {
////                            generator2.prepare()
////                            generator2.impactOccurred()
////                            withAnimation(.easeInOut(duration: 0.3)) {
////                                showSETCollorView2 = false
////                            }
////                        }
////                    
////                    ScrollView{
////                        
////                        ZStack{
////                            Rectangle()
////                                .fill(Color.white.opacity(0))
////                                .ignoresSafeArea()
////                                .cornerRadius(35)
////                                .frame(width: UIScreen.main.bounds.width - 35, height: UIScreen.main.bounds.height * 1.5)
////                            
////                            ZStack{
////                                
////                                Rectangle()
////                                    .fill(Color.white.opacity(0.7))
////                                    .cornerRadius(35)
////                                    .frame(width: UIScreen.main.bounds.width - 30, height: 200)
////                                
////                                VStack{
////                                    ZStack{
////                                        Rectangle()
////                                            .fill(Color.gray.opacity(0.7))
////                                            .cornerRadius(35)
////                                            .frame(width: UIScreen.main.bounds.width - 40, height: 40)
////                                        
////                                        let w: CGFloat = 25
////                                        
////                                        HStack{
////                                            Rectangle().fill(Color.red).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - red")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "red", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.orange).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - orange")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "orange", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.yellow).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - yellow")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "yellow", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.green).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - green")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "green", id: cellID)
////                                                
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.blue).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - blue")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "blue", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.purple).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - purple")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "purple", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.pink).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - pink")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "pink", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.gray).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - gray")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "gray", id: cellID)
////                                            }
////                                            Spacer()
////                                            Rectangle().fill(Color.white).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - white")
////                                                self.viewModel.redactCellColorFirstScreen(newcollor: "white", id: cellID)
////                                            }
////                                            
////                                        }
////                                        .padding(.horizontal, 5)
////                                    }
////                                    
////                                    
////                                    
////                                    Slider(
////                                            value: $localOpacity,
////                                            in: 0.1...1.0,
////                                            step: 0.01,
////                                            onEditingChanged: { editing in
////
////                                                viewModel.redactCellOpacitiFirstScreen(newOpacity: localOpacity, id: cellID)
////                                            }
////                                        )
////                                        .frame(width: UIScreen.main.bounds.width - 50)
////                                        .onAppear {
////
////                                            localOpacity = mainCell_value ///здесь есть какойто БАААААГГГГГ ----------------------------------- Wed Design
////                                        }
////                                        .onChange(of: localOpacity) { newValue in
////
////                                            viewModel.redactCellOpacitiFirstScreen(newOpacity: localOpacity, id: cellID)
////                                        }
////                                    // слайдер---------------------------------------------------------
////                                    
////                                    
////                                    HStack{
////                                        Button(action: {
////                                            print("нажал - Удалить ячейку")
////                                            showSETCollorView2.toggle()
////                                            
////                                        }, label: {
////                                            Text("Удалить ячейку")
////                                                .frame(height: 35)
////                                                .font(.system(size: 16, weight: .bold, design: .default))
////                                                .background(Color.clear)
////                                                .foregroundStyle(.red)
////                                                .cornerRadius(15)
////                                            
////                                        })
////                                        .padding()
////                                        
////                                        Spacer()
////                                        
////                                        Button(action: {
////                                            print("нажал - OK ячейку")
////                                            showSETCollorView2.toggle()
////                                            
////                                        }, label: {
////                                            Text("OK")
////                                                .frame(width: 60, height: 35)
////                                                .font(.system(size: 16, weight: .bold, design: .default))
////                                                .background(Color.blue.opacity(0.5))
////                                                .foregroundStyle(.black)
////                                                .cornerRadius(15)
////                                        })
////                                        .padding()
////                                    }
////                                }
////                                .frame(width: UIScreen.main.bounds.width - 40)
////                            }
////                            .padding(.top, -100)
////                        }
////                    }.scrollIndicators(.hidden)
////                }
////                .transition(.move(edge: .bottom)) // Плавное появление снизу
////                .zIndex(1) // Убедитесь, что меню поверх всего
////            }
//        }
//    }
//    
//}
//

//#Preview {
//    GoalScrin()
//}
















