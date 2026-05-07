//
//  VMRegistration.swift
//  AAIVA
//
//  Created by Евгений Черников on 19.03.2025.
//

import Foundation
import SwiftUI

class VMRegistration: ObservableObject {
    
    @Published var showAlert: Bool = false
    @Published var showAlert2: Bool = false
    
    @Published var navigateToEnterAccount: Bool = false
    
    func setShowAlert(_ value: Bool) {
        DispatchQueue.main.async {
            self.showAlert = value
        }
    }
    
    func setShowAlert2(_ value2: Bool) {
        DispatchQueue.main.async {
            self.showAlert2 = value2
        }
    }
}
