//
//  ++Extentions.swift
//  IVAARO
//
//  Created by Evgeniy on 07.11.2025.
//

import Foundation
import SwiftUI

extension View {
    
    ///свайп
    func addSwipeBackGesture(action: @escaping () -> Void) -> some View {
        self.gesture(
            DragGesture()
                .onEnded { value in
                    if value.startLocation.x < 50 &&
                       value.translation.width > 80 {
                    action()
                    }
                }
        )
    }
}



