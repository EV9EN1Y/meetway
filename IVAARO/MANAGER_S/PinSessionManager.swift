//
//  PinSessionManager.swift
//  IVAARO
//
//  Created by Evgeniy on 19.11.2025.
//

import Foundation



class PinSessionManager {
    private static let pinSessionKey = "current_pin_session"
    private static var currentPin: String?
    
  
    static func setPinSession(_ pin: String) {
        currentPin = pin
        //  в памяти человека
    }
    
    
    static func getCurrentPin() -> String? {
        return currentPin
    }
    
   
    static func clearPinSession() {
        currentPin = nil
    }
    

    static func isPinSessionActive() -> Bool {
        return currentPin != nil
    }
}
