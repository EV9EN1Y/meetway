//
//  RoadMap.swift
//  AAIVA
//
//  Created by Евгений Черников on 23.03.2025.
//

import Foundation
import SwiftUI

struct RoadMap: View {
    

    @EnvironmentObject var viewModel: ViewModel // Берём существующую
  
    
    @State var tap22: Bool = false
    
    @State var nameSpecialiti2 = "WEB designer"
    @State var discrSpecialiti2 = "my way fo professions"
    
    @State private var localOpacity: Double = 0.95
    @State private var progressSlider: Double = 45
    
    @State private var items2 = [
        Item(title: "", collor: "", progress: "", description: "", opacity: "", url: "", url2: "", id: "")
        
    ]
    
    @State private var showTextView = false
    
    @State private var showSETCollorView = false
    
    @State private var draggingItem: Item?
    
    @State private var speed: Double = 35
    
    @State private var isEditing: Bool = false

    let generator = UIImpactFeedbackGenerator(style: .medium)
    
    let columns2 = [GridItem(.fixed(200)), GridItem(.fixed(200))]
    
    @State var isPressedChangePhoto: Bool = false
    
    @State private var cellDataLocal = [0,0]            //[Range<Array<[String]>.Index>.Element]()
    
    @EnvironmentObject private var router: NavigationRouter
    
    @FocusState var fieldFocuse: Bool
    
