//
//  FactoryButton.swift
//  AAIVA
//
//  Created by Евгений Черников on 21.03.2025.
//

//import Foundation
//import SwiftUI
//
//class FactButt {
//   // @EnvironmentObject var viewModel: ViewModel // Берём существующую
//    
//    func fbtnutn(focuse: Bool, size: CGFloat, iconS: String, action: @escaping () -> Void) -> some View {
//        
//      
//        
////         VStack{
////             let focusColor = focuse ? viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barSelectBackG : Color.clear
////            Button(action: {
////                action()
////            }) {
////                ZStack {
////
////                    VStack {
////                        Image(systemName: iconS)
////                            .resizable()
////                            .scaledToFit()
////                            .frame(height: size)
////                            .frame(width: size)
////                            .padding(8)
////                            .foregroundStyle(viewModel.funcColorTheme(themeColorProfile: viewModel.userProfile.themeColor).barIconForeG)
////                        
////                            .background(focusColor)
////                        
////                        
////                            .cornerRadius(40)
////                        
////                    }
////                    .frame(width: 30, height: 30)
////                    .padding(.top, 5)
////                }
////            }
////        }
////    }
////
////    // подвал
////    func tapBar(size: CGFloat, iconS: String, collorFront: Color, collorBack: Color, action: @escaping () -> Void) -> some View {
////        
////        VStack{
////            Button(action: {
////                action()
////            }) {
////                VStack {
////                    Image(systemName: iconS)
////                        .resizable()
////                        .scaledToFit()
////                        .frame(height: size)
////                        .foregroundStyle(collorFront)
////                    
////                }
////                .frame(width: 30, height: 30)
////                .background(collorBack.opacity(0.5))
////                .cornerRadius(10)
////                .padding(.top, 5)
////            }
////        }
////    }
//}
//
