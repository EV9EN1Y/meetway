//
//  RoadMapsUserView.swift
//  IVAARO
//
//  Created by Евгений Черников on 21.05.2025.
//

import Foundation
import SwiftUI

struct RoadMapsUserView: View {
    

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
    
    
    @State private var cellDataLocal = [0,0]//[Range<Array<[String]>.Index>.Element]()
    
    @EnvironmentObject private var router: NavigationRouter
    @FocusState var fieldFocuse: Bool
    @State var isPressedChangePhoto: Bool = false
    
    var body: some View {
    
        ZStack{

            ZStack {
                
                VStack {
                    
               
                    /// ВЕРХ ПАНЕЛЬ АВАТАРА
                    HStack(alignment: .top, spacing: 15) {
                       
                        
                        HStack(alignment: .top) {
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
                        }
                      
                        
                       
                        
                        VStack(alignment: .leading, spacing: 4) { // весь правый столбец
                            
                            Text(viewModel.userProfileAlien.name )
                                .font(.system(size: 25, weight: .black))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text(viewModel.userProfileAlien.profession )
                                .font(.system(size: 18, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text(viewModel.userProfileAlien.country )
                                .font(.system(size: 18, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
  
                            ///--------------------------------------------------------
                        }.padding(.top, 35)
                            .padding(.trailing, 10)
                    }
                    .frame(height: 130)
                    .padding(.top, 20)
                   
                    
                  
                    ZStack {
                        // Текст по центру
                        Text("НАВЫКИ / ПУТЬ")
                            .font(.system(size: 25, weight: .black))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.top, -15)
                        
                        // Кнопка "Назад" у левого края
                        HStack {
                            Button(action: {
                                //MARK: кнопка назад
                                print("tap 1")
                                
                                /// ВЫЗВАТЬ ФУНК ПЕРЕДАТЬ id ДЛЯ ЗАМЕНЫ ЭЛЕМЕНТА МАССИВА НА ИЗМЕНЕННЫЙ ПОДМАССИВ
                                viewModel.unionArrays(idWhose: viewModel.AlienidProffile) { }        // сперва обьединение массивов
                                
                                viewModel.countNumbWinAndGoal(idWhose: viewModel.AlienidProffile) { // потом подсчет числа целей и побед в кажд ячейке
                                    router.navigateBack()     // и только потом переход
                                }
                                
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
                            
                            Spacer() // Оставшееся пространство справа от кнопки
                        }
                        .frame(height: 40)
                        .padding(.top, -15)
                    }
                    .frame(height: 40)
                    
                  
                    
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
                                

                                
                                Text("\(viewModel.arrayCellsAlien[0][0].title)")
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textBlackForeAll)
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
                                        ForEach(1..<min(4, viewModel.arrayCellsAlien.count), id: \.self) { columnIndex in
                                            let column = viewModel.arrayCellsAlien[columnIndex]
                                            
                                            // Общая ширина для всех колонок (одинаковая в HStack и ZStack)
                                            let totalColumns = min(4, viewModel.arrayCellsAlien.count - 1)
                                            let columnWidth = geometry.size.width / CGFloat(totalColumns)
                                            
                                            // Центр текущей колонки (x-координата)
                                            let x = columnWidth * CGFloat(columnIndex) - (columnWidth / 2)
                                            
                                            ForEach(0..<column.count - 1, id: \.self) { itemIndex in
                                                // Высота ячейки + вертикальный отступ (должно совпадать с HStack!)
                                                let cellHeight: CGFloat = 100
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
                                        height: CGFloat(viewModel.arrayCellsAlien.map { $0.count }.max() ?? 0) * (100 + 20) // (cellHeight + 2*padding)
                                    )
                                }
                                
                                //MARK: Слой ячеек (поверх линий)
                                HStack(alignment: .top, spacing: 0) {
                                    ForEach(1..<min(4, viewModel.arrayCellsAlien.count), id: \.self) { columnIndex in // массив конкретной карточки
                                        let column = viewModel.arrayCellsAlien[columnIndex]  //
                                          
                                        VStack(alignment: .center, spacing: 0) {
                                            
                                            ForEach(column.indices, id: \.self) { itemIndex in
                                                let cell = column[itemIndex]
  
                                                /*    ZStack {
                                                    
                                                    let icon = (Double(viewModel.arrayCellsAlien[columnIndex][itemIndex].progress) ?? 0) < 95 ? "scope" : "trophy.fill"
                                                    
                                                    let color = Color.fromString(cell.color).opacity(Double(cell.opacity) ?? 1.0)
                                                    Rectangle()
                                                        .frame(width: 100, height: 100)
                                                        .foregroundColor(color)
                                                        .clipShape(RoundedRectangle(cornerRadius: 25))
                                                    
                                                    VStack(spacing: 3){
                                                        Text(cell.title)
                                                            .foregroundColor(.white)
                                                            .font(.system(size: 12, weight: .bold))
                                                            .padding(.leading, 3)
                                                            .padding(.trailing, 3)
                                                            .lineLimit(2)
                                                        
                                                        Text(cell.description)
                                                            .foregroundColor(.white)
                                                            .font(.system(size: 12, weight: .regular))
                                                            .padding(.leading, 3)
                                                            .padding(.trailing, 3)
                                                            .lineLimit(3)
                                                        
                                                    }
                                                    .offset(x: 0, y: -20)
                                                    // lime progress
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
                                                    } .id(viewModel.forceRefresh) // ??????? удалить нужно и проверить
                                                        .offset(x: -14, y: 34)
                                                    /// иконка цели или достижения========================================================================================
                                                    
                                                    ZStack {
                                                        
                                                        Image(systemName: icon)
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(height: 23)
                                                            .foregroundColor(.black)
                                                    }
                                                    .offset(x: 32, y: 32)
                                                    
                                                } */
                                                ZStack {
                                                    
                                                    let icon = (Double(viewModel.arrayCellsAlien[columnIndex][itemIndex].progress) ?? 0) < 95 ? "scope" : "trophy.fill"
                                                    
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
                                                
//                                                .onLongPressGesture(minimumDuration: 0.2) {
//                                                    generator.prepare()
//                                                    generator.impactOccurred()
//                                                    showSETCollorView = true
//                                                    cellDataLocal.removeAll()
//                                                    cellDataLocal = [columnIndex, itemIndex]
//                                                    print("-----------long касание ячейки=\(columnIndex)=\(itemIndex)")
//
//                                                }
                                                /// ----------------------------
                                            }
                                        }//
                                        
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
                    
               /*     ZStack {
                        Rectangle()
                        //.fill(Color.white.opacity(1))
                            .ignoresSafeArea()
                            .cornerRadius(35)
                        
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).alertBackG)
                            .blur(radius: 2)
                            .overlay(
                                RoundedRectangle(cornerRadius: 35)
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                        
                        
                        VStack(alignment: .center) {
                            
                            
                            
                            TextEditor(text: $viewModel.arrayCellsAlien[cellDataLocal[0]][cellDataLocal[1]].title)
                                .frame(maxWidth: .infinity, maxHeight: 250)
                            
                                .font(.system(size: 20, weight: .black))
                                .scrollContentBackground(.hidden)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldForeG)
                                .cornerRadius(10)
                                .focused($fieldFocuse)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(fieldFocuse ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: fieldFocuse)
                                .padding(.horizontal, 10)
                                .disabled(true)
                            
                            TextEditor(text: $viewModel.arrayCellsAlien[cellDataLocal[0]][cellDataLocal[1]].description)
                                .frame(maxWidth: .infinity, maxHeight: 250)
                            
                                .font(.system(size: 16, weight: .regular))
                                .scrollContentBackground(.hidden)
                                .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldBackG)
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldForeG)
                                .cornerRadius(10)
                                .focused($fieldFocuse)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(fieldFocuse ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldForeBorder : Color.clear, lineWidth: 1)
                                )
                                .animation(.easeInOut(duration: 0.2), value: fieldFocuse)
                                .padding(.horizontal, 10)
                                .disabled(true)

 
                            // бар с кнопками назад и ok
                            HStack{
                 
                                
                                Button(action: {
                                    print("Ок")
                                        showTextView = false
                                }, label: {
                                    Text("Ок")
                                        .frame(width: 200, height: 35)
                                        .font(.system(size: 16, weight: .bold, design: .default))
                                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).alertBtnBackG)
                                    
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).alertBtnForeG)
                                        .cornerRadius(15)
                                    
                                })
                            }
                            
                            .padding()
                            Spacer()
                        }
                        .padding(.top, 20)
                    }.frame(width: UIScreen.main.bounds.width - 35)
                */
                    
                    ZStack {
                        Rectangle()
                        //.fill(Color.white.opacity(1))
                            .ignoresSafeArea()
                            .cornerRadius(35)
                        
                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).alertBackG)
                            .blur(radius: 2)
                            .overlay(
                                RoundedRectangle(cornerRadius: 35)
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                        
                        
                        VStack(alignment: .center) {
                            
                            Text(viewModel.arrayCellsAlien[cellDataLocal[0]][cellDataLocal[1]].title)
                                .font(.system(size: 20, weight: .black))
                                .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldForeG)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 10)
                            
                            ScrollView {
                                Text(viewModel.arrayCellsAlien[cellDataLocal[0]][cellDataLocal[1]].description)
                                    .font(.system(size: 18, weight: .regular))
                                    .foregroundColor(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).textFieldForeG)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 10)
                            }
                            .frame(maxHeight: .infinity)

                            // бар с кнопками назад и ok
                            HStack{
                     
                                
                                Button(action: {
                                    print("Ок")
                                        showTextView = false
                                }, label: {
                                    Text("Ок")
                                        .frame(width: 200, height: 35)
                                        .font(.system(size: 16, weight: .bold, design: .default))
                                        .background(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).alertBtnBackG)
                                    
                                        .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfileAlien.themeColor).alertBtnForeG)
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
                    //UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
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