    var body: some View {
        
        ZStack{

            ZStack {
                
                VStack {
                    
          
                    /// ВЕРХ ПАНЕЛЬ АВАТАРА
                    // ВЕРХНЯЯ ПАНЕЛЬ С АВАТАРОМ И ИНФОРМАЦИЕЙ
                    HStack(alignment: .top, spacing: 15) {
                        // Аватарка (левый верхний угол)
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
                        
                        // Текстовые поля (справа от аватарки)
                        VStack(alignment: .leading, spacing: 4) {  // Изменил на .leading для выравнивания по левому краю
                            Text(viewModel.userProfile.name)
                                .font(.system(size: 25, weight: .black))
                                .frame(maxWidth: .infinity, alignment: .leading)  // Выравнивание по левому краю
                            
                            Text(viewModel.userProfile.profession)
                                .font(.system(size: 18, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text(viewModel.userProfile.country)
                                .font(.system(size: 18, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.top, 35)
                        .padding(.trailing, 10)  // Общий отступ справа для всей текстовой группы
                    }
                    .frame(height: 130)
                    .padding(.top, 20)
                    
                    
                    ZStack {
                        // Текст по центру
                        Text("НАВЫКИ / ПУТЬ")
                            .font(.system(size: 25, weight: .black))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity) // Растягиваем на всю ширину для центрирования
                            .padding(.top, -15)
                        
                        // Кнопка "Назад" у левого края
                        HStack {
                            Button(action: {
                                print("tap 1")
                                
                                // Объединение массивов
                                viewModel.unionArrays(idWhose: viewModel.myidProffile) { }
                                
                                // Подсчет целей и побед
                                viewModel.countNumbWinAndGoal(idWhose: viewModel.myidProffile) {
                                    router.navigateBack()
                                    viewModel.updateCellAllInfo(completion: { })
                                }
                                
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 17, weight: .semibold))
                                    Text("Назад")
                                        .font(.system(size: 17))
                                }
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen)
                            }
                            .padding(.leading, 16)
                            
                            Spacer() // Прижимаем кнопку к левому краю
                        }
                        .frame(height: 40)
                        .padding(.top, -15)
                    }
                    .frame(height: 40)
                    
                    
                    Spacer()
                  
                    
                    
                    Spacer()

                   /// ПАНЕЛЬ С  ТЕКСТОМ НАЗВАНИЯ КОНКРЕТНОГО РОАД-МАПА
                    HStack{
                        ZStack {
                           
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


                                Text("\(viewModel.arrayCells[0][0].title)")
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textBlackForeAll)
                                    .font(.system(size: 22, weight: .black))
                                    .lineLimit(2)
                                
                            }
                       
                        }
                        .frame(width: UIScreen.main.bounds.width - 20, height: 40, alignment: .center)
                       
                    }
                    .zIndex(1)
                    .padding(.top, -10)
                    
                    /// СКРОЛЛ С ЯЧЕЙКАМИ
                    ZStack {
                        // Градиентный фон
//                        LinearGradient(colors: [.gray, .black], startPoint: .bottom, endPoint: .top)
//                            .edgesIgnoringSafeArea(.all)
                        
                        ScrollView(.vertical, showsIndicators: false) {
                            
                            Color.clear
                                .frame(height: 15)
                            
                            ZStack(alignment: .top) {
                                // Слой линий (под ячейками)
                                GeometryReader { geometry in
                                    ZStack {
                                        //MARK: Вертикальные соединительные линии
                                        ForEach(1..<min(4, viewModel.arrayCells.count), id: \.self) { columnIndex in
                                            let column = viewModel.arrayCells[columnIndex]
                                            
                                            // Общая ширина для всех колонок (одинаковая в HStack и ZStack)
                                            let totalColumns = min(4, viewModel.arrayCells.count - 1)
                                            let columnWidth = geometry.size.width / CGFloat(totalColumns)
                                            
                                            // Центр текущей колонки (x-координата)
                                            let x = columnWidth * CGFloat(columnIndex) - (columnWidth / 2)
                                            
                                            ForEach(0..<column.count - 1, id: \.self) { itemIndex in
                                                // Высота ячейки + вертикальный отступ (должно совпадать с HStack!)
                                                let cellHeight: CGFloat = 140
                                                let cellVerticalPadding: CGFloat = 10 // Такой же, как в .padding(.vertical, 10)
                                                
                                                // Верхняя точка линии (низ текущей ячейки)
                                                let topY = CGFloat(itemIndex) * (cellHeight + 2 * cellVerticalPadding) + cellHeight + 30
                                                
                                                // Нижняя точка линии (верх следующей ячейки)
                                                let bottomY = CGFloat(itemIndex + 1) * (cellHeight + 2 * cellVerticalPadding) + 31
                                                
                                                // Рисуем линию от низа текущей до верха следующей ячейки
                                                Path { path in
                                                    path.move(to: CGPoint(x: x, y: topY))
                                                    path.addLine(to: CGPoint(x: x, y: bottomY))
                                                }
                                                .stroke(Color.black.opacity(0.5), lineWidth: 3)
                                            }
                                        }
                                    }
                                    .frame(
                                        width: geometry.size.width,
                                        height: CGFloat(viewModel.arrayCells.map { $0.count }.max() ?? 0) * (100 + 20) // (cellHeight + 2*padding)
                                    )
                                }
                                
                                //MARK: Слой ячеек (поверх линий)
                                HStack(alignment: .top, spacing: 0) {
                                    ForEach(1..<min(4, viewModel.arrayCells.count), id: \.self) { columnIndex in // массив конкретной карточки
                                        let column = viewModel.arrayCells[columnIndex]
                                          
                                        VStack(alignment: .center, spacing: 0) {
                                            
                                            ForEach(column.indices, id: \.self) { itemIndex in
                                                let cell = column[itemIndex]
  
                                                ZStack {
                                                    
                                                    let icon = (Double(viewModel.arrayCells[columnIndex][itemIndex].progress) ?? 0) < 95 ? "scope" : "trophy.fill"
                                                    
                                                    let color = Color.fromString(cell.color).opacity(1)
                                                    
                                                    Rectangle()
                                                        .frame(width: UIScreen.main.bounds.width / 4 + 20, height: 140)
                                                        .foregroundColor(color)
                                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                                    
                                                    
                                                        .overlay(
                                                              LinearGradient(
                                                                  gradient: Gradient(colors: [
                                                                      Color.black.opacity(0.00),
                                                                      Color.black.opacity(0.1)
                                                                  ]),
                                                                  startPoint: .bottom,
                                                                  endPoint: .top
                                                              )
                                                              .cornerRadius(20)
                                                          )
                                                    
                                                    
                                                    
                                                    
                                                    
                                                      VStack{
                                                    
                                                          //тайтл
                                                          HStack{
                                                              Text(cell.title)
                                                                  .foregroundColor(.white)
                                                                  .font(.system(size: 16, weight: .black))
                                                                  .padding(.leading, 3)
                                                                  .padding(.trailing, 3)
                                                                  .lineLimit(2)
                                                          }
                                                          .padding(.horizontal, 5)
                                                          .padding(.top, 0)
                                                          
                                                          
                                                          // описан
                                                          HStack{
                                                              Text(cell.description)
                                                                  .foregroundColor(.white)
                                                                  .font(.system(size: 14, weight: .regular))
                                                                  .padding(.leading, 3)
                                                                  .padding(.trailing, 3)
                                                                  .lineLimit(5)
                                                          }
                                                          .padding(.horizontal, 5)
                                                          .padding(.top, 7)
                                                          

                                                 Spacer()
                                                    
                                                          // нижняя часть с прогрессом
                                                          HStack(spacing: 0) {
                                                              ZStack(alignment: .leading) {
                                                                  
                                                                  let width2String = cell.progress
                                                                  let width2 = Double(width2String) ?? 0
                                                                  let width3 = CGFloat(width2) / 100 * 60
                                                                  
                                                                  Rectangle()
                                                                      .frame(width: 60, height: 20)
                                                                      .foregroundColor(.white)
                                                                      .clipShape(RoundedRectangle(cornerRadius: 8))
                                                                  
                                                                  ZStack(alignment: .center) {
                                                                      Rectangle()
                                                                          .frame(width: width3, height: 19)
                                                                          .foregroundColor(.green.opacity(0.5))
                                                                          .clipShape(RoundedRectangle(cornerRadius: 8))
                                                                      
                                                                      Text("\(Int(width2))%")
                                                                          .foregroundColor(.black)
                                                                          .font(.system(size: 13, weight: .medium))
                                                                  }
                                                              }
                                                              .id(viewModel.forceRefresh)  // ??????? удалить нужно и проверить
                                                              .padding(.horizontal, 5)
                                                              
                                                              Spacer()
                                                              
                                                              //иконка
                                                              ZStack {
                                                                  
                                                                  Image(systemName: icon)
                                                                      .resizable()
                                                                      .scaledToFit()
                                                                      .frame(height: 23)
                                                                      .foregroundColor(.black)
                                                              }
                                                              .padding(.horizontal, 5)
                                                          }
                                                          .frame(maxWidth: .infinity) // Занимает всю ширину родительского VStack
                                                          .padding(.horizontal, 5)
                                                          .padding(.bottom, 5)
                                                          

                                                    
                                                    
                                                }
                                                      .frame(height: 140)
                                                }
                                                .padding(.vertical, 10)
                                                
                                                
                                                ///КАСАНИЯ--------------------------------------
                                                .onTapGesture {
                                                    generator.prepare()
                                                    generator.impactOccurred()
                                                    showTextView = true
                                                    cellDataLocal.removeAll()
                                                    cellDataLocal = [columnIndex, itemIndex]
                                                    
                                                    print("-----------касание ячейки=\(columnIndex)=\(itemIndex)")
                                                    print("-----------касание ячейки == прогресс ее=\(cell.progress)")
                                                    
                                                }
                                                
                                            }
                                        }
                                        
                                        .frame(maxWidth: .infinity)
                                    }
                               
                                    
                                    
                                    
                                    
                                    
                                    
                                    
   
                                    }
                                .padding(.horizontal, 5)
                                .padding(.top, 20)
                            }
                        }
                    }

                    .padding(.bottom, -45)
                    .padding(.top, -52)
                    
                    /// КНОПКИ ДОБАВЛЕНИЯ ИКОНОК В ROAD-MAP
                    
                    ZStack {

                        Rectangle()
                            .cornerRadius(30)
    //
                            .frame(width: UIScreen.main.bounds.width - 20)
                            .frame(height: 50)
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).btnTopBackScreen.opacity(0.3))
                            .overlay(
                                    RoundedRectangle(cornerRadius: 30)
                                        .stroke(.white.opacity(0.3), lineWidth: 1)
                                )
                        
                        VStack {
                            HStack {
                                Spacer()
                                VStack { viewModel.tapBar(sizeFrame: 40, size: 40, iconS: "plus.app", collorFront: Color.black, collorBack: .gray) {  self.viewModel.addCell(collon: 1) } }
                                Spacer()
                                
                                VStack { viewModel.tapBar(sizeFrame: 40, size: 40, iconS: "plus.app", collorFront: Color.black, collorBack: .gray) {  self.viewModel.addCell(collon: 2) } }
                                Spacer()
                                
                                VStack { viewModel.tapBar(sizeFrame: 40, size: 40, iconS: "plus.app", collorFront: Color.black, collorBack: .gray) {  self.viewModel.addCell(collon: 3) } }
                                Spacer()
                            }
                        }
                    }
                 
                    
                    .padding(.top, 0)
                    .padding(.bottom, 20)
                }
                
            } // zstack
            
            
            
            

            ///_______ ЭКРАН redact -  ТЕКСТ  + ПРОГРЕСС _______________________________
            ZStack {
                
                        //фон
                        Rectangle()
                            .fill(Color.black.opacity(0.13))
                            .frame(width: UIScreen.main.bounds.width , height: UIScreen.main.bounds.height + 20)
                            .ignoresSafeArea()
                            .offset(x: showTextView ? 0 : UIScreen.main.bounds.width)
                            .animation(.easeInOut(duration: 0.3), value: showTextView)
                            .cornerRadius(5)
                            .onTapGesture { showTextView = false }
                        
                ScrollView{
                    
                    Color.clear
                        .frame(height: 300)
                    
                    ZStack {
                        Rectangle()
                        //.fill(Color.white.opacity(1))
                            .ignoresSafeArea()
                            .cornerRadius(35)
                        
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBackG)
                            .blur(radius: 2)
                            .overlay(
                                RoundedRectangle(cornerRadius: 35)
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                        
                        
                        VStack(alignment: .center) {
                            
                            HStack {
                                Button(action: {
                                    //  print("назад заметку")
                                    showTextView = false
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    // Ключевая строка - пересоздаёт View при изменении
                                }, label: {
                                    
                                    ZStack{
                                        
                                        HStack(){
                                            Spacer()
                                            Text("Редактировать:")
                                                .font(.system(size: 18, weight: .black))
                                                .foregroundColor(.black)
                                            Spacer()
                                        }
                                        
                                        HStack() {
                                            Image(systemName: "chevron.left")
                                                .font(.system(size: 17, weight: .semibold))
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                            Text("Назад")
                                                .font(.system(size: 17))
                                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                            
                                            Spacer()
                                        }
                                    }
                                    
                                })
                                
                                Spacer()
                            }
                            .padding(.leading, 10)

                            VStack {
                                TextEditor(text: $viewModel.arrayCells[cellDataLocal[0]][cellDataLocal[1]].title)
                                    .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                    .font(.system(size: 20, weight: .black))
                                    .scrollContentBackground(.hidden)
                                    .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                    .cornerRadius(10)
                                    .focused($fieldFocuse)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(fieldFocuse ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                    )
                                    .animation(.easeInOut(duration: 0.2), value: fieldFocuse)
                            }
                            .fixedSize(horizontal: false, vertical: true) // ← Ключевое изменение!
                            .padding(.horizontal, 10)
                            .padding(.top, 20)
                            
                            
                            VStack {
                                     TextEditor(text: $viewModel.arrayCells[cellDataLocal[0]][cellDataLocal[1]].description)
                                         .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 220)
                                         .font(.system(size: 16, weight: .regular))
                                         .scrollContentBackground(.hidden)
                                         .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldBackG)
                                         .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeG)
                                         .cornerRadius(10)
                                         .focused($fieldFocuse)
                                         .overlay(
                                             RoundedRectangle(cornerRadius: 20)
                                                 .stroke(fieldFocuse ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                         )
                                         .animation(.easeInOut(duration: 0.2), value: fieldFocuse)
                                 }
                                 .fixedSize(horizontal: false, vertical: true) // ← Ключевое изменение!
                                 .padding(.horizontal, 10)
                            
                            Text("Прогресс достижения цели:")
                                .font(.system(size: 15, weight: .bold, design: .default))
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertForeG)
                            
                            HStack{
                                
                            /// слайдер-------------------------------------------------------------
                            Slider(
                                value: $progressSlider,
                                in: 0...100,
                                step: 1,
                                onEditingChanged: { editing in
                                    viewModel.redactCellProgress(collon: cellDataLocal[0], row: cellDataLocal[1], newProgress: progressSlider )
                                }
                                
                            )
                            .frame(width: UIScreen.main.bounds.width - 50)
                            .accentColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertSliderNull)
                            .tint(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertSliderFull)
                            .controlSize(.large)
                            .background(Color.clear)
                            
                            .onAppear {
                                // Инициализация значения при появлении
                                
                                progressSlider = 50
                            }
                            
                            .onChange(of: progressSlider) { newValue in
                                // Обновление в реальном времени
                                viewModel.redactCellProgress(collon: cellDataLocal[0], row: cellDataLocal[1], newProgress: newValue )
                                
                                if newValue > 95 {
                                    viewModel.arrayCells[cellDataLocal[0]][cellDataLocal[1]].numbGoal = 0
                                    viewModel.arrayCells[cellDataLocal[0]][cellDataLocal[1]].numbWin = 1
                                } else {
                                    viewModel.arrayCells[cellDataLocal[0]][cellDataLocal[1]].numbGoal = 1
                                    viewModel.arrayCells[cellDataLocal[0]][cellDataLocal[1]].numbWin = 0
                                }
                                
                            }
                                
                        }
                            /// слайдер-------------------------------------------------------------
                            .frame(width: 300)
                            
                            Text("\(progressSlider, specifier: "%.0f")")
                                .foregroundColor(isEditing ? Color.borderBlue : .black)
                            
                            /// панель настройки цвета карточки
                            ZStack{
                                Rectangle()
                                    .fill(Color.gray.opacity(0.7))
                                    .cornerRadius(35)
                                    .frame(width: UIScreen.main.bounds.width - 40, height: 40)
                                
                                let w: CGFloat = 25
                                
                                HStack{
                                    Rectangle().fill(Color.red).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - red")
                                       
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "red" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.orange).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - orange")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "orange" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.yellow).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - yellow")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "yellow" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.green).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - green")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "green" )
                                        
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.blue).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - blue")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "blue" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.purple).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - purple")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "purple" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.pink).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - pink")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "pink" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.gray).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - gray")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "gray" )
                                    }
                                    Spacer()
                                    Rectangle().fill(Color.cyan).cornerRadius(15).frame(width: w, height: w).onTapGesture { print("tap - cyan")
                                        self.viewModel.redactCell(collon: cellDataLocal[0], row: cellDataLocal[1],newcollor: "cyan" )
                                    }
                                    
                                }
                                .padding(.horizontal, 5)
                            }
                            .padding(.horizontal, 10)
 
                            // бар с кнопками назад и сохранить
                            HStack{
                                
                                Button(action: {
                                    
                                    print("удалить заметку")
                                    
                                    viewModel.removeCellinRoadmap(collon: cellDataLocal[0], indexCell: cellDataLocal[1])
                                   
                                    cellDataLocal = [0,0]
                                    
                                    viewModel.unionArrays(idWhose: viewModel.myidProffile) {
                                        
                                        showTextView = false
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        
                                        
                                    }
                                    viewModel.updateCellAllInfo(completion: { })
                                    
                                    
                                    
                                    
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    
                                }, label: {
                                    Text("Удалить")
                                        .foregroundStyle(.red)
                                        .frame(width: 100, height: 30)
                                        .font(.system(size: 16, weight: .bold, design: .default))
                                        .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                })
                                
                                Spacer()
                                
                                Button(action: {
                                    print("сохранить заметку")
                                    /// ВЫЗВАТЬ ФУНК ПЕРЕДАТЬ id ДЛЯ ЗАМЕНЫ ЭЛЕМЕНТА МАССИВА НА ИЗМЕНЕННЫЙ ПОДМАССИВ
                                    viewModel.unionArrays(idWhose: viewModel.myidProffile) {
                                        
                                        showTextView = false
                                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                        
                                        
                                    }
                                    viewModel.updateCellAllInfo(completion: { })
                                    
                                }, label: {
                                    Text("Сохранить")
                                        .frame(width: 100, height: 35)
                                        .font(.system(size: 16, weight: .bold, design: .default))
                                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnBackG)
                                    
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).alertBtnForeG)
                                        .cornerRadius(15)
                                    
                                })
                            }
                            
                            .padding()
                            Spacer()
                        }
                        .padding(.top, 20)
                    }.frame(width: UIScreen.main.bounds.width - 35)
                    
                    Color.clear
                        .frame(height: 580)
                    
                }.scrollIndicators(.hidden)
                
//                .frame(width: UIScreen.main.bounds.width - 35, height: UIScreen.main.bounds.height - 240)
                .offset(x: showTextView ? 0 : UIScreen.main.bounds.width)
                .animation(.easeInOut(duration: 0.3), value: showTextView)
                //.padding(.top, 80)
                
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
            
       
        }
        .addSwipeBackGesture {  // свайп
            router.navigateBack()
            // dismiss() //закр экран
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        
    } //body
}

//#Preview {
//    RoadMap()
//}
