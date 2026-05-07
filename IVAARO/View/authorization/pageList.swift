////
////  pageList.swift
////  IVAARO
////
////  Created by Евгений Черников on 01.06.2025.
////

import SwiftUI

struct PageList: View {
  
    private let images = ["baner1",
                          "baner2",
                          "baner3",
                          "baner4",
                          "baner5",
                          "baner6",
                          "baner7"]
    @EnvironmentObject private var router: NavigationRouter
    
    @State private var currentPage = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            TabView(selection: $currentPage) {
                ForEach(0..<images.count, id: \.self) { index in
                    
                    Image(images[index])
                        .resizable()
                        .scaledToFill()
                        .frame(width: UIScreen.main.bounds.width)
                        .clipped()
                        .ignoresSafeArea(.all)
                        .onTapGesture {
                            // Обработка нажатия на слайд
                            if index == images.count - 1 {
                               
                                router.navigateTo(.Welcome)  // Если это последний слайд - переход на Welcome
                            } else {
                                // Если это не последний слайд - переход к следующему
                                withAnimation {
                                    currentPage = index + 1
                                }
                            }
                        }
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .ignoresSafeArea()
  
            // индикатор страниц
            HStack {
                ForEach(0..<images.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.white : Color.gray)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 30)
        }
    }
}
