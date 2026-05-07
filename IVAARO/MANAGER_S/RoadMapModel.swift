//
//  RoadMapModel.swift
//  AAIVA
//
//  Created by Евгений Черников on 29.03.2025.
//

import Foundation
import SwiftUI

//struct RoadMapModel: Identifiable {
//    
//    let id = UUID()
//
//    var rezRoad: [[String]]
//
// 
//}

struct DragRelocateDelegate: DropDelegate {
    let item: GoalCell
    @Binding var items: [[[GoalCell]]]
    @Binding var draggingItem: GoalCell?
    
    func performDrop(info: DropInfo) -> Bool {
        
        draggingItem = nil
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggingItem = draggingItem, draggingItem.id != item.id else { return }
        
        // Находим индексы верхнего уровня (только первый уровень вложенности)
        guard let fromIndex = items.firstIndex(where: { $0.first?.first?.id == draggingItem.id }),
              let toIndex = items.firstIndex(where: { $0.first?.first?.id == item.id }) else { return }
        
        // Меняем местами только верхние массивы
        withAnimation {
            items.swapAt(fromIndex, toIndex)
        }
    }
}

class First {
    func getColor(for item: GoalCell) -> Color {
        switch item.color {
        case "red": return .red
        case "green": return .green
        case "blue": return .blue
        case "yellow": return .yellow
        case "white": return .white
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "gray": return .gray
        case "cyan": return .cyan
        default: return .gray
        }
    }
}

extension Color {
    static func fromString(_ name: String) -> Color {
        switch name.lowercased() {
        case "red": return .red
        case "green": return .green
        case "blue": return .blue
        case "yellow": return .yellow
        case "white": return .white
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "gray": return .gray
        case "cyan": return .cyan
        default: return .cyan // цвет по умолчанию
        }
    }
}
